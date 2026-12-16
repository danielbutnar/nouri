import assert from 'node:assert/strict';
import { test } from 'node:test';

import { bodyFor, payloadFor } from '../src/copy.js';
import {
  TTL_SECONDS,
  addDays,
  candidates,
  daysSilent,
  dueNow,
  isQuiet,
  localTime,
  plannedFor,
  weekdayOf,
  winBackStep,
} from '../src/schedule.js';
import { defaultSettings, parseSettings } from '../src/validate.js';

const TZ = 'Europe/Bucharest';
const WED = '2026-12-16'; // a Wednesday

const settings = (patch = {}) => parseSettings({ ...defaultSettings(TZ), lastLog: WED, ...patch });
const three = {
  budget: 3,
  slots: { breakfast: { minute: 8 * 60 + 30 }, lunch: { minute: 13 * 60 + 30 }, dinner: { minute: 19 * 60 + 30 } },
};

function due(s, { date = WED, minute, since = '2026-12-01', history = [], skips = {} }) {
  const skipsByDate = new Map(Object.entries(skips).map(([d, slots]) => [d, new Set(slots)]));
  return dueNow(s, { now: { date, minute }, since, history, skipsByDate });
}

test('TTL is 2 hours (0012: a dinner prompt never arrives at breakfast)', () => {
  assert.equal(TTL_SECONDS, 7200);
});

test('default: one capture prompt at 19:30, sent in its window only', () => {
  const s = settings();
  assert.equal(due(s, { minute: 19 * 60 + 29 }), null);
  const m = due(s, { minute: 19 * 60 + 30 });
  assert.equal(m.key, 'capture:dinner');
  assert.equal(m.date, WED);
  assert.equal(due(s, { minute: 19 * 60 + 59 })?.key, 'capture:dinner');
  assert.equal(due(s, { minute: 20 * 60 }), null, 'after the 30-minute window it is dropped');
});

test('never twice: a sent reminder is not due again', () => {
  const s = settings();
  assert.equal(due(s, { minute: 19 * 60 + 40, history: [{ date: WED, key: 'capture:dinner' }] }), null);
});

test('budget 0 sends nothing, even user-scheduled', () => {
  const s = settings({ budget: 0, scheduled: [{ id: 'review', weekdays: [3], minute: 19 * 60 + 30 }] });
  for (let minute = 0; minute < 24 * 60; minute++) assert.equal(due(s, { minute }), null);
});

test('quiet hours drop a reminder (not moved), and it takes no budget', () => {
  const s = settings({ budget: 1, slots: { lunch: { minute: 13 * 60 }, dinner: { minute: 22 * 60 + 15 } } });
  assert.deepEqual(
    candidates(s, { date: WED, since: '2026-12-01', skips: new Set() }).map((m) => m.key),
    ['capture:lunch'],
  );
  assert.equal(due(s, { minute: 13 * 60 })?.key, 'capture:lunch');
  assert.equal(due(s, { minute: 22 * 60 + 15 }), null);
  assert.ok(isQuiet(23 * 60, { start: 22 * 60, end: 7 * 60 }));
  assert.ok(isQuiet(6 * 60 + 59, { start: 22 * 60, end: 7 * 60 }));
  assert.ok(!isQuiet(7 * 60, { start: 22 * 60, end: 7 * 60 }));
  assert.ok(isQuiet(3 * 60, { start: 1 * 60, end: 9 * 60 }), 'shift workers move them');
  assert.ok(!isQuiet(3 * 60, { start: 0, end: 0 }), 'equal start and end: no quiet hours');
});

test('priority: user-scheduled > capture > win-back, lower ones dropped under the budget', () => {
  const s = settings({
    budget: 1,
    scheduled: [{ id: 'review', weekdays: [3], minute: 20 * 60 }],
  });
  // The dinner capture at 19:30 is earlier, but the review outranks it.
  assert.equal(due(s, { minute: 19 * 60 + 30 }), null);
  assert.equal(due(s, { minute: 20 * 60 })?.key, 'scheduled:review');
  // On a Thursday there is no review, so the capture prompt goes.
  assert.equal(due(s, { date: '2026-12-17', minute: 19 * 60 + 30 })?.key, 'capture:dinner');
  const two = settings({ ...three, budget: 2, scheduled: [{ id: 'cue', weekdays: [3], minute: 7 * 60 + 30 }] });
  assert.deepEqual(
    plannedFor(two, { date: WED, since: '2026-12-01', skips: new Set(), sentToday: new Set() }).map((m) => m.key),
    ['scheduled:cue', 'capture:breakfast'],
  );
});

test('a capture prompt is skipped once the day is counted, or its slot answered', () => {
  const s = settings(three);
  assert.equal(due(s, { minute: 19 * 60 + 30, skips: { [WED]: ['capture'] } }), null);
  assert.equal(due(s, { minute: 19 * 60 + 30, skips: { [WED]: ['dinner'] } }), null);
  assert.equal(due(s, { minute: 13 * 60 + 30, skips: { [WED]: ['dinner'] } })?.key, 'capture:lunch');
  assert.equal(due(s, { minute: 19 * 60 + 30, skips: { '2026-12-15': ['capture'] } })?.key, 'capture:dinner');
});

test('"Not today" (skip all) stops every non-safety prompt that day, user-scheduled too', () => {
  const s = settings({ ...three, scheduled: [{ id: 'review', weekdays: [3], minute: 20 * 60 }] });
  for (let minute = 0; minute < 24 * 60; minute++) assert.equal(due(s, { minute, skips: { [WED]: ['all'] } }), null);
  assert.equal(due(s, { date: '2026-12-17', minute: 19 * 60 + 30, skips: { [WED]: ['all'] } })?.key, 'capture:dinner');
});

test('a counted day does not skip a user-scheduled reminder', () => {
  const s = settings({ scheduled: [{ id: 'review', weekdays: [3], minute: 20 * 60 }] });
  assert.equal(due(s, { minute: 20 * 60, skips: { [WED]: ['capture'] } })?.key, 'scheduled:review');
});

test('a skip after a send frees no budget for another prompt', () => {
  const s = settings({ budget: 1, slots: { lunch: { minute: 13 * 60 }, dinner: { minute: 19 * 60 + 30 } } });
  const history = [{ date: WED, key: 'capture:lunch' }];
  assert.equal(due(s, { minute: 19 * 60 + 30, history, skips: { [WED]: ['lunch'] } }), null);
});

test('a pause and a paused slot hold until their date', () => {
  assert.equal(due(settings({ pausedUntil: '2026-12-17' }), { minute: 19 * 60 + 30 }), null);
  assert.equal(due(settings({ pausedUntil: WED }), { minute: 19 * 60 + 30 })?.key, 'capture:dinner');
  const slotPaused = settings({ ...three, slots: { ...three.slots, dinner: { minute: 1170, pausedUntil: '2026-12-23' } } });
  assert.equal(due(slotPaused, { minute: 1170 }), null);
  assert.equal(due(slotPaused, { minute: 13 * 60 + 30 })?.key, 'capture:lunch');
  assert.equal(
    due(parseSettings({ ...slotPaused, lastLog: '2026-12-23' }), { date: '2026-12-23', minute: 1170 })?.key,
    'capture:dinner',
  );
});

test('step-down "fewer days": capture prompts on Mon, Wed, Fri and Sun only', () => {
  // Each day has its own last log, so silence never starts.
  const sentWithLogs = [];
  for (let k = 0; k < 7; k++) {
    const date = addDays('2026-12-14', k);
    if (due(settings({ fewerDays: true, lastLog: date }), { date, minute: 1170 })) sentWithLogs.push(weekdayOf(date));
  }
  assert.deepEqual(sentWithLogs, [1, 3, 5, 7]);
});

test('ceilings: at most budget a day and 7 x budget a week (7 at 1, 21 at 3), by simulation', () => {
  for (const budget of [1, 2, 3]) {
    const s = settings({
      ...three,
      budget,
      scheduled: [
        { id: 'review', weekdays: [7], minute: 20 * 60 },
        { id: 'cue', weekdays: [1, 2, 3, 4, 5, 6, 7], minute: 7 * 60 + 15 },
      ],
    });
    const history = [];
    for (let k = 0; k < 14; k++) {
      const date = addDays('2026-12-14', k);
      const daily = settings({ ...s, lastLog: date }); // someone who logs every day
      for (let minute = 0; minute < 24 * 60; minute++) {
        const m = due(daily, { date, minute, history });
        if (m) history.push({ date, key: m.key });
      }
      assert.ok(history.filter((h) => h.date === date).length <= budget);
    }
    for (let k = 6; k < 14; k++) {
      const end = addDays('2026-12-14', k);
      const week = history.filter((h) => h.date > addDays(end, -7) && h.date <= end).length;
      assert.ok(week <= 7 * budget, `budget ${budget}: ${week} in a week`);
    }
    assert.equal(history.length, 14 * budget, 'the budget is used when the person has slots for it');
  }
});

test('lowering the budget mid-week stops sending once the week holds 7 x the new budget', () => {
  const history = [];
  for (let k = 0; k < 6; k++) {
    for (const key of ['capture:breakfast', 'capture:lunch', 'capture:dinner']) {
      history.push({ date: addDays('2026-12-10', k), key });
    }
  }
  // 18 sent from Thu 10 to Tue 15 at budget 3; now budget 1 on Wed 16.
  const s = settings({ budget: 1 });
  assert.equal(due(s, { minute: 1170, history }), null);
  assert.equal(due(s, { date: '2026-12-22', minute: 1170, history, since: '2026-12-01' }), null, 'silent by then');
});

test('silence: from day 3 capture prompts stop and the win-back ladder runs at the dinner time', () => {
  const s = settings({ lastLog: '2026-12-01' });
  const sent = [];
  for (let k = 1; k <= 45; k++) {
    const date = addDays('2026-12-01', k);
    const m = due(s, { date, minute: 1170, since: '2026-11-01' });
    if (m) sent.push([k, m.key, date]);
  }
  assert.deepEqual(
    sent.map(([k, key]) => [k, key]),
    [
      [1, 'capture:dinner'],
      [2, 'capture:dinner'],
      [3, 'winback:day3'],
      // The first eve of a Monday or a 1st on or after day 7: Sun 13 Dec.
      [12, 'winback:landmark'],
      [14, 'winback:day14'],
      [30, 'winback:day30'],
    ],
  );
  assert.equal(sent[3][2], '2026-12-13');
  assert.equal(weekdayOf('2026-12-13'), 7);
});

test('win-back has its own off switch, and silence counts from the first subscription', () => {
  assert.equal(due(settings({ lastLog: '2026-12-13', winBack: false }), { minute: 1170 }), null);
  assert.equal(daysSilent(settings({ lastLog: null }), '2026-12-14', WED), 2);
  assert.equal(daysSilent(settings({ lastLog: '2026-12-01' }), '2026-12-14', WED), 2);
  assert.equal(due(settings({ lastLog: null }), { minute: 1170, since: '2026-12-13' })?.key, 'winback:day3');
});

test('win-back steps match the engine (day 3, first landmark eve on or after day 7, day 14, day 30)', () => {
  assert.equal(winBackStep('2026-12-16', 3), 'day3');
  assert.equal(winBackStep('2026-12-16', 14), 'day14');
  assert.equal(winBackStep('2026-12-16', 30), 'day30');
  assert.equal(winBackStep('2026-12-20', 7), 'landmark'); // Sunday
  assert.equal(winBackStep('2026-12-31', 8), 'landmark'); // eve of the 1st
  assert.equal(winBackStep('2026-12-27', 13), 'landmark', 'the first eve may come late in the window');
  assert.equal(winBackStep('2026-12-31', 13), null, 'a second landmark eve in the window is skipped');
  assert.equal(winBackStep('2026-12-19', 6), null);
  assert.equal(winBackStep('2026-12-16', 31), null);
});

test('local time follows the person’s time zone across daylight saving', () => {
  // Bucharest: UTC+2 in winter, UTC+3 in summer.
  assert.deepEqual(localTime(Date.parse('2026-12-16T17:30:00Z'), TZ), { date: WED, minute: 19 * 60 + 30 });
  assert.deepEqual(localTime(Date.parse('2026-07-16T16:30:00Z'), TZ), { date: '2026-07-16', minute: 19 * 60 + 30 });
  assert.deepEqual(localTime(Date.parse('2026-12-16T22:30:00Z'), TZ), { date: '2026-12-17', minute: 30 });
  assert.deepEqual(localTime(Date.parse('2026-12-16T05:00:00Z'), 'America/Los_Angeles'), {
    date: '2026-12-15',
    minute: 21 * 60,
  });
  assert.throws(() => localTime(0, 'Not/AZone'));
});

test('copy: generic lock-screen text, never naming a meal, a count or a banned word', () => {
  const banned = /should|must|failed|missed|miss you|sad|streak|dinner|lunch|breakfast|kcal|calor|weight|\d+ (meal|log)/i;
  const msgs = [
    { kind: 'capture', key: 'capture:dinner', slot: 'dinner', date: WED },
    { kind: 'capture', key: 'capture:breakfast', slot: 'breakfast', date: WED },
    ...['day3', 'landmark', 'day14', 'day30'].map((step) => ({ kind: 'winback', key: `winback:${step}`, step, date: '2026-12-20' })),
    ...['review', 'plan', 'shop', 'cue'].map((id) => ({ kind: 'scheduled', key: `scheduled:${id}`, id, date: WED })),
  ];
  for (const m of msgs) {
    const p = payloadFor(m);
    assert.equal(p.title, 'Nouri');
    assert.ok(p.body.length > 0);
    assert.doesNotMatch(p.body, banned, p.body);
    assert.deepEqual(
      Object.keys(p).sort(),
      ['body', 'date', 'key', 'kind', 'tag', 'title', 'v', ...(m.slot ? ['slot'] : []), ...(m.step ? ['step'] : []), ...(m.id ? ['id'] : [])].sort(),
    );
  }
  assert.equal(bodyFor(msgs[0]), '10-second check-in?');
  assert.equal(bodyFor({ kind: 'winback', step: 'landmark', date: '2026-12-20' }), 'Monday is a fresh start. Want to begin with one small log?');
  assert.equal(bodyFor({ kind: 'winback', step: 'landmark', date: '2026-12-31' }), 'The 1st is a fresh start. Want to begin with one small log?');
});

test('review: a reminder late in its send window is not sent once quiet hours begin', () => {
  // 21:45 prompt, quiet from 22:00: cron lag must not push it into the night.
  const s = settings({ slots: { dinner: { minute: 21 * 60 + 45 } } });
  assert.equal(due(s, { minute: 21 * 60 + 50 })?.key, 'capture:dinner');
  assert.equal(due(s, { minute: 22 * 60 + 5 }), null);
});

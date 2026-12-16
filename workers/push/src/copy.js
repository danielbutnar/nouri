// What a push says on the lock screen (0012 section 5). The words match the
// app's in-app banner (app/lib/features/reminders/reminder_copy.dart), so a
// reminder reads the same wherever it shows. Rules kept here:
// - offers, not commands; no "should", "must", "failed", "missed", "we miss
//   you", streaks, countdowns or false urgency;
// - generic and data-free: no foods, amounts, calories, weight, mood or
//   medicines (0003 part 6);
// - a capture prompt never names an unlogged meal or counts missing logs
//   ("10-second check-in?", not "Dinner not logged yet").
// The title is always just "Nouri".

export const TITLE = 'Nouri';

const SCHEDULED = {
  review: 'Your weekly review is ready when you are. About a minute?',
  plan: 'Want to plan one thing for the week?',
  shop: 'Shopping today? Your list is in Nouri.',
  cue: 'Your plan cue is here. Want to do it now?',
};

function landmarkName(date) {
  // [date] is the eve; the landmark is the next day.
  const next = new Date(`${date}T00:00:00Z`);
  next.setUTCDate(next.getUTCDate() + 1);
  return next.getUTCDay() === 1 ? 'Monday' : 'The 1st';
}

/** The body text for a planned message (see schedule.js). */
export function bodyFor(message) {
  switch (message.kind) {
    case 'capture':
      return '10-second check-in?';
    case 'scheduled':
      return SCHEDULED[message.id];
    case 'winback':
      switch (message.step) {
        case 'day3':
          return "Here's a 10-second way to log today.";
        case 'landmark':
          return `${landmarkName(message.date)} is a fresh start. Want to begin with one small log?`;
        case 'day14':
          return 'Want Nouri to ask less, or to pause for a while?';
        case 'day30':
          return 'Nouri is here whenever you want it. This is the last check-in; after this it stays quiet.';
      }
  }
  throw new Error(`no copy for ${message.key}`);
}

/**
 * The JSON the app's service worker receives. It names the moment (kind,
 * slot, step, date) so the app can open the right screen and offer "Same as
 * usual / Photo / Later / Not today"; it carries nothing about food or
 * health. The tag makes a newer reminder replace an older one on screen.
 */
export function payloadFor(message) {
  return {
    v: 1,
    kind: message.kind,
    key: message.key,
    date: message.date,
    ...(message.slot ? { slot: message.slot } : {}),
    ...(message.step ? { step: message.step } : {}),
    ...(message.id ? { id: message.id } : {}),
    title: TITLE,
    body: bodyFor(message),
    tag: 'nouri-reminder',
  };
}

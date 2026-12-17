// Nouri's push service worker (docs/design/push-worker.md section 11.1).
//
// It does two things only: shows a reminder when the push Worker sends one
// ('push'), and opens or focuses Nouri when the person taps it
// ('notificationclick'). It has no 'fetch' handler and no cache, and it is
// registered with its own scope (push-sw/), so it never controls a page and
// cannot collide with an offline service worker at the app's root.
//
// Every push shows a notification: Safari revokes the permission after
// silent pushes. The payload (workers/push/src/copy.js payloadFor) is
// {v, kind, key, date, slot?|step?|id?, title, body, tag}; it names the
// moment and carries nothing about food or health (0012 section 5, 0003
// part 6). It is trusted only for display; the app re-reads its own state.
//
// Actions (0012 section 5) where the browser shows them (Safari on the
// iPhone shows none; Chrome shows Notification.maxActions): a capture
// prompt offers "Add a meal" and "Not today" and "Later", the same choices
// as the banner on Today, with the way out ("Not today") before "Later" so it
// survives a two-button limit. "Later" only closes the notification: it
// sends nothing, since an answer without a log is not a skip (review of B2).
'use strict';

const NOURI_FALLBACK = { title: 'Nouri', body: 'Nouri has a reminder for you.' };
const MAX_TEXT = 200;

function text(value, fallback) {
  return typeof value === 'string' && value.length > 0 && value.length <= MAX_TEXT ? value : fallback;
}

function field(value) {
  return typeof value === 'string' && /^[A-Za-z0-9:_-]{1,40}$/.test(value) ? value : undefined;
}

/** The payload as JSON, or null when it is missing or not Nouri's. */
function readPayload(data) {
  if (!data) return null;
  try {
    const json = data.json();
    return json && typeof json === 'object' && json.v === 1 ? json : null;
  } catch (_) {
    return null;
  }
}

function actionsFor(payload, maxActions) {
  let actions = [];
  if (payload.kind === 'capture') {
    actions = [
      { action: 'add', title: 'Add a meal' },
      { action: 'not-today', title: 'Not today' },
      { action: 'later', title: 'Later' },
    ];
  } else if (payload.kind === 'winback' && (payload.step === 'day3' || payload.step === 'day30')) {
    actions = [{ action: 'add', title: 'Add a meal' }];
  }
  return actions.slice(0, Math.max(0, maxActions || 0));
}

/** What showNotification gets for a push with [data] (exported for tests). */
function notificationFor(data, maxActions) {
  const payload = readPayload(data);
  if (!payload) return { title: NOURI_FALLBACK.title, options: { body: NOURI_FALLBACK.body, tag: 'nouri-reminder', data: {} } };
  const moment = {
    kind: field(payload.kind),
    key: field(payload.key),
    date: field(payload.date),
    slot: field(payload.slot),
    step: field(payload.step),
    id: field(payload.id),
  };
  return {
    title: text(payload.title, NOURI_FALLBACK.title),
    options: {
      body: text(payload.body, NOURI_FALLBACK.body),
      tag: field(payload.tag) || 'nouri-reminder',
      icon: 'icons/Icon-192.png',
      badge: 'icons/Icon-192.png',
      data: moment,
      actions: actionsFor(moment, maxActions),
    },
  };
}

/** The app's address (…/nouri/), from this worker's scope (…/nouri/push-sw/). */
function appBase(scope) {
  return new URL('../', scope).href;
}

/** The address that opens Nouri for a tap with [action] (exported for tests). */
function openUrlFor(scope, action, moment) {
  const params = new URLSearchParams({ 'nouri-push': action });
  for (const k of ['date', 'slot', 'kind']) if (moment && moment[k]) params.set(k, moment[k]);
  return `${appBase(scope)}?${params.toString()}#/today`;
}

async function onClick(scope, clients, notification, action) {
  notification.close();
  if (action === 'later') return null;
  const moment = notification.data || {};
  const tapAction = action || 'open';
  const base = appBase(scope);
  const windows = await clients.matchAll({ type: 'window', includeUncontrolled: true });
  const open = windows.find((c) => typeof c.url === 'string' && c.url.startsWith(base));
  if (open) {
    if (open.focus) await open.focus();
    open.postMessage({ type: 'nouri-push-tap', action: tapAction, kind: moment.kind, slot: moment.slot, date: moment.date });
    return open;
  }
  return clients.openWindow(openUrlFor(scope, tapAction, moment));
}

self.addEventListener('push', (event) => {
  const max = typeof Notification !== 'undefined' && Notification.maxActions ? Notification.maxActions : 0;
  const { title, options } = notificationFor(event.data, max);
  event.waitUntil(self.registration.showNotification(title, options));
});

self.addEventListener('notificationclick', (event) => {
  event.waitUntil(onClick(self.registration.scope, self.clients, event.notification, event.action));
});

// For tests in Node (workers/push/test/service_worker.test.js); a browser has no module object here.
if (typeof module !== 'undefined') module.exports = { notificationFor, openUrlFor, onClick, actionsFor };

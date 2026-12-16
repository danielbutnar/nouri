-- D1 schema for the push Worker (docs/design/push-worker.md, "Data held").
-- pid is a salted HMAC of the Firebase uid, never the uid itself.
-- Apply with: npx wrangler d1 execute nouri-push --file=schema.sql (local: add --local).

CREATE TABLE IF NOT EXISTS people (
  pid      TEXT PRIMARY KEY,
  settings TEXT NOT NULL,     -- JSON, validate.js parseSettings: times, budget 0-3, quiet hours, pauses
  since    TEXT NOT NULL,     -- local date of the first subscription (silence baseline)
  seen_at  INTEGER NOT NULL   -- ms, last authenticated call; 60 days without one deletes everything
);
CREATE INDEX IF NOT EXISTS people_seen ON people (seen_at);

CREATE TABLE IF NOT EXISTS subscriptions (
  endpoint   TEXT PRIMARY KEY, -- the push service URL of one browser
  pid        TEXT NOT NULL,
  p256dh     TEXT NOT NULL,    -- base64url subscriber public key
  auth       TEXT NOT NULL,    -- base64url auth secret
  created_at INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS subscriptions_pid ON subscriptions (pid);

CREATE TABLE IF NOT EXISTS skips (
  pid  TEXT NOT NULL,
  date TEXT NOT NULL,          -- the person's local date
  slot TEXT NOT NULL,          -- breakfast | lunch | dinner | capture | all
  PRIMARY KEY (pid, date, slot)
);
CREATE INDEX IF NOT EXISTS skips_date ON skips (date);

CREATE TABLE IF NOT EXISTS sent (
  pid  TEXT NOT NULL,
  date TEXT NOT NULL,          -- the person's local date
  key  TEXT NOT NULL,          -- capture:dinner, winback:day3, scheduled:review, ...
  at   INTEGER NOT NULL,
  PRIMARY KEY (pid, date, key)
);
CREATE INDEX IF NOT EXISTS sent_date ON sent (date);

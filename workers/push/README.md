# nouri-push

The Cloudflare Worker that sends reminder pushes to Nouri's web app (iPhone first). Design, data held, limits and open items: [docs/design/push-worker.md](../../docs/design/push-worker.md).

Plain JavaScript ES modules, no build step, no dependencies.

- `src/index.js`: routes (`/push/subscribe`, `/push/settings`, `/push/skip`, `/push/unsubscribe`) and the cron handler
- `src/schedule.js`: when a reminder is due (0012), pure functions
- `src/webpush.js`: RFC 8291 encryption and RFC 8292 VAPID, WebCrypto only
- `src/auth.js`: Firebase ID token verification and the salted pseudonym
- `src/store.js`: D1 and in-memory storage; `schema.sql`: the D1 tables
- `src/sender.js`: one cron tick; `src/copy.js`: what a push says

Tests (Node 22 and `openssl`): `npm test`. With the Auth emulator: `PUSH_AUTH_EMULATOR=127.0.0.1:9099 npm test` inside `firebase emulators:exec --only auth --project demo-nouri`.

Local run in Cloudflare's runtime (needs wrangler, not installed here): put `VAPID_PUBLIC_KEY`, `VAPID_PRIVATE_KEY` (from `npm run vapid-keys`) and `PSEUDONYM_SALT` in `.dev.vars` (git-ignored), then `npx wrangler d1 execute nouri-push-dev --env dev --local --file schema.sql` and `npx wrangler dev --env dev --local --test-scheduled`.

Nothing is deployed. Never commit `.dev.vars` or a private key.

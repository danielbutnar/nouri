# Nouri AI helper (Cloudflare Worker)

The only place the Anthropic API key lives (0005). The web app sends a message here; the Worker checks the family code, reserves the call's worst-case cost against a **hard monthly cap**, calls Claude, settles the real cost and returns structured data. It stores and logs **no message content**; what it does keep, and for how long, is listed under [Data](#data) (`src/budget.ts`).

- `POST /v1/parse` `{text, localTime}` → `{parsed: {intent, language, items[], symptoms[]}, model, usage}`. No grams or calories exist in the schema: the engine owns every number.
- `POST /v1/reply` `{text, lang, facts[{code,text}]}` → `{reply, model, usage}`. Only the language and the facts are passed to the model; `text` is still required (the app fills it with the facts' text) but never passed on, so a person's own words never reach the model for a reply. The app's output filter checks every reply before it is shown. The app no longer sends `hideNumbers`; an older app's `hideNumbers` is accepted but never passed on: telling the model that numbers are hidden would tell Anthropic that an eating-screen limit is on for that person. When numbers are hidden the app sends facts without numbers, and the model may only write numbers that are in the facts.
- `GET /v1/status` → `{available, models}` (`models` are the configured families).
- Every request needs `Authorization: Bearer <family code>` and `X-Nouri-Device: <device id>`, from an allowed origin. A family code must be at least 32 characters; shorter codes, sent or configured, never match. A missing code, or one that is shorter, longer than 256 characters or has characters other than letters, digits and `+/=_-`, is refused with `401` before anything is stored or counted; only a well-formed but wrong code counts towards the back-off below.

Errors the app handles: `401` wrong or malformed code, `429 auth_backoff` (too many different well-formed wrong codes from one address, an IPv6 address counted by its /64: after 5, it waits 1 minute, then twice as long after each further wrong code, at most 1 hour; the same old code sent again counts once; a right code clears it, and while the address waits a right code still works from a phone that used it before, so one phone with an old code cannot lock the others on the same network out; each request is checked and counted in one step, so parallel guesses are counted too), `429 monthly_cap` / `device_daily_cap` / `daily_devices_cap`, `413` too long, `422` refused, `503 upstream_limit` (Anthropic credit or spend limit) / `upstream_busy` (also when the model list cannot be read), `502 upstream_request` (Anthropic refused the request itself) / `upstream`, `500 model_family` (`MODEL_PARSE` or `MODEL_REPLY` is not a known family), `500 cap_config` (`MONTHLY_CAP_USD` is missing or not a positive amount, or `DEVICE_DAILY_CALLS` or `DAILY_DEVICES` is missing or not a positive whole number; nothing is called until it is fixed). On any error the app falls back to taps and fixed templates.

## Spending: three guards
1. **This Worker's cap** (`MONTHLY_CAP_USD`, $8 in `wrangler.toml`; if it is missing or wrong the Worker refuses every call): each call reserves its worst case first (one input token per UTF-8 byte of the prompt plus a margin for what the API adds, and the full output allowance), so the cap cannot be passed even by calls at the same time. A crash, a timeout or a lost connection charges the reservation in full.
2. **Per device per day** (`DEVICE_DAILY_CALLS`, 80) and **devices per day** (`DAILY_DEVICES`, 6), both set in `wrangler.toml` and required like the cap. The device id is sent by the phone, so these slow a lost phone or a leaked code (at most 6 × 80 calls a day) but do not stop it: a leaked code can still use up the month over some days. If a code may have leaked, replace it (`wrangler secret put FAMILY_CODES`) and enter the new one on each phone.
3. **Anthropic's own limit** set in the Claude Console (a hard stop: requests fail when it is reached).

At haiku prices a parse costs about $0.0004 (measured on the live Worker: about 3,400 input tokens, mostly the red-flag rule list in the prompt, and about 90 output tokens). $8 a month is roughly 20,000 messages.

## Deploy steps (Daniel, about 15 minutes)

1. **Anthropic Console** (console.anthropic.com, signed in as the adult account holder):
   1. Billing: buy a small amount of credit (e.g. $10, the minimum is $5). Leave **auto-reload off**.
   2. Settings › Workspaces: create a workspace named **nouri**. Set its **monthly spend limit to $10**. Also set the organization limit to $10 or more.
   3. API keys: create a key **in the nouri workspace**, named `nouri-worker`. Copy it once; don't paste it anywhere else.
2. **Cloudflare** (free plan, dash.cloudflare.com): sign up or sign in. Workers & Pages is free; no card needed for the free plan (secondary: Cloudflare's page was not opened).
3. **On your computer** (needs Node.js 20+):
   ```bash
   git clone https://github.com/danielbutnar/nouri && cd nouri/server
   npm ci
   npx wrangler login                     # opens the browser once
   npx wrangler secret put ANTHROPIC_API_KEY   # paste the key from step 1.3
   openssl rand -hex 16                        # prints a 32-character family code; keep it for step 4
   npx wrangler secret put FAMILY_CODES        # paste that code (32 to 256 letters, digits or +/=_-; any other code never works)
   npx wrangler deploy
   ```
   `wrangler deploy` prints the Worker's address, e.g. `https://nouri-ai.<your-subdomain>.workers.dev`.
   If npm says install scripts were blocked (esbuild, workerd): nothing to do for `wrangler deploy`, which was checked to bundle with `npm ci --ignore-scripts`. If a later npm asks you to approve them, approving esbuild and workerd is safe (they only unpack their own program).
   **To update** after a change (Windows PowerShell or any terminal, in the `server` folder of your main clone): `git pull`, then `npm ci --ignore-scripts`, then `npx wrangler deploy`. The family code and key stay as they are.
4. **Later, not yet: in Nouri on each phone.** Waits until typed chat is released (the AI helper row is hidden until then). Then: Me › AI helper › paste the Worker address and the family code, and each person turns the helper on with their own consent.
5. **Check now**, from your computer (put in your Worker address and family code):
   ```bash
   curl -H "Authorization: Bearer <family code>" -H "X-Nouri-Device: check-0001" https://nouri-ai.<your-subdomain>.workers.dev/v1/status
   ```
   It should print `{"available":true,...}`. This is the only check that reaches the Worker: Me › AI helper only checks on the phone that the address looks right and the code is at least 32 characters, so a mistyped code still looks set up there. `401` means the code does not match; `500 cap_config` means a limit in `wrangler.toml` is missing. Typed chat is not part of the app yet, so there is nothing to type.

**Optional extra: a Cloudflare rate-limiting rule.** The Worker already refuses a malformed code before it stores anything and slows down repeated wrong codes itself, so this is not needed. If the Worker is ever served on your own domain on Cloudflare (not the `workers.dev` address), the free plan also allows one rate-limiting rule for that domain (Security › WAF › Rate limiting rules), e.g. requests to the Worker's path counted per IP over 10 seconds, blocked for 10 seconds above a limit such as 20; Cloudflare then answers those requests itself, before the Worker runs (secondary: from Cloudflare's documentation as remembered, the page was not opened; check the plan's limits there). Nothing changes in the app.

**To stop it at once:** Cloudflare › Workers › nouri-ai › Settings › Disable, or delete the key in the Console. Nouri keeps working on taps and fixed text.

## Which model
The repo names only a model **family** (`haiku`, `sonnet` or `opus`), never a model id. For each call the Worker uses the **newest model of the configured family**: it lists the models the account can use with Anthropic's Models API, keeps the active ones of that family released no later than the family's `pricedThrough` date in `src/pricing.ts`, and picks the one with the latest release date (`src/models.ts`). The choice is cached for 24 hours per Worker instance, so a new model of the family is picked up within a day without a deploy. If the list cannot be read, the Worker answers `503 upstream_busy` and the app falls back to taps and fixed text; there is no built-in fallback id. The `model` field of each answer says which model was used.

**Thinking.** Only the `haiku` family accepts thinking turned off, so the Worker sends `thinking: disabled` only for it. For `sonnet` and `opus` the setting is left out (their current models answer 400 to it) and they think briefly at low effort. Thinking counts as output and `max_tokens` bounds it, so the reservation (the full `max_tokens` at the output price) still covers the worst case. A sonnet or opus answer can run out of room more often (`502 cut_off`, the app shows its fixed text); the eval shows whether it does.

**To switch family** (after the eval in `eval/` shows another family passes): set `MODEL_PARSE` / `MODEL_REPLY` in `wrangler.toml` to `haiku`, `sonnet` or `opus` and run `npx wrangler deploy`. Prices are kept per family in `src/pricing.ts`, each with the release date it was checked through. A newer model of the family is not used until someone checks its price on Anthropic's pricing page and moves `pricedThrough`, so a dearer new generation cannot get past the cap. The Console spend limit backs the cap as well.

## Data
- Model provider: Anthropic (Commercial Terms; Data Processing Addendum with EU Standard Contractual Clauses; inputs and outputs are not used for training and are deleted within 30 days; processing is global, there is no EU-only option). See `research/engine-hosting/05-anthropic-terms.md`.
- What is sent: for a parse, only the message the person typed or dictated and the local time; for a reply, only the language and the engine's facts for that turn. No name, profile, medicines or history.
- What is kept here (the Durable Object, `src/budget.ts`); no text of any message, and no family code in clear:
  - the money spent each month (one sum a month, kept);
  - each call's worst-case reservation until it settles (at most 10 minutes);
  - per device id, the number of calls each day, for 3 days;
  - each device id that sent a right family code, with the time of its last use, for 90 days after that last use (so a known phone is let through while its address waits);
  - for an address that sent a well-formed but wrong family code (an IPv4 address, or for IPv6 its /64 network): how many, when the last one came, how long it must wait, and a short hash of the last wrong code; kept for 24 hours after the last wrong code, and deleted at once when that address sends a right code while it is not waiting. A missing or malformed code is refused without storing anything.
  - An expired row is deleted by the next request that reads its table, so it can stay a little longer when there are no requests.
- Workers Logs are turned off for this Worker (`observability` in `wrangler.toml`).

## Develop
```bash
npm ci
npm test            # unit tests (budget guard on real SQLite, handler with a fake model)
npm run typecheck
npx wrangler dev    # local Workers runtime; put test values in .dev.vars (git-ignored)
npm run eval -- parse haiku   # family; uses its newest model; needs ANTHROPIC_API_KEY; logs tokens and cost
```

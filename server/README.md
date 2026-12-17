# Nouri AI helper (Cloudflare Worker)

The only place the Anthropic API key lives (0005). The web app sends a message here; the Worker checks the family code, reserves the call's worst-case cost against a **hard monthly cap**, calls Claude, settles the real cost and returns structured data. It stores and logs **no message content**: only monthly spend and per-device call counts (`src/budget.ts`).

- `POST /v1/parse` `{text, localTime}` → `{parsed: {intent, language, items[], symptoms[]}, model, usage}`. No grams or calories exist in the schema: the engine owns every number.
- `POST /v1/reply` `{text, lang, hideNumbers, facts[{code,text}]}` → `{reply, model, usage}`. The app's output filter checks every reply before it is shown.
- `GET /v1/status` → `{available, models}` (`models` are the configured families).
- Every request needs `Authorization: Bearer <family code>` and `X-Nouri-Device: <device id>`, from an allowed origin.

Errors the app handles: `401` wrong code, `429 monthly_cap` / `device_daily_cap` / `daily_devices_cap`, `413` too long, `422` refused, `503 upstream_limit` (Anthropic credit or spend limit) / `upstream_busy` (also when the model list cannot be read), `502 upstream_request` (Anthropic refused the request itself) / `upstream`, `500 model_family` (`MODEL_PARSE` or `MODEL_REPLY` is not a known family). On any error the app falls back to taps and fixed templates.

## Spending: three guards
1. **This Worker's cap** (`MONTHLY_CAP_USD`, default $8): each call reserves its worst case first (one input token per UTF-8 byte of the prompt plus a margin for what the API adds, and the full output allowance), so the cap cannot be passed even by calls at the same time. A crash, a timeout or a lost connection charges the reservation in full.
2. **Per device per day** (`DEVICE_DAILY_CALLS`, default 80) and **devices per day** (`DAILY_DEVICES`, default 6). The device id is sent by the phone, so these slow a lost phone or a leaked code (at most 6 × 80 calls a day) but do not stop it: a leaked code can still use up the month over some days. If a code may have leaked, replace it (`wrangler secret put FAMILY_CODES`) and enter the new one on each phone.
3. **Anthropic's own limit** set in the Claude Console (a hard stop: requests fail when it is reached).

At Haiku prices a parse costs about $0.0003 (about 1,000 input and 150 output tokens). $8 a month is roughly 25,000 messages.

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
   npx wrangler secret put FAMILY_CODES        # paste a long random code, e.g. from: openssl rand -hex 16
   npx wrangler deploy
   ```
   `wrangler deploy` prints the Worker's address, e.g. `https://nouri-ai.<your-subdomain>.workers.dev`.
4. **In Nouri** on each phone: Me › AI helper › paste the Worker address and the family code, then turn the helper on (each person gives their own consent).
5. Check: Me › AI helper shows "Ready". Type "am mâncat o ciorbă" in the chat: Nouri should propose the ciorbă for you to confirm.

**To stop it at once:** Cloudflare › Workers › nouri-ai › Settings › Disable, or delete the key in the Console. Nouri keeps working on taps and fixed text.

## Which model
The repo names only a model **family** (`haiku`, `sonnet` or `opus`), never a model id. For each call the Worker uses the **newest model of the configured family**: it lists the models the account can use with Anthropic's Models API, keeps the active ones of that family released no later than the family's `pricedThrough` date in `src/pricing.ts`, and picks the one with the latest release date (`src/models.ts`). The choice is cached for 24 hours per Worker instance, so a new model of the family is picked up within a day without a deploy. If the list cannot be read, the Worker answers `503 upstream_busy` and the app falls back to taps and fixed text; there is no built-in fallback id. The `model` field of each answer says which model was used.

**To switch family** (after the eval in `eval/` shows another family passes): set `MODEL_PARSE` / `MODEL_REPLY` in `wrangler.toml` to `haiku`, `sonnet` or `opus` and run `npx wrangler deploy`. Prices are kept per family in `src/pricing.ts`, each with the release date it was checked through. A newer model of the family is not used until someone checks its price on Anthropic's pricing page and moves `pricedThrough`, so a dearer new generation cannot get past the cap. The Console spend limit backs the cap as well.

## Data
- Model provider: Anthropic (Commercial Terms; Data Processing Addendum with EU Standard Contractual Clauses; inputs and outputs are not used for training and are deleted within 30 days; processing is global, there is no EU-only option). See `research/engine-hosting/05-anthropic-terms.md`.
- What is sent: only the message the person typed or dictated, the local time, and for replies the engine's facts for that turn. No name, profile, medicines or history.
- What is kept here: monthly spend in dollars and per-device call counts for 3 days. No text.

## Develop
```bash
npm ci
npm test            # unit tests (budget guard on real SQLite, handler with a fake model)
npm run typecheck
npx wrangler dev    # local Workers runtime; put test values in .dev.vars (git-ignored)
npm run eval -- parse haiku   # family; uses its newest model; needs ANTHROPIC_API_KEY; logs tokens and cost
```

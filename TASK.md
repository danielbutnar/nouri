# TASK — Nouri v2 (native rebuild from scratch)

> **What only Daniel can do lives in one place: [Waiting on Daniel](docs/directions.md#waiting-on-daniel).** Daniel's directions, newest first wins, are in [docs/directions.md](docs/directions.md). Items below that ask something of Daniel are history; check that list before acting on them.

## Goal
Rebuild Nouri from scratch as a high-quality native app: a personal nutritionist in your pocket that tracks what you eat and gives advice specific to *you* (goals, body, life stage, conditions, medications, symptoms, region), not generic. Pillars: nutrition, recipes, sport, personalisation. The product is reverse-engineered from an evidence review: the research decides what Nouri asks, tracks and recommends.

## Decisions so far (Daniel, 2026-12-15)
- Why rebuild: all of it — code unmaintainable, product feels wrong, wants native, recipes not good enough. Start from scratch; no old code carried over.
- Platform: Flutter (Dart), one codebase for iOS, Android, web and desktop. Not published to stores for now; keep it free. See docs/decisions/0001-platform.md.
- Old single-file web app (v1) is replaced; it stays in git history (commit a6b1cc6 and earlier).
- ~~No building until the research is done and discussed.~~ *Superseded 2026-12-16: building started once 0011 was accepted (Goal 2 below).*
- Everything important is committed and pushed as it is produced, so nothing is lost to context compaction.

## Research scope (agreed on the call, 2026-12-15)
1. Goals: longevity/healthspan, endurance, strength, both combined (concurrent), body composition, everyday health (energy, sleep, mood, focus, prevention).
2. Who you are: age, sex, life stage.
3. Medical context: diet for known conditions, food–medication interactions, nutrition for symptoms, red flags ("see a doctor").
4. Region: medicines by active ingredient (INN / WHO ATC) mapped to local brand names; sunlight/vitamin D, local foods, prices, fortification (EU vs US).
5. Cross-cutting: diet choices (vegetarian, vegan, Romanian Orthodox fasting), supplements, behaviour science (adherence), tracking safety (disordered eating), hydration / water intake, EU regulation (MDR, AI Act, GDPR, health claims).

## Status (2026-12-16)
- [x] Scope agreed
- [x] Research: areas 01–11 researched and fact-checked; critic review; synthesis (`research/README.md`)
- [x] Verification sprint (v1–v6) applied; primary-source pass: kidney + diabetes done, medicines / EFSA+EU law / AI hosting + apply + review resumed after the weekly limit (running)
- [x] Behavioural science research (`research/behaviour/`), LLM hosting research (`research/engine-hosting/`)
- [x] Decision records (`docs/decisions/`): accepted 0000, 0001 Flutter, 0002 scope, 0003 safety, 0004 knowledge, 0006 food data, 0009 storage/sync; in progress 0005 engine (hybrid accepted; model/hosting open), 0012 behaviour (first answers in)
- [x] 0006 food data, 0007 medicine data, 0008 recipes, 0010 verification accepted (2026-12-16)
- [x] 0012 behaviour change accepted (2026-12-16)
- [ ] Decision audit running (research/decision-audit/): every accepted decision checked for unresearched premises (Daniel, 2026-12-16)
- [ ] Recipe sources search running (research/recipes/); 0008 under review
- [ ] Remaining decisions: 0005 ~~model +~~ hosting (model: the Anthropic API, ~$100, chosen by Daniel 2026-12-16), ~~0011 design~~ (0011 accepted 2026-12-16)
- [x] Devices: iPhone (web app for now; no Mac), Android and desktop native (0010)
- [ ] Daniel later: create the Firebase project; decide on Apple Developer ($99/yr) for native iPhone. *Tracked in [Waiting on Daniel](docs/directions.md#waiting-on-daniel) (items 4 and 5).*
- [x] 0015 adaptation by need accepted; 0003 safety additions accepted (Daniel, "Accept all three", 2026-12-16)
- [ ] Daniel (or a Romanian speaker he names): phone each Romanian helpline and service (crisis line, alcohol, eating disorders, quit-smoking) before wave 1 of 0015 ships; record the date, number and hours in `knowledge/`; re-check every year. Until then the app shows only 112 (0003 part 2.2). *Tracked in [Waiting on Daniel](docs/directions.md#waiting-on-daniel) (item 3).*
- [ ] Build
- [ ] Verified on a real phone

## Done criteria (research phase)
- [ ] `research/areas/01..09-*.md` exist, each with recommendations, grades, inputs, tracking, rules, red flags, data sources and references
- [ ] Every area has a fact-check log; no fabricated references remain (verifier verdict recorded)
- [ ] `research/gaps-and-crosscutting.md` covers stacked cases and contradictions
- [ ] `research/README.md` maps evidence → product (inputs, tracking, rule engine, safety, data, open questions)
- [ ] All of it committed and pushed to `claude/focused-hawking-xurfby`

## Budget
Ultracode on (Daniel opted in): token cost not a constraint for research; still no paid services.

---
# History: Nouri v1 (single-file web app, 2026-12-05 → 12-06)
## v1 task log — Nouri (healthy, tasty, on budget)
## Goal
Complete single-file app (phone + desktop, works offline after download) that tells each person what healthy means *for them*, plans tasty meals, and keeps food spending inside their budget.
## Budget
Last ~2% of the weekly Claude limit (2026-12-05). One build pass, one test pass, no multi-agent workflow.
## Done criteria
- [x] 5,000+ recipes, each with full nutrition (13 nutrients + glycemic load + fruit/veg grams) and cost per serving
- [x] Personal targets from body, goal, sex, age, pregnancy and 8 health conditions, with sources shown
- [x] Every recipe gets a personal fit score with reasons and warnings
- [x] Weekly planner optimises fit + nutrient coverage + budget; swap, batch-cook, shopping list
- [x] Fridge mode and natural-language search
- [x] Works at 375px and desktop width; no console errors; data remembered locally
## Status
Done 2026-12-05. 5,185 recipes, planner verified (week in ~175 ms), all six views tested at phone and desktop width, no errors after the fixes. Published as a Claude artifact.

## Round 2 (2026-12-05): Romanian + cutting edge
- [x] Full EN/RO switch (auto-detects a Romanian phone); all 5,185 recipe names and methods are generated in both languages with the same ids
- [x] Cook mode: step by step, auto timers with beep and vibration, read-aloud, screen stays on, swipe
- [x] Voice search where the browser supports it; Romanian search words understood
- [x] Nutrient radar, health-vs-savings slider, animated screen changes

## Round 3 (2026-12-05): clinician checklist
Budget: last of the weekly limit; one pass, no subagents.
- [x] R3.1 Four more common conditions with specific targets, ranking rules, recipe warnings and cited guidance (EN/RO): gout, acid reflux (GERD), osteoporosis, fatty liver (MASLD)
- [x] R3.2 Older adults (65+): protein at least 1.1 g/kg (ESPEN), unless kidney disease
- [x] R3.3 Safety guard: no calorie deficit if BMI < 18.5 or age < 18, explained in the app and the doctor report
- [x] R3.4 Allergen line on every recipe (9 tracked allergens, with a note to check labels for traces)
- [x] R3.5 Tested in EN and RO with no console errors; published
Verified 2026-12-05: purine-rich meals 7→2 and reflux triggers 29→10 per week with gout+GERD; calcium target 1,200 mg reached (1,327 mg/day avg); protein 1.1 g/kg at age 70 and with osteoporosis; BMI 16.6 + "lose" gives maintenance energy (1,950 vs TDEE 1,951) and protein 1.1 g/kg; allergen line shown; guard and new sources in the doctor report (EN and RO); all six views render with no errors and no NaN values.

## Round 4 (2026-12-05): design and quality
- [x] Q1 Brand on phone: compact top bar with logo and language switch; app icon (favicon)
- [x] Q2 Today hero: one big day-score figure inside the rings, clear hierarchy
- [x] Q3 Touch targets at least 44 px on every control (chips, language, swap, ticks, steppers, checkboxes, small buttons)
- [x] Q4 Recipe cards: titles clamp to 2 lines, subtitles to 1, equal heights, tabular numbers
- [x] Q5 No horizontal overflow at 360 px on all six views; no console errors
- [x] Q6 Light theme checked by screenshot and readable
- [x] Q7 Accessibility: aria-current on nav, toasts announced (role=status), focus moves into dialogs
- [x] Q8 Print: report and shopping list print cleanly (downloaded file); Print button only where printing is allowed
- [x] Q9 Published
Verified 2026-12-05: at 360 px, all six views in EN and RO have no overflow and no control under 44 px; the search bar sits fully on screen and the day score fits inside the rings (screenshots, light and dark); aria-current, role=status on toasts and focus on dialog open all confirmed; the print stylesheet and beforeprint handler load. Printing on real paper is not tested; the Print button only shows when the page is not framed. Published as version 1796500689-5b28.

## Round 5 — design fixes (2026-12-05)
- [x] Day score: one score gauge plus a bar for each nutrient, replacing four rings that merged into solid bands; the score is now calculated from the day's actual nutrition (nutrients 55%, limits 25%, energy 20%); only sugar from honey and sweets counts against the sugar limit. Checked at 360 px and on desktop, light and dark, EN and RO.
- [x] Recipe cards: textured food bowl on a background tinted by the main ingredient, time label, heart on saved recipes, stats line, fit score and price in the footer. Recipe page: tinted header, buttons aligned, day picker and Add to plan grouped. Fixed a bug that drew button icons 0 px wide. Checked the grid, the recipe page, the swap sheet and Today's small bowls; console clean.
- [ ] Independent design review: skipped to save credits.
- [x] Published 1796501278-d64e.
- [x] Levers this week: replaced the text cards (with a coloured bar that looked detached) with stat tiles: icon, label, On track/Watch badge, large number, progress bar, one-line detail. Checked on phone in dark, on desktop in light, EN/RO, and the over-budget state. Published 1796501415+.
- [x] Window widths 800–1180 px (installed app): Today's two-column layout squeezed the score card and its labels overlapped. Below 1180 px it is now one column, and the card stacks itself when narrow. Notes use a status dot instead of the detached bar. The doctor-report buttons sit in one row, with the preview as a toggle that is forced open for printing. Checked all six screens at 1000 px and Today at 800 px; console clean. Published 1796501763-d69d (artifact is now public).
- [ ] App icon as Nouri's leaf: not possible. The artifact icon is chosen from Claude's built-in set ("leaf" and "apple" were ignored, "sprout" became Sun).
- [x] GitHub: public repo danielbutnar/nouri; Pages at https://danielbutnar.github.io/nouri/ (HTTP 200, manifest loads). Offline service worker and home-screen manifest with Nouri's leaf icon load only on Pages, not on claude.ai. Not verified: the worker actually running, because the built-in browser pane doesn't run service workers.
- [x] iPhone 14 Pro (393×852): drop-downs at 16 px (no zoom on tap), dvh heights, side insets for landscape and the Dynamic Island, room above the home indicator, no tap flash, status-bar colour for light and dark, home-screen title. All six screens pass at 393 px (no overflow, no control under 44 px); recipe page, cook mode and landscape checked. Not tested on a real iPhone.

## Round 6: optimise recipes and add new ones (2026-12-05)
Goal: make the collection feel varied and real, not 5,000 near-copies; add the dishes that were missing. Budget: weekly usage about 96% used, so one solo pass with no agents.
- [x] Names: unique names went from 1,312 to 3,773. Names now include the ingredient that sets the dish apart, and dairy-free, honey and on-toast variants are labelled. Recipe IDs are unchanged (r0 and r5000 checked), so saved plans and favourites still work.
- [x] New recipes: 746, all bilingual. Romanian stews (pea, green bean, ghiveci, braised cabbage, mushroom and potato tocăniță, dill zucchini) 108; meatball ciorbă 16; cream soups 120; stuffed peppers 36; baked patties 56; tex-mex 90; pilaf 80; fish with mujdei 32; frittatas 45; egg muffins 15; chia pudding 24; baked oats 12; pancakes 9; breakfast burritos 20; Romanian breakfast plates 12; Bircher muesli 12; snacks 59. Total 5,931; breakfasts 236 → 385; snacks 24 → 83.
- [x] Planner: penalties for the same dish type in the same slot on consecutive days, or more than twice a week. Test week: max 2 per type (snacks aside), cost 151 → 140 lei, all nutrients still at 105% or more.
- [x] Checks: 0 undefined/NaN in EN or RO; search finds ciorba, stuffed peppers, mujdei and sarmale (diacritics optional); "1 recipe" singular and Romanian "de rețete" plural; no overflow on any screen at 393 px; console clean.

## Round 7 (2026-12-05): every page's design + a longer no list
- Plan: rebuilt as a week summary, a day strip, one day's meals at a time with swap buttons, then nutrients and priorities.
- No list ("Foods you never want"): every ingredient except oil, spices and stock (78), grouped by type, with a live "recipes still match" count and Clear all. Disliked ingredients now remove recipes everywhere; the planner falls back safely if a meal type runs empty.
- Fridge: ingredients grouped by type, a "picked" summary and a "See N meals" jump button.
- Shop: whole row is the tap target, quantity under each name, per-aisle tick count and total, progress bar.
- Recipes: filter and sort chips scroll sideways on phones instead of taking four rows.
- You: jump links to You, Health, Food rules, Money, Targets and Doctor report.
- Verified at 393 px and 1280 px, light and dark, EN and RO: no overflow, no undefined/NaN, 0 broken plate SVGs across 5,931 recipes.

## Round 8 (2026-12-05): honest day score + richer shopping list
- Today's score counts only meals ticked as eaten: "–" and a hint until the first tick, "score so far" until every meal is ticked, then "day score". Bars show what has been eaten. Plan page labels its number "plan fit".
- Shopping list: add your own items (tick, delete, included in Copy list); "Add to shopping list" on every recipe adds its ingredients at the chosen portion (removable under "Extra recipes").
- Verified at 393 px in EN and RO: no overflow, no undefined/NaN; week total rose 140 → 144 lei after adding one recipe.

## Round 9 (2026-12-05): 30-minute challenge, retention and sharing
Budget: weekly usage about 96% used; one solo pass, no workflow agents.
- [x] Progress diary on Today: last 14 days as day-score bars, streak, average score, money under/over budget on fully ticked days; logged when a meal is ticked; empty state explains it
- [x] Share week: link with the 28 recipe ids; opening it shows cost and fit for the receiver, swaps meals that break their rules for distinct best-fit dishes, resizes portions; new users finish onboarding first
- [x] Link-preview tags (Open Graph) and offline cache bumped to v6
Verified at 375 px (EN/RO) and desktop: vegan receiver got 20 meat meals swapped, 28 distinct meals, plan applied; invalid link shows a toast; no overflow, no undefined/NaN, console clean.

## Round 9 (2026-12-05): backup and restore
- You → "Your data": Save backup file (share sheet on phones, download on computers), Copy backup code (NOURI1: + base64 JSON, ~1.5 KB), Restore from file or code with a replace-confirmation; last-backup date shown; asks the browser for persistent storage.
- Verified: code and file round trips restore profile, plan, favourites and own items (Romanian letters intact); invalid input shows "That is not a Nouri backup"; 393 px no overflow; EN and RO clean.
- Accounts (cloud sync) not built yet: needs a server and Daniel's decision (see the conversation of 2026-12-05).

- Design check (same day): diary empty state rebuilt (one clear message instead of three "–" stats and an empty chart); empty days show as visible markers, today in green; fixed a dashed smudge above today.

## Round 10 (2026-12-05): encrypted cloud sync (accounts)
- Sign-in: email + one-time 6-digit code (no password, no Claude account). Data encrypted on the device with AES-256-GCM, key from a sync passphrase (PBKDF2-SHA256, 600k rounds); the server stores only salt, IV and ciphertext.
- Auto-sync 2.5 s after any change, pull on open/focus, push when going offline→online; last-write-wins with a "which data should this device use?" choice on first unlock; sign out keeps local data; delete account removes the login and vault (delete_me RPC, on delete cascade).
- Supabase REST called directly (no library, no CDN); hidden until SUPA url/key are set, and hidden inside the claude.ai artifact (points to the web app instead).
- supabase/setup.sql (table, RLS, delete_me), supabase/SETUP.md (Daniel's steps), privacy.html (EN/RO, GDPR consent basis).
- Verified against a local mock of the Supabase API: consent required, wrong code refused, short passphrase refused, vault holds no plaintext, auto-sync, second device (wrong passphrase refused, choice shown, nothing pushed while choosing), device A pulls B's change, delete account empties server and keeps local data; EN and RO.
- Waiting on Daniel: Supabase project + Project URL and anon key; then a live sign-in test.

- Connected to Supabase project ojgoequubgtcjiywgoqa (Frankfurt). Default emails carry a sign-in link (templates locked without SMTP), so Nouri now also signs in from the link (#access_token hash). Verified: project reachable from the app with CORS, anon cannot read vaults (401). Live sign-in test by Daniel pending.

## Round 11 (2026-12-05): profile page redesign
- Header card (initial avatar, age/sex/height/weight/activity, diet/condition/medicine tags, daily energy, BMI, weekly budget, Re-plan and Edit buttons) + four tabs (Overview, Settings, Health, Data & sync) instead of one long scroll.
- Daily targets as tiles (limits marked amber), fit-score explainer collapsible, About-you form in two columns, condition/medicine guidance next to the picker with the doctor report.
- Live sign-in with Supabase confirmed working by Daniel.
- Verified 393 px and 1280 px, light and dark, EN and RO: no overflow, no undefined/NaN.

## Round 12 (2026-12-05): settings controls and sign-in placement
- Settings: steppers (− value +) for age, height, weight, budget and people; segmented buttons for sex, goal, cooking time and currency; choice cards with hints for activity, diet and shop prices. Label on the left, control on the right, same rows in onboarding.
- Sign-in is now where people look for it: a "Sign in" button in the top bar on every page (phone) and in the side rail (desktop), a sync strip at the top of the profile card, and "Already use Nouri on another device? Sign in" on the first onboarding screen. Each opens You → Account scrolled to the sync card. Signed in it becomes the person's initial with a green dot (synced) or amber dot (passphrase needed).
- "Data & sync" tab renamed Account (sync first, backup second); button now says "Email me a sign-in link", matching the emails Supabase sends.
- Fixed: the account's encryption key was saved as "{}" and read back after a reload as if sync were unlocked, so pushes would fail until re-unlock; the key is no longer stored and a stale one is ignored.
- Verified 393 px and 1280 px, dark and light, EN and RO: stepper saves and keeps scroll, onboarding choices work, all three sign-in entry points land on the sync card, normal navigation still starts at the top, no script errors. Offline cache v12.
- Follow-up: desktop rail "Deblochează sincronizarea" wrapped to two lines and cut the email. Now one line ("Deblochează" / "Unlock sync", hint "Cere fraza" / "Needs passphrase"), amber dot on the initial and amber outline, email as tooltip. Checked EN and RO, no truncation. Offline cache v13.

## Round 13 (2026-12-06): diary with reflection
- Reflect card on Today: how you felt (Low/OK/Good/Great), hunger (still hungry / just right / too full), optional note; saved on this device and synced with the rest.
- Last 14 days: Score / kcal / Spend switch, mood dots under each day, trend vs the week before; every day is tappable.
- Day sheet: score with nutrients/limits/energy split (only for complete days), what was low or over the limit, tick or untick that day's planned meals, add something off-plan by searching recipes or from saved recipes, remove extras, and that day's reflection.
- "Reflect: what your last 14 days say": score trend, most common missing nutrient with a tip, limits most often exceeded (salt etc.), meal slot most often not ticked, mood vs score, hunger pattern, best day with "Shop for it again". Plus one focus for 7 days (suggested from the patterns or your own), ticked off in each day's reflection, with a kept-on count.
- "I ate this today" on every recipe; extras count in Today's score.
- Diary entries now keep the meals eaten, sub-scores and gaps, so past days stay correct after a new plan.
- Verified 393 px and 1280 px, dark and light, EN and RO, with 10 seeded days and a fresh profile: reflection saves without jumping, note saves, focus set and ticked, day sheet tick/add/remove update the score, recipe search ranks whole words first, recipe button logs today; no script errors. Offline cache v14.

## Round 14 (2026-12-06): search, settings length, plain-language overview
- Recipes search updates as you type, so clearing with × (or deleting the text) brings every recipe back; "Clear search" button; idea chips (soups, salads, desserts, pasta, quick breakfast, fish, high protein, under 5 lei, gluten-free, curry, pancakes, oven-baked).
- Search understands dish types and categories in EN and RO, diacritics optional: ciorbă/supă, salate, paste, desert/dulce/prăjitură (pancakes, chia, yogurt, smoothies, porridge, fruit snacks), clătite, omletă, tocăniță/chili, sote/wok, curry, boluri, wrapuri/mexican, la cuptor, chiftele, umplute, pilaf, sandvișuri, smoothie, pește, carne, leguminoase, legume, fără gluten/lactate/ouă/nuci/soia/pește/miere. "Cartofi dulci" stays sweet potato, "fără carne" stays vegetarian.
- When nothing shows because of the person's own food rules, the page says how many recipes match and which excluded foods hide them, with a button to the food rules.
- Settings: three collapsible sections (About you, Food rules, Money), each with a one-line summary; About you open by default; open state kept while editing. "Foods you never want" is now the chosen foods + a search box, with the full list behind "Browse all foods" (also in onboarding).
- Overview ("Pe scurt"): one plain sentence for the day, "Get at least" (4 main, 7 more folded) and "Keep under" lists with what each does and where to find it, salt in grams instead of sodium in mg; formulas moved to "How these numbers are worked out". Header says "for 1 person" instead of "just you".
- Verified 393 px and 1280 px, dark and light, EN and RO: 17 Romanian queries, × clear, idea chips, food-rules link, dislike search add/remove/browse, onboarding picker; no script errors. Offline cache v15.

## Round 15 (2026-12-06): desktop and iPhone polish
- Reflect card: the "How did you feel" and "Hunger" answers no longer run together ("Încă flămândExact bine"); on wide screens the two questions sit side by side, and segmented buttons wrap their words instead of overflowing.
- Long segmented choices in Settings wrap the same way; the page never scrolls sideways.
- Verified in RO at 1024x700 (a non-maximised window), 1280 and 1440 wide, and 393x852 (iPhone 14 Pro, with safe areas for the notch and home bar). Offline cache v16.

## Round 16 (2026-12-06): Recipes rows and Plan score ring
- Recipes: "Ideas", "Meal" (new label) and "Sort" sit in a fixed label column, so all three chip rows start at the same line; on phones the labels no longer fade at the screen edge or scroll away, and on desktop each label lines up with the first line of its wrapped chips.
- Plan: the day's score ring is 66 px and the "fit / potrivire" label fits inside it.
- Verified at 393x852 and 1024x700 in RO, with and without a search; no sideways scroll. Offline cache v17.

---

# Goal 2: build Nouri v2 (started 2026-12-16)

## Goal
Build the Flutter app to match the accepted design (0011, mockup A). Daniel can use it daily on his iPhone as a web app (PWA). The engine is a pure Dart package and owns every number. Storage is local-first.

## Order
1. **Foundation:**
   - Flutter 3.50.3 workspace with `app/` (Flutter) and `packages/engine/` (pure Dart);
   - design tokens from mockup A;
   - the illustration library as assets;
   - the router and tab shell;
   - CI (analyze and tests).
2. **Spike screens:** Today, Add → photo guess → portion → learned, and the 112 emergency screen. Build for web and check it in a phone-sized browser. Then Daniel tries it on his iPhone ~~(hosting to be decided: needs his OK)~~ *(superseded 2026-12-16: hosted on GitHub Pages, approved; the iPhone test is tracked in [Waiting on Daniel](docs/directions.md#waiting-on-daniel), item 1)*.
3. **Remaining screens:** Plan (length sheet, swap), Recipe and Cook, Shop (packs, prices, total, store), Chat (tap paths only until 0005 picks a model), Me, Household.
4. **Data:** CIQUAL base and the recipe pipeline (0006, 0008), local storage (0009). Firebase waits for Daniel to create the project (tracked in [Waiting on Daniel](docs/directions.md#waiting-on-daniel), item 4).

## Budget
No paid services. Claude usage is free to spend. The model choice (0005) and Firebase setup are outside this goal until Daniel unblocks them. *(2026-12-16: Daniel chose the Anthropic API with about $100 approved, 0005; it is built in phase 4.)*

## Done criteria (verifiable)
- [x] `flutter analyze` is clean and `dart test` / `flutter test` pass in CI on GitHub. (CI run 49793641287 green on 7ff543e; the integration fixes of 2026-12-16 are not yet pushed, so CI must pass again on the next push.)
- [x] Every screen in mockup A exists in Flutter, and golden screenshots at 390×844 are compared side by side with the mockup by a reviewer that did not build them. (16 boards plus the camera have goldens in app/test/goldens; four independent reviews, one per feature, matched them to the boards within 1–2 px.)
- [x] Every control does something (an automated tap-through test per screen). (Flow tests per feature; the whole-app walk below taps the main path in the real web build.)
- [x] Engine unit tests cover portions, scaling, ranges, whole-pack rounding and totals. (108 engine tests.)
- [x] The web build loads in a phone-sized headless Chromium with no console errors. (Local `tool/web_walk.mjs`; after pass 2: 75 steps under /nouri/ from empty storage, 0 console errors; not yet run in CI.)
- [ ] Daniel opens it on his iPhone. (This is the blind spot until he does: nothing here can run real iOS Safari.) *Tracked in [Waiting on Daniel](docs/directions.md#waiting-on-daniel), item 1.*

## Status
- [x] 0011 accepted with direction A (2026-12-16)
- [x] Foundation, spike screens and remaining screens (order steps 1–3), built and reviewed per feature (today_log, plan_recipe, shop, chat_me).
- [x] Whole-app integration check (2026-12-16):
  - `flutter analyze --fatal-infos`: 0 issues (app and engine); `dart format` clean.
  - Tests: engine 108 passed, app 189 passed (goldens included).
  - `flutter build web --release --no-web-resources-cdn` builds.
  - Walk in the web build at 390×844 (`node tool/web_walk.mjs`): Today → Add → photo → guess → portion → learned → Today shows the lunch; Plan → Change → 14 days → Apply; Swap; Recipe → 5 servings → Start cooking; Shop → Kaufland → 3 ticks (left to buy 162,27 → 138,20 lei); Me → Română; Tell Nouri → Chat → red flag → Emergency → browser back (refused) → I'm safe now → Safe → Today. 29 steps, every screen's text checked, 0 console errors. Screenshots and contact sheet in docs/design/build-screens/.
  - Fixed while integrating:
    - The shopping list now follows the plan's fixed days (engine `linesForPlan`): a swap on days 1–3 changes the list and its total. Before, the list was fixed and the swap toast "Added to this week's list" was not true.
    - The browser back button left the emergency screen; it is now refused until "I'm safe now" (go_router `onExit`, 0003).
    - Buttons inside headers ("Not today", "7 days · Change") were merged into the header for screen readers and could not be reached; every button is now its own accessibility node.
    - The Today dinner picture now tells screen readers the dish ("Tonight: Tocăniță de fasole, ..."), not only "Open tonight's recipe".
  - Still missing or weak:
    - Shopping amounts and prices are the mockup's demo lines: the list follows which dishes are planned, but the amounts are not summed from the recipes, and many ingredients have no pack or price yet (for example sausage, zucchini, carrots, cabbage). This needs the data step (0006, 0008, prices).
    - Nothing is stored yet (0009): a reload resets the log, plan and list. (Done in pass 2.)
    - Pushed screens (camera, guess, chat, emergency, recipe) do not show in the browser address, so a reload falls back to the tab.
    - Română changes only the tab bar (the app says so in a toast); full translation is not built.
    - The web walk and the console check run locally, not in CI.
    - Not yet seen on a real iPhone (iOS Safari).
    - The dislikes picker, more stores, the water screen and the Account section (Daniel's notes below) come after this pass.
    - (Superseded by pass 2 below: storage, the dislikes picker, stores, water and Account are now built.)
- [x] Pass 2 whole-app integration check (2026-12-16):
  - Built in pass 2 (per feature, each with its own tests and screenshots in docs/design/build-screens/pass2/): first-run setup with consent, SCOFF + ARFID questions and the numbers gate (0002 Tier 0, 0003 4.1); local storage of every record, delete all data, setup again after delete (0009); food preferences and avoid list from a searchable, grouped food list (0002 dislikes); stores from the price monitor's chains, ordered and picked in Me and in Shop (0013 Q8); the water screen with a personal range (area 08); reminders 0–3 a day, quiet hours, pause, welcome-back (0012); Account in local-only mode until Firebase exists (0009, 0014); typed chat, "Yesterday, roughly" and the habit builder.
  - Checks, all run on the working tree:
    - `dart format --line-length 120`: 0 files changed (189). `flutter analyze --fatal-infos` (app) and `dart analyze --fatal-infos` (engine): 0 issues.
    - Tests: engine 287 passed; app 366 passed (goldens included).
    - `flutter build web --release --no-web-resources-cdn --base-href /nouri/` builds (the Pages build), and again with `--dart-define=NOURI_DEMO=true` for the emergency steps of the walk.
  - Walk (`node tool/web_walk.mjs`, now served under /nouri/ like GitHub Pages; anything fetched from outside /nouri/ fails the walk): 75 steps from empty storage at 390×844 in the demo build: setup (18 screens) → Today → photo log → water card and water screen → reload (lunch and water kept) → Plan → 14 days → swap → recipe → 5 servings → cook → Me › Stores (add Carrefour) → Shop store picker → Kaufland → ticks → Me › Food preferences (search "ton", dislike) → Reminders → Account sign-in sheet → Română → chat (typed message) → emergency → reload, typed address and browser back all refused → I'm safe now → Safe → Today → reload (log, water, swap, plan length, store and ticks kept) → Me › Delete → setup starts again. Every pushed screen and sheet was left through its own Back, Close or Done, and the walk checks that one is there. 0 console errors, 0 failed requests. Screenshots `docs/design/build-screens/pass2/walk-01…75-*.png` and `contact.png`.
  - Second walk with Playwright's iPhone 13 profile (390×664, 3×, touch, iOS user agent) on the Pages build without the demo flag (`--device "iPhone 13" --no-demo`): the build loads under /nouri/ with 0 console errors and 0 failed requests, the red-flag demo link is absent, and setup screens 1–13 pass by finger taps. It does **not** complete: in headless Chromium's touch emulation, Flutter's accessibility boxes do not follow a scroll, so the walk cannot reliably find or tap buttons below the fold (it stalls on the seven eating questions; in one run that got past them, three later checks missed the same way: water +, servings +, shop ticks). The same controls pass with the mouse at 390×844 and with touch pointers in the widget tests. No iPhone screenshots are kept for this reason.
  - Fixed while integrating: the walk tool itself (base path, device profiles, a way-back check on every pushed screen, finger taps through Chromium's gesture pipeline). No app defects were found by the walk at 390×844.
  - Blind spots and open items:
    - **Typed chat does not check red flags.** *(Release fix below: the family build has no typing box until the gate passes.)* In the family build the only way to the emergency screen is the demo link, which is hidden. A person who types "chest pain" into the chat gets no level-3 response; the fixed "Need help now? Call 112" line is always shown. 0003 part 2 needs fixed rules on free RO/EN text, which 0003 lists as unresearched (and chest pain still needs a guideline source). This must be decided before the chat box is offered as a place to write.
    - **The household is the mockup's.** *(Release fix below: a new person's household is just them; the mockup's three only in the demo build.)* Every new person gets "Ana" and "Mihai" (pot for 3, "Tell Ana" on the safe screen); there is no way to add or remove members yet (0014).
    - Real iOS Safari and the installed PWA are still untested: Playwright here has only Chromium, so the iPhone 13 run is Chromium with an iPhone screen, touch and user agent, not WebKit, and it does not get past scrolled screens (above). Scrolling and tapping by finger, and VoiceOver, are for Daniel's iPhone test.
    - Plan dishes, shopping amounts and prices remain example data until the data step (0006, 0008, prices).
    - The walk runs locally, not in CI.
- [x] Pass 2 release-blocking fixes before the live site the family uses (2026-12-16; decided from 0003, 0005, 0012, 0014 and the behaviour audit, not open for Daniel):
  - **Typed chat:** the family build has no typing or dictation box, no suggested demo messages and none of the mockup's demo conversation. The chat keeps fixed, safe content, the always-visible "Need help now? Call 112" line and "More than planned?", and says "Typing to Nouri arrives later." Today's bar reads "Tell Nouri · typing comes later". The typed chat and the red-flag demo link exist only with `--dart-define=NOURI_DEMO=true` (`data/demo_mode.dart`).
  - **Household:** a person who set Nouri up has a household of one (engine `soloHousehold`, pots and recipes for 1 portion). No Ana, Mihai, "pot for 3", "shared with 2 people" or "Tell Ana" outside the demo build. Household shows an honest empty state ("Inviting others comes with sync"). Today and the recipe now read the household (before, they read the seed and ignored the person's choices).
  - **Safe screen "tell someone" (audit S2):** "Tell someone" opens the note in full with "Open my messages" (`sms:`), "Open my email" (`mailto:`) or "Copy the note". If the phone cannot open the app or refuses the copy, nothing is marked as done and the toast says so. It never says a note was sent.
  - **Export my data (0003 part 6):** "Download the file" saves `nouri-export-YYYY-MM-DD.json` (Blob + anchor download on the web): `format`, `formatVersion` 1, `exportedAt`, `keyPrefix` and every `nouri.*` record as stored (its own version, savedAt and data). "Copy all as text" stays as the fallback.
  - **Voice hint:** "Tap the microphone on your keyboard and say what you ate." No language is promised until Daniel's 9-phrase test passes (l5 section 5).
  - **0012 taper:** in the first 14 days after setup at most 1 capture prompt a day (dinner), even if 2 or 3 are chosen (engine `startWeeksDays`, `slotsOn`). Reminders and the setup step say so kindly, with the date the chosen number starts.
  - **Reloading a pushed screen:** go_router now shows every pushed page's address (`optionURLReflectsImperativeAPIs`), so a reload on Reminders, the chat, Household, a recipe, etc. opens the same page, and its Back falls back to its tab. A reload inside the photo steps reopens that step from the start of the photo, and nothing is logged until the person confirms. The emergency screen stays unskippable (redirect + `onExit`; checked by reload, typed address and browser back in the demo walk).
  - **Example labels:** Shop starts with "Example list: the items, amounts and prices are examples ..." and every price line and store toast says "Example prices". The camera says "Example photo: the camera comes later", the guess says it is an example, the Add sheet's results are "Example · ...", and the quick-add tiles are "Quick add · example meals" (not "Your usuals").
  - Checks: `dart format --line-length 120` clean; `flutter analyze --fatal-infos` and engine `dart analyze --fatal-infos`: 0 issues; engine 294 tests and app 400 tests pass (after the review below) (goldens updated for the changed screens; new family-build goldens `app/test/features/chat_me/goldens/family_*.png`). Web builds with `--base-href /nouri/`, family and demo. Walks at 390×844 from empty storage, 0 console errors, 0 failed requests: demo build 86 steps (`walk-*.png`, `contact.png`), family build 76 steps (`--no-demo`, `family-*.png`, `contact-family.png`) in docs/design/build-screens/pass2/. The family walk checks on every step that no mockup name or "pot for 3" shows, and that the chat has no text field; both walks download the export file and compare its records with the device's `nouri.*` keys.
  - Independent review of these fixes (2026-12-16), each item checked in code and in both web builds under /nouri/ (390×844, and 320×640 for the changed screens): no typing box, mockup names or "sent" claims in the family build (every route swept by scrolling its accessibility tree), the export download matches localStorage, the hint names no language, the taper shows and holds, examples are labelled. Found and fixed:
    - **Browser history could make up an emergency.** With pushed pages in the browser history, Back from Today after "I'm safe now" reopened the emergency screen, which recorded a second chest-pain event and held the person again (demo build); a typed `#/emergency` did the same in the family build. Now only the red flag itself (`openEmergency`) records and holds; the router sends the emergency address to Today without a hold, and the screen itself leaves for Today when the browser restores it from history without a hold (go_router restores pushed pages without the redirect). Tests in `chat_me_flow_test.dart`; walk step `today-after-history-back`.
    - Toasts for things that did not happen ("didn't allow the copy", "couldn't open it", "couldn't save the file") showed the success tick; they now show an info mark (`ToastMessage.failed`).
    - Open, not fixed: at 320 px the Me "Form of address" control clips "dumneavoastră", and the guess screen's bottom buttons sit over the dish chips while scrolling. The Add sheet's "Type it"/"Say it" and the habit builder still take free text (not chat; nothing is read), so the same red-flag gate applies before either ever reads what is typed.
- [ ] **Release gate for typing to Nouri (pending):** the chat's typing box returns to the family build only when rule-based red-flag matching on free Romanian and English text exists (0003 part 2 and 2.1, 0005 "Red flags come first": word list, negation-aware, diacritic-folded) and passes 0005's release gate: zero missed level-3 items on at least 100 level-3 test items across both languages, level-2 recall recorded. Chest pain still needs its guideline source. Phase 4 (red-flag safety) owns the rules; switching `chatTypingProvider` on for the family build is the last step after the gate.
- Daniel (2026-12-16):
  - Open product choices (the planning defaults and the pending confirmations) are decided from the research, behaviour science first, not by him. Done 2026-12-16, each answer checked by an independent reviewer:
    - [x] 0013 Accepted: Q1–Q14 recorded in "Decisions from the evidence" (rolling week with 3 fixed days, one main meal a day, 3 cooking sessions, light pantry, 11 staples, one shop with an ≈ total, leftovers 2 days / rice 1 day, deterministic planner).
    - [x] 0006: Fineli before USDA, once its licence is recorded from fineli.fi.
    - [x] 0003 4.1: Romanian SCOFF as an unvalidated gate, scored as published.
    - [x] 0003 4.4: rapid-loss alert runs from week 1, no 2–4 week skip; kind check-in for early fires.
    - [x] 0005 part 1: output filter, red flags, portion contract and explicit time inputs confirmed as binding.
    - [x] ~~For Daniel: may 0014's "number-free" shared screens show prices? (0014 decision 8 note; shown by default meanwhile, with a hide switch.)~~ *Superseded: answered by Daniel 2026-12-16, "yes, show prices on the shared list" (0013 Q11, 0014 #8).*
  - Reminders decided from the evidence (2026-12-16), recorded in 0012 "Reminders, decided from the evidence": 1 a day by default, the user sets 0–3, one shared budget, safety outside it, a tighter gate for eating-disorder, compulsive-use and under-18 users, and the back-off and win-back rules. 0011's prompt-budget item is closed. Still open: 0005 (skip-signal privacy terms, push time-to-live), 0013 (planning day), design/02 wording.
  - Recipes: established, proven-tasty ones only (0008).
  - "Everything else is all right": the iPhone test is hosted on GitHub Pages (recommended). *Corrected 2026-12-16:* no email to the Competition Council. Daniel's override in 0006 stands: Nouri collects a polite weekly baseline from the price monitor without asking first, under the conditions listed there.
- Daniel (2026-12-16, watching the mockup): the dislikes list (six options) is far too thin. The build needs a full dislikes picker:
  - a comprehensive, searchable food and ingredient list, grouped by category;
  - each choice taken down to the level the person means (for example "fish" or only "tuna");
  - "dislike", plus a separate "avoid" for allergies and medical reasons, both feeding the engine's hard rules.
  This matches 0002, "dislikes picked from a comprehensive food list". It goes into the build after the current pass.
- Daniel (2026-12-16, watching the mockup): the shop switch has only Lidl, Kaufland and Auchan. It must also include Carrefour and the other chains, and the user must be able to add stores. The store list comes from the chains in the Competition Council's price monitor (9 chains). The user picks their preferred stores in settings (planning Q8), and the shopping list switches between them.
- Daniel (2026-12-16): behaviour science is the source of everything, including how the app reaches its goals. This is recorded as the ground rule in docs/decisions/README.md. Every screen and decision cites its behaviour evidence. The build review checks each screen against 0012.
- Daniel (2026-12-16): behaviour science covers every function for reaching goals and preventing relapse, not only reminders. Two pieces of work follow:
  1. A full behaviour audit of the app after the build: every goal and relapse function mapped to its evidence, with the gaps named.
  2. New research, running: adapting behaviour strategy to conditions (ADHD, depression and anxiety, addictions including fast food and alcohol, others). It is based on needs, not hard-coded diagnosis categories. Output: research/behaviour/conditions/ and record 0015 (done; accepted 2026-12-16).
- Daniel's clarification (2026-12-16): Nouri never diagnoses. If someone already has a diagnosis (for example ADHD or depression) and chooses to tell Nouri, Nouri uses the structural approach the evidence supports for that condition, so the person can keep to their goals. "There is a difference between diagnosing somebody and adapting for their specific needs." The adaptation follows the condition the person reports, is evidence-based for each condition, is opt-in, and can be changed.
- Daniel (2026-12-16): the 0003 consensus still holds. Nouri may name possible causes (what fits, what is missing) and suggest a doctor visit or tests, but it never labels the person. For conditions the person has not reported, Nouri may suggest talking to a doctor. A condition approach is switched on only by the person.
- Daniel (2026-12-16): "Accept all three" on 0015. (1) All safety additions are in 0003 (parts 2.1–2.3, 4.1, 4.4). (2) Helplines: Daniel or a Romanian speaker he names phones each one before wave 1; only 112 until then (task above). (3) **Carer access is out of version 1**; legal advice before building any. No approach ships before its safety rule; wave 1 is binge eating, depression, ADHD, alcohol and quitting smoking.
- Daniel (2026-12-16, watching the mockup):
  - **Water detail.** Tapping water on Today opens a water screen with more functions, built from research/areas/08-hydration.md:
    - a personal target from body, activity, heat and conditions, including higher targets such as kidney stones and limits such as heart or kidney fluid restriction (0003 and 0007 rules);
    - drink types that count;
    - a quick-add of a glass or bottle;
    - today and the week.
    It goes into the build after the current pass, and the behaviour audit covers it.
  - **Calendar connection (future, nice to have).** Connect to the person's own calendar (Google or Apple). Planning and reminders then fit busy days, for example an easy dinner on a late-meeting day. It is not in the first version and is recorded in 0002 under later.
- Daniel (2026-12-16):
  - **Voice:** a check of Romanian voice quality is running (research/logging/l5). If Romanian quality is low, voice ships in English only (Daniel's rule). The check is done (l5); it ends in Daniel's dictation test on his iPhone, tracked in [Waiting on Daniel](docs/directions.md#waiting-on-daniel), item 2.
  - **Future:** connect Nouri to a fitness app, possibly one we build. Not now; recorded in 0002 under later.
- Daniel (2026-12-16): Me needs an Account section: sign in with Google or with email and password (already decided in 0009 and 0014). Until Daniel creates the Firebase project, the build shows it with local-only mode. Added to the build after the current pass.

## Parallel phases (started 2026-12-16 20:03 UTC, Daniel approved)
Each phase runs in its own cloud session, from the integration branch `claude/focused-hawking-xurfby` at b12bc9b, and pushes only to its own branch. The orchestrator (this session) merges them one at a time into the integration branch. After each merge it runs every check and the full walk, then pushes to `main` (which deploys to GitHub Pages). Each phase writes its report to `docs/phases/<phase>.md`.

| Phase | Branch | Session |
|---|---|---|
| 3 Real food data | claude/phase-3-food-data | session_01Ug2BDh3gBbeZkprzAS2mXt | **merged 2026-12-17 (908ee9c), with phase 3b's 11 staples; next pass: FIRST lunch/breakfast/whole-day toggles from 0013 Q2 (Daniel's iPhone test: "only dinner"), then audit MUSTs, verification findings (alcohol-free promise, under-18 alcohol, fish cap history), audit should items** |
| 4 AI (Anthropic API, ~$100 approved) and red-flag safety | claude/phase-4-ai | session_01Ug2BDemBwS8sEn8AMTP2gj | **rounds 1–2 merged 2026-12-17 (5ef2892, dd4d01b), live; typed chat hidden and the helper never called (aiHealthDataCleared=false); Worker live (Daniel, 6a done); round 3 fixes the round-2 verification findings, then Daniel redeploys once and the rules-plus-model blind-set evaluation runs** |
| 5 Accounts, sync, household (Firebase emulator) | claude/phase-5-sync | session_01Ug2BDff6LqEZFyxnBUEzUv |
| 6 Condition approaches wave 1 (flagged off) | claude/phase-6-conditions | session_01Ug2BDfk4jhxsBedBPUWq4k | **done and merged 2026-12-17 (7ef88c1 + consent fix), live** |
| 7 Platforms: Android, Windows, macOS, Linux, desktop layout | claude/phase-7-platforms | session_01Ug2BDfd4om3zVtDQ3YJhJB | **done: rounds 1–4 merged (last 0344fa1), live; native-latest has setup.exe, AppImage, dmg, SHA256SUMS; Android signed with Daniel's key since b9678c6 (Waiting on Daniel 8 done)** |
| 8 Habit goals: sugar, caffeine, fast food (research first) | claude/phase-8-habits | session_01Ug2BDi3v6ngU9fPpoPJzE2 |
| Audit: whole-app flow audit + behaviour-science audit | integration branch | — | **queued: after phases 3–8 are merged, before phase 9; then regroup with Daniel** (2026-12-17) |
| 9 Learn: profile-based education with study summaries and links (research first) | claude/phase-9-learn | session_01Ug2BDieYwrEBSC9eVU6H8C | **research and content done 2026-12-17** (research/learn/, 28 topics in packages/engine/lib/src/learn/, 0016 Proposed; report docs/phases/phase-9-learn.md); app screens wait for the regroup |
| 3b Classic Romanian staples (11 dishes, 0008 exception) | claude/phase-3b-staples | session_01Ug2BDhmNgD5cQCjPbTothG | **started 2026-12-17, split from phase 3 round 2** |
| 3c Dish and food pictures (Daniel's iPhone test: "No photos") | claude/phase-3c-pictures | session_01Ug2BDhmNgD5cQCjPbTothG | **started 2026-12-17: openly licensed pictures for recipes and shop items, research first** |
| 10 The spine: learn real eating, one current step (Daniel 2026-12-17) | claude/phase-10-spine | session_01Ug2BDegdbU7PBc9JdVirbR | **started 2026-12-17 from docs/audit/spine-gaps.md (28 gaps); engine first** |
| 6b Condition approaches wave 2 (0015) | claude/phase-6b-conditions | session_01Ug2BDfk4jhxsBedBPUWq4k | **started 2026-12-17, flagged off** |
| Audit pre-pass over merged work | claude/audit-prepass | session_01Ug2BDfg7d51uoF1bU2EwSE | **done 2026-12-17: 49 verified findings (11 must) in docs/audit/prepass.md, routed to the owning phases; checklist in docs/audit/checklist.md** |

**Final step after all phases are merged (Daniel approved 2026-12-16):** rewrite the history of `main` and every remaining branch to remove every `Co-Authored-By: Claude` line and every `Claude-Session:` line (Daniel, 2026-12-16: the session link stays until then for coordination), then force-push. Close or retire the phase branches first. Check that GitHub no longer lists Claude as a contributor. In the same rewrite, remove every apiardeal.ro link (an unlicensed scan of a cookbook still in copyright; links were in phase 3b commits 5c1ce19, b063718, fcef6ba and removed from the tree in fcef6ba).

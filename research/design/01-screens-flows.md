# 01. Screens and flows: what Nouri must show, and how to navigate it

For decision [0011](../../docs/decisions/0011-design.md). Written 2026-12-16.

**How to read this file.** Part A derives every screen from the accepted decisions and the behaviour research, so screens follow the content (0011). Part B lists the main flows. Part C is outside evidence on chat versus forms, input modes, tap counts and tab structures. Part D gives three candidate navigation structures. Part E holds the recommendations, and Part F lists what could not be verified.

**Grades** (same scale as research/behaviour/README.md): A = meta-analyses of RCTs. B = RCTs, randomised or within-subject experiments, or strong, consistent studies. C = observational, qualitative, pilot, lab, expert opinion or platform guidelines. **Currency:** each source carries its publication date. "Opened" means I read the abstract or page myself on 2026-12-16. "Unverified" means I saw only a search-result summary.

**Internal shorthand.** "0003 p2" = decision 0003, part 2. "beh" = research/behaviour/README.md; "beh 02 S2" = behaviour file 02, solution 2. "R §3.2" = research/README.md, section 3.2.

---

## Summary

1. **The content needs about 100 distinct surfaces** in 14 groups (Part A; A14 provisional): about 71 full screens (10 of them Tier 0 onboarding steps), 18 sheets, about 10 cards and 2 notification surfaces, plus about 7 provisional rows for pantry and household (A14, scopes accepted in 0013 and 0014). About 17 surfaces are used daily; the daily core is Today, the capture sheet, the "here's what I understood" confirmation, plan ticks, Not today and the chat. Most others are weekly, triggered by events, or seen once.
2. **The daily job is tiny.** A counted day needs 2 captures in any mode. A bad day needs 1 tap. A weekly review takes about 60 seconds (beh §3). Navigation should make these the shortest paths, and push everything else one level down.
3. **Chat versus forms: chat wins on preference in one-off health questionnaires, but not on speed, and not on diet outcomes.**
   - In head-to-head studies of one-off health questionnaires (2020–2024; B/C), people preferred chatbots or rated them more usable. Chats were the same speed or slower, except one optimised flow-based chatbot that was faster.
   - Chatbot interventions improved fruit and vegetable intake in a 2023 meta-analysis of mostly low-quality trials, including non-randomised and pre-post designs (SMD 0.59).
   - Reviews of natural-language chatbot RCTs (2025) and of adolescent chatbot studies (2026) found inconsistent or null diet effects.
   - No trial compares chat-first with card-first navigation for *repeated daily food logging*.
4. **Safety and the engine rule out a chat-only app.**
   - Nouri must work with no model at all (offline, no consent, or the model down), through taps and forms (0005).
   - A level-3 emergency is a fixed hard stop (0003 p2), so it must sit above any chat.
   - The 16–17-year-old and low-digital-skill groups have the weakest chatbot evidence.
5. **Recommendation: a Today-first hybrid (Option A).**
   - Four destinations: Today, Plan, Chat (clearly labelled AI), Me.
   - One shared capture sheet, reachable in one tap from Today, from notifications and from inside the chat.
   - Every chat action has a tap equivalent, and both render the same engine cards.
   - Safety screens sit outside the tabs.
   - Bottom navigation bar on phones, navigation rail on tablet, desktop and web (Android and Flutter guidance; C).

---

## Part A. Screen inventory, derived from the content

**Frequency:** D = daily. W = weekly. P = periodic (every 2–4 weeks, monthly or quarterly). E = only when an event triggers it. R = rare (setup or settings). **Type:** S = full screen. Sh = bottom sheet or dialog. C = card shown inside another screen. N = notification or other out-of-app surface.

### A1. First run and safety gate

The two sources conflict on onboarding length:
- 0002 #5 sets Tier 0 at about 2 minutes, with about 14 fields.
- beh 01 S11 says "≤90 s to first log", asking only the goal, the "why", the prompt time and SCOFF.

Both can hold if the medical Tier 0 fields come first and the first log follows straight away. 0002 #5 is accepted, so only the order is open (see E8). Note for the order: the goal step (#7–16) comes before SCOFF (#17), so a weight-loss goal picked there must be re-applied *after* the gate; nothing calorie- or weight-loss-related may be shown before it (0003 p4.1).

| # | Screen | Purpose | Source | Freq | Type |
|---|---|---|---|---|---|
| 1 | Language | RO / EN, switchable later | 0002 #10 | R | S |
| 2 | Welcome and what Nouri is | Plain description, "talks through an AI, decides with fixed rules", not a doctor | 0003 p1; 09 R22 (AI Act Art. 50 disclosure) | R | S |
| 3 | Date of birth | Under 16: stop screen. 16–17: numbers off, no deficits | 0002 #4; 0003 p5 | R | S |
| 4 | Health-data consent | Separate switches per category (conditions and medicines, symptoms, labs, weight). Shown **before** any health field | 0003 p6 | R | S |
| 5 | AI-provider consent | Separate consent for sending data to the model provider. Declining keeps the tap-only app | 0003 p6; 0005 open item 3 | R | S |
| 6 | Account (optional / later) | Google or email sign-in for sync. Local use works without it | 0009 | R | S |
| 7–16 | Tier 0 steps, each with "why we ask" | Sex at birth (inclusive), height and weight, country and city, goals and "why", pregnancy and breastfeeding, eating pattern and Orthodox fasting level, allergies (EU 14 + severity), conditions checklist, medicines (brand or INN search, "none" in 1 tap), clinician-set limits | R §3.2; 0002 #5 | R | S |
| 17 | Eating-disorder history + SCOFF | Exact published wording. Comes before any numbers or weight feature. Binge-eating screen when the goal is weight | 0003 p4; beh §4 fix 1 | R (repeat every 3 months if numbers are on) | S |
| 18 | Numbers on or off | One clear question. Shown **locked off, with the reason** for under-18s, a positive screen or ED history | 0002 #3; 0003 p4 | R | S |
| 19 | Activity level | Rough activity level, and whether the person trains | R §3.2 | R | S |
| 20 | Routine and contact | Usual meal times, 0–1 prompt a day (default 1, tapering), quiet hours. Safety messages sit outside the budget | 0012 (engagement defaults: at most 1 prompt a day; overrides beh §3's 0–3) | R | S |
| 21 | Safety-gate result | Fixed vetted text, no LLM. What changes (e.g. "no calorie targets"), with support links when the screen is positive | beh §2 stage 0; 0003 p4 | R | S |
| 22 | First log | The capture sheet (A3 #31), then the first personal observation | beh 01 S11 | R | S |

### A2. Today (home) and week

| # | Screen | Purpose | Source | Freq | Type |
|---|---|---|---|---|---|
| 23 | **Today** | Meal-slot cards (same as usual / photo / mic / skip); "This week: n of 7 days counted" ring (5-of-7 target, no streak); the current habit card with a Yes / Partly / Not today tick; the **Not today** button; the **Craving now** button; today's fasting type for fasting users; at most one message | beh §1 P1, P3, P6; 0012 | D | S |
| 24 | Not today confirmation | "Logged as a rest day. Tomorrow is a new day." Prompts pause for 24 h. The day counts as handled | beh P4; 0012 | E (D on bad days) | Sh |
| 25 | Day rating | good / OK / hard faces plus optional chips (stress, tired, busy, social, travel, unwell, rather not say) | beh P4 | D (optional) | C |
| 26 | Day detail | What was captured, in words or numbers (per the setting), with confidence. Edit or delete entries | beh P5 S4; 0003 p4 | D | S |
| 27 | **Week view** | Counted days; 7-day averages (food groups, fibre, salt, protein, in words if numbers are off); confidence badge (high ≥5 counted days, medium 3–4, low ≤2); one insight | R §4.3; beh P5 S4 | W | S |
| 28 | Morning recall card | "How did yesterday go?" in 60–90 s. Only if agreed. Stored as `source = recall` | beh P4 S4, P5 S2 | E | C |
| 29 | Good-day reflection | "What made today work?", saved to the user's coping list | beh §3 | E | Sh |
| 30 | Welcome back | After a gap: insight, never a list of missed days. "Start today" or "Start [Monday / 1st]" | beh P1; 01 S5 | E | S |

### A3. Capture (logging modes, the "capture ladder")

| # | Screen | Purpose | Source | Freq | Type |
|---|---|---|---|---|---|
| 31 | **Capture sheet** | One sheet for every mode, ordered by burden: day rating → food-group or "watch foods" ticks → "same as usual" / "my usual X" → photo → voice → text → barcode → detailed (opt-in, numbers on only). Defaults to the user's lightest working rung | beh P3 S2; 02 S2 | D | Sh |
| 32 | Ticks checklist | User-chosen watch foods and food groups, one tap each | beh 02 S2 rung 2 | D | Sh |
| 33 | Camera / photo | Photo as a first draft, then confirmation | R §4.2 | D | S |
| 34 | Voice capture | Romanian or English speech, parsed by the LLM | beh P3 S4 | D | Sh |
| 35 | Barcode scanner → product | Open Food Facts lookup, labelled "from the package label (Open Food Facts)" | 0006 | D | S |
| 36 | Food search and food detail | Bundled CIQUAL/USDA data with its source shown; Romanian dishes built from ingredients | 0006 | D | S |
| 37 | **"Here's what I understood"** | Editable chips from any parsed input, re-checked by the engine before saving. Portion question for large plates, drinks and mixed dishes | beh P3; 0005 | D | Sh |
| 38 | Feedback after a log | One personal observation within about 2 s, from the engine | beh P1; 01 S1 | D | C |
| 39 | Drinks quick-add | Cup / glass / bottle presets. Caffeine, sugar and alcohol derived | R §4.2 | D | Sh |
| 40 | Forgotten-foods chips | drinks, something sweet, snack, alcohol, nothing else | beh 02 | D | C |
| 41 | "Save as my usual?" / "Still the same?" | Shown after 3 near-identical meals in 14 days, and on every 4th use | beh P3 | E | C |
| 42 | Notification quick actions | "Lunch: same as usual / photo / skip"; "Not today" | beh 02 S7; P4 | D | N |

### A4. Chat (LLM)

| # | Screen | Purpose | Source | Freq | Type |
|---|---|---|---|---|---|
| 43 | **Chat** | Messy-input logging, the daily check-in, explanations, MI-style dialogue. Persistent "AI assistant" label. Engine results (numbers, interactions, warnings) shown as the **same cards** used elsewhere. Photo and mic in the composer open the capture flow | 0005; beh 05 S3; 09 R22 | D (optional) | S |
| 44 | "What the assistant can and can't do" | First-run explanation; one-tap route to human help and 112 | beh 05 | R | Sh |
| 45 | Chat unavailable | Offline, no consent or model down: "You can still do everything with taps", with links to the tap paths | 0005 | E | C |

### A5. Safety and red flags (outside navigation)

| # | Screen | Purpose | Source | Freq | Type |
|---|---|---|---|---|---|
| 46 | Level 0: nutrition tweak | Inline tip card | 0003 p2 | D | C |
| 47 | Level 1: "Ask your doctor about a test" | Possible causes plus the confirming test for each; "see a doctor" for anything serious; never a diagnosis | 0003 p1–p2 | E | S |
| 48 | Level 2: "See a doctor soon" | No self-management beyond basics; fixed wording | 0003 p2 | E | S |
| 49 | **Level 3: emergency hard stop** | Full screen, fixed text, a call-112 button, nothing else (no food tips, no chat). Cannot be switched off. Raised by the rule engine before and after any model reply | 0003 p2; 0005 | E | S (root modal) |
| 50 | Food–medicine interaction | What the interaction does, the practical food rule, and "check with your doctor or pharmacist" where significant | 0003 p3 | E | C / S |
| 51 | Eating-disorder check-in | Shown after rapid loss, very low intake, compensatory signs, over-precision or compulsive use. Pauses deficits, hides numbers, kind words, GP and support links, re-screen | 0003 p4; beh §4, §5 | E | S |
| 52 | Binge-eating pathway | Regular-eating mode, CBT self-help links, GP letter | beh §4 fix 1 | E | S |
| 53 | Low-mood check | 2-item check. Positive twice: GP suggestion. Any urgent-risk answer goes to the level-3 hard stop (#49) via the engine's fixed rules, not a link on this screen | beh P4; 0003 p2 | P | S |

### A6. Lapse and relapse

| # | Screen | Purpose | Source | Freq | Type |
|---|---|---|---|---|---|
| 54 | Lapse screen 1 | "Thanks for logging this. Slips are part of every change…", one compassion line, one next step. Only screen shown on a bad day. **User-initiated only** for hide-numbers, ED-flagged and weight-concerned 18–25 users | beh P2; §4 fix 3 | E | Sh |
| 55 | Lapse screen 2 (optional) | Situation chips: tired / stressed / with friends / celebration / bored / … | beh 04 | E | Sh |
| 56 | Lapse map review | In weeks 2–3: "Your tricky times seem to be… Right?", then up to 3 if-then plans | beh P2 S2 | P | S |
| 57 | Pre-event plan | Before Easter, Christmas, exams or travel: enjoy fully / pick 2–3 favourites / no plan | beh P2 | E | Sh |
| 58 | Rough-stretch offer | 4th bad day in 14: one non-food step, or "not now" | beh P4 | E | Sh |
| 59 | Short-sleep plan card | A plan card, no target, no extra prompts | beh P4 S3 | E | C |
| 60 | "What changed?" (14-day gap) | Simplify, pause, or switch goal | beh §5 | E | S |
| 61 | Taking a break | "Tracking isn't good for me right now": stops win-back messages and shows support. Also "Pause Nouri for N days" | beh P1; 05 | E | Sh |

### A7. Plans, ladders and habits

| # | Screen | Purpose | Source | Freq | Type |
|---|---|---|---|---|---|
| 62 | Baseline tiles | 8 picture-tile frequency questions (weeks 1–2) | beh §2 stage 2 | R | S |
| 63 | Barrier check | 6-item COM-B quick check, asked conversationally if chat is on | beh §2 stage 3 | P | S |
| 64 | **Ladder** | 5–8 steps from the user's own baseline, ordered by impact × ease; user picks the start; one active change | beh P6; 03 S3 | W | S |
| 65 | If-then plan builder | "When/where… I will… Backup…". Flags "not / no / avoid / nu / fără / evit" with a positive rewording prompt. Importance and confidence rulers set the step size | beh P6; 03 S1 | E | S |
| 66 | Habit detail and automaticity check | 4-item check every 14 days; "Missing a day doesn't reset anything." | beh P6; 03 S2 | P | S |
| 67 | Step-down offer | "This seems to be your habit now. Want fewer reminders for it?" | beh §2 stage 7 | P | Sh |
| 68 | Craving now | Rate 0–10 → hunger check first → surf it (60-s audio) / delay 10 min / have it mindfully | beh P6; gaps S2 | E | S |
| 69 | Food-rules check | Shown at ≥4 active caps or pledges: "People usually do better with fewer rules…" | beh §4 fix 4 | E | Sh |

### A8. Weekly, monthly and maintenance

| # | Screen | Purpose | Source | Freq | Type |
|---|---|---|---|---|---|
| 70 | **Weekly review** | About 60 s, at the user's chosen time: counted days, one insight, keep / adjust / make easier, next week's goal (one step above baseline, never above 6/7) | beh §3; 0012 | W | S (card sequence) |
| 71 | Monthly check | 4 motivation items, the guilt item, the "I have to open Nouri" item, optional mood; monthly summary in the user's words | beh §3, §6 | P | S |
| 72 | Quarterly "re-choose your why" + re-screens | SCOFF every 3 months if numbers are on; life-stage re-ask | 0003 p4; R §4.4 | P | S |
| 73 | Maintenance setup | Behaviour band by default. Weight zone (±1.5 kg) only by opt-in, with numbers on and a negative screen | 0012 (answered 2026-12-16) | R | S |
| 74 | Drift check-in / reset block | Problem-solving card; an offer of a 2–4-week reset | beh §5 | E | S |

### A9. Food, recipes, plans and prices

| # | Screen | Purpose | Source | Freq | Type |
|---|---|---|---|---|---|
| 75 | Meal plan | Default one week; the period is user-chosen (e.g. 3 days, 2 weeks, only some meals). Plans respect every rule automatically (allergies, medicines, pregnancy, fasting day). Cost per day in RON (estimated) | 0003 p3, p5; 0008; 0013 scope 1–2 | W | S |
| 76 | Recipe browser | ~150 recipes at launch per 0008 point 2, but 0008 is under review with a target of 10,000–15,000 taste-checked recipes, so the browser must be built for search and filtering at that scale. Filters: meal type, fast-day type, time, cost, equipment, liked/disliked ingredients. Safety-rule exclusions are applied silently by the engine, not offered as filters | 0008 (under review, 2026-12-16) | W | S |
| 77 | Recipe detail | Grams plus household measures, steps, nutrients (or words), allergens, fast-day tag, cost per serving labelled "estimated", sources | 0008; 0006 | W | S |
| 78 | Cook mode | Step-by-step with timers, screen kept on | 0008 | W | S |
| 79 | Shopping list | Built from the plan **minus what is already at home** (0013 scope 3); estimated RON prices, dated, "prices are estimates". Split by store and weekly supermarket prices only if research/prices supports it (0013 premise, unresearched; 0002 #15 says estimates, no scraping) | 0002 #15; 0006; 0013 | W | S |

### A10. Medicines and supplements

| # | Screen | Purpose | Source | Freq | Type |
|---|---|---|---|---|---|
| 80 | Medicines list | Brand → INN/ATC from the bundled ANMDMR list. Never dose changes | 0007; 0003 p3 | R / P | S |
| 81 | Add medicine / supplement | Search by brand ("Trombostop") or active ingredient; Tier 1 timing questions follow | 0007; R §3.3 | E | S |
| 82 | Interaction and timing detail | The food rule and its source (SmPC), plus a doctor or pharmacist prompt | 0003 p3 | E | S |
| 83 | Medicine timing reminder (optional) | E.g. levothyroxine on an empty stomach | R §4.2 | D (if set) | N |
| 84 | Monthly medicine review | "Anything changed?" | R §4.4 | P | Sh |

### A11. Orthodox fasting

| # | Screen | Purpose | Source | Freq | Type |
|---|---|---|---|---|---|
| 85 | Fasting calendar | Day types (strict / oil / fish), by the user's level | 0002 #9 | W | S |
| 86 | Pre-fast plate guide + calcium check | Shown before long fasts. VKA users get the INR-check prompt at the start and end | 0002 #9; gaps S7 | E | S |
| 87 | Weekly "which fasting habit do you like?" chip | No weight framing | gaps S7 | W (in fasts) | C |
| 88 | Post-feast carry-forward | One habit to keep | gaps S7 | E | Sh |

### A12. Profile, body and data sources

| # | Screen | Purpose | Source | Freq | Type |
|---|---|---|---|---|---|
| 89 | Just-in-time question sheet | One reusable sheet for every Tier 1 field, asked the first time a feature needs it, with "why" | R §3.3 | E | Sh |
| 90 | Profile (Tier 2) | Labs (both unit systems), home BP, symptom diary, salt type, mineral water, budget and stores, routine anchors | R §3.4 | R | S |
| 91 | Weight (opt-in only) | Smoothed trend only. Hidden in numbers-off mode | R §4.2; 0003 p4 | D / W (opt-in) | S |
| 92 | Training sessions | Manual entry or synced | R §4.2 | E | S |
| 93 | Connected sources | Health Connect, Garmin, Strava (Apple Health only in a future native iPhone build). Device calories shown as ranges | 0002 #17; 0010 | R | S |

### A13. Settings, consent, export and delete

| # | Screen | Purpose | Source | Freq | Type |
|---|---|---|---|---|---|
| 94 | Settings home | Entry to everything below | — | R | S |
| 95 | Numbers | On/off. Locked with the reason when forced | 0002 #3 | R | S |
| 96 | Messages | 0 or 1 prompt a day (0012 cap), quiet hours, which slot the one prompt uses. Opt-in streaks with grace days and backfilling (unavailable when SCOFF is positive or numbers are hidden) | 0012; beh §4 fix 7 | R | S |
| 97 | Consents | Per-category health data, AI provider, self-experiments (opt-in micro-randomised tests), buddy later | 0003 p6; 0012 #9 | R | S |
| 98 | Export | All data in a readable format, plus a clinician summary for a dietitian or doctor visit | 0003 p6; 0012 #2 | R | S |
| 99 | Delete everything | One tap plus one confirmation: device and server | 0003 p6 | R | S |
| 100 | Sources and about | Every rule and number traceable to its source and grade; AI disclosure; "not a medical device, private build" | 0004; 0003 p1 | R | S |
| 101 | Account and sync | Sign-in state, last sync, sign out | 0009 | R | S |

### A14. Pantry and household (provisional: scopes accepted in 0013 and 0014, mechanics still being researched)

Added in verification: 0013 and 0014 scopes were accepted on 2026-12-16 but were missing from this inventory. Rows are placeholders until research/planning and research/household report.

| # | Screen | Purpose | Source | Freq | Type |
|---|---|---|---|---|---|
| 102 | Pantry / "at home" | What is in the fridge and cupboard, so the list holds only what is missing. Update method open (barcode, "used it up" tap, deduction when a planned meal is cooked, estimates) | 0013 scope 3, open questions | W | S |
| 103 | Plan period and scope | Choose days and which meals are planned; week is the default | 0013 scope 2 | R / W | Sh |
| 104 | Household setup | Optional mode: add 2–3 or more people who eat together; individual use stays complete without it | 0014 scope 1–2 | R | S |
| 105 | Shared dish split | One dish logged once, split into each member's portion; works both when I cook and when someone cooks for me | 0014 scope 2–3 | E | Sh |
| 106 | Shared plan and list | Plan and shopping list shared across members; meals that fit every member's hard rules, or per-person variants | 0014; 0013 | W | S |
| 107 | Member privacy | What members see of each other: never another person's numbers, weight or screening results (0003 protections stay private) | 0014 open questions; 0003 p4 | R | S |
| 108 | Dish variant and portion picker | For named dishes with many versions and bowl sizes (e.g. *ciorbă de burtă*, small vs large bowl): pick the closest variant and a household-measure portion. Extends #37 | 0006; R §4.2; Daniel's logging concern (2026-12-16, recorded in the session, not yet in a decision) | D | Sh |

**Count.** 108 numbered rows (7–16 is one row covering 10 steps). By type: about 71 full screens (including the 10 Tier 0 steps), 18 sheets, about 10 cards, 2 notification surfaces, plus the 7 provisional A14 rows. (The earlier figure of "roughly 55–60 full screens" was a miscount, corrected in verification.) **Daily surfaces:** #23, 24, 25, 26, 31–40, 42, 43, 46 (about 17), plus #83 or #91 when the user has switched them on, and #108. **Weekly:** #27, 64, 70, 75–79, 85, 87. Everything else is periodic, event-triggered or rare.

---

## Part B. Main flows

Each flow states its tap budget (Nouri design choice, grade C; Part C4 explains why taps alone are a weak measure).

| # | Flow | Steps | Budget |
|---|---|---|---|
| F1 | First run | 1 → 2 → 3 (under 16 ends here) → 4 → 5 → 7–16 → 17 → 18 → 19–20 → 21 → 22 → Today | Tier 0 about 2 min (0002); first log ≤90 s after the gate (beh 01 S11) |
| F2 | Ordinary capture | Today → meal card "Same as usual" → feedback card. *Or:* capture button → photo / voice / text → "Here's what I understood" → save → feedback | 1 tap (usual); ≤4 taps + confirm (photo); feedback ≤2 s |
| F3 | Capture from a notification | Notification action "same as usual" or "skip" | 1 tap, app not opened |
| F4 | Bad day | Today "Not today" (or notification action) → confirmation → prompts paused 24 h | **1 tap** (0012) |
| F5 | Lapse | "I slipped" or a "more than planned" tag → lapse screen 1 → (optional) chips → next step. On a bad day: screen 1 only | ≤3 taps; nothing compulsory after screen 1 |
| F6 | Red flag (any entry point: chat, symptom diary, check-in) | Engine red-flag rules run first → level 3: hard stop (#49) replaces the whole UI; level 2 or 1: its screen; level 0: inline card. The model never decides the level | 0 taps to reach; 1 tap to call 112 |
| F7 | Plan and ladder | Week 2: baseline tiles → barrier check → ladder → pick a step → if-then builder → habit card on Today → daily tick → every 14 days automaticity check → step-down offer | Daily tick: 1 tap |
| F8 | Weekly review | Notification at the chosen time → 3–4 cards → set next week's goal | About 60 s |
| F9 | Return after a gap | Day 3: shame-free welcome-back nudge (0012). Day 7: fresh start (#30). Day 14: "What changed?" (#60). Day 30: monthly invite, then stop. "Taking a break" stops all of these | 1 tap to resume |
| F10 | Add a medicine | Me → Medicines → search brand → confirm INN → timing questions → interaction cards appear where relevant (plans, recipes, logs) | ≤5 taps + typing |
| F11 | Orthodox fast | 2–3 days before: pre-fast plate guide (and the INR prompt for VKA users) → calendar shows day types → plans and recipes filtered → after the feast: carry-forward | — |
| F12 | Maintenance | At goal or after 12 weeks: setup (behaviour band default) → monthly reviews → drift check-in if needed | — |
| F13 | Export / delete | Me → Settings → Export (file) / Delete (confirm) | ≤3 taps |
| F14 | Model unavailable | Any chat entry → #45 → the same task by taps | — |

---

## Part C. Evidence on navigation and structure

### C1. Chat versus forms for collecting health information

| Study (date) | Design, population | Finding (quoted from abstract where possible) | Grade | Status |
|---|---|---|---|---|
| Soni H et al., Front Digit Health, 2022. DOI [10.3389/fdgth.2022.954069](https://doi.org/10.3389/fdgth.2022.954069), PMID 36310920 | Counterbalanced within-subject experiment; health assessment by chatbot vs REDCap form; n = 206 after cleaning (mTurk) | "Most participants (69.9%) preferred the chatbot over the online form." SUS 69.7 vs 67.7, "not statistically significant". "The chatbot took longer to complete but was perceived as conversational, interactive, and intuitive. The online form received favorable comments for its familiar survey-like interface." | B (lab, single session) | Opened (abstract) |
| Nguyen MH, Sedoc J, Taylor CO, JMIR, 2024. DOI [10.2196/55164](https://doi.org/10.2196/55164), PMID 39348188 | Randomised, crowdsourced; flow-based chatbot "optimized to reduce user burden" vs form; family health history | SUS "80.2 versus 61.9 (P<.001)". Chatbot users "spent less time… (mean 5.90 vs 7.97 min)". The abstract says KIT users "reported more conditions", but the full text says the opposite and matches the numbers: "form-based users reporting more conditions on average than KIT users, respectively (10.1 vs 7.8)"; the authors note onboarding differences "may have introduced some measurement bias". Both groups showed "a mutual appreciation for the multiple-choice button response format". Negative comments: "KIT's personality, conversational pace, and ability to manage errors" | B (single session) | Opened (abstract) |
| Te Pas ME et al., JMIR Med Inform, 2020. DOI [10.2196/21982](https://doi.org/10.2196/21982), PMID 33284125 | Within-subject, n = 40 preoperative patients | "Patients preferred the chatbot questionnaire… Time to completion of both questionnaires did not differ" (men 9.00 vs 8.33 min; women 7.72 vs 7.36) | C (small) | Opened (abstract) |
| Kim S, Lee J, Gweon G, CHI 2019. DOI 10.1145/3290605.3300316 | 2 × 2: platform (web vs chatbot) × style (formal vs casual) | Per the search summary, chatbot respondents satisficed less and gave more differentiated answers; casual style helped only in the chatbot | B | **Unverified** (search summary) |
| Zarouali B, Araujo T (date not confirmed) | Chatbot vs online survey | Reported to favour the web survey for data quality | — | **Unverified** (mentioned in a search summary only) |

**What this means for Nouri.** These are **one-off questionnaires**, not a daily habit. The preference for chat is consistent. Speed is mixed: chat was the same or slower, except one flow-based chatbot with buttons that was faster. Data completeness can drop (Nguyen: fewer conditions reported). Users liked **buttons inside the chat**. That supports a hybrid: conversational framing with tap answers. Nothing here shows chat is faster for a repeated 10-second log.

### C2. Chatbots for diet behaviour (outcomes, not usability)

| Study (date) | Finding | Grade | Status |
|---|---|---|---|
| Singh B et al., npj Digit Med, 2023. DOI [10.1038/s41746-023-00856-1](https://doi.org/10.1038/s41746-023-00856-1), PMID 37353578. 19 trials to Sept 2022 | Fruit and vegetables "SMD = 0.59 [95% CI = 0.25, 0.93]"; "most trials had a low-quality rating (n = 14, 74%)"; "text-based, and artificial intelligence chatbots were more efficacious than speech/voice chatbots for fruit and vegetable consumption" | B (meta-analysis, mixed designs, low quality) | Opened (abstract) |
| Systematic review of NLP-chatbot RCTs, JMIR mHealth uHealth, 2025. DOI [10.2196/66403](https://doi.org/10.2196/66403), PMID 40503914. 7 RCTs to July 2024 | "no such evidence was found on diet or physical activity behaviors among adults or children"; users interacted a lot in general, but "not a satisfactorily high percentage of interactions specific to health behaviors" | B | Opened (abstract) |
| Mixed review of dietary conversational agents, JMIR, 2025. DOI [10.2196/78220](https://doi.org/10.2196/78220), PMID 41328816. 10 studies | Gains in some studies; "goal setting, feedback, and tailored recommendations were linked to higher satisfaction"; challenges: "unnatural conversation style, simplistic content, and limited perceived usefulness"; "high attrition" | C | Opened (abstract) |
| Adolescent AI-chatbot review, Digit Health, 2026. DOI [10.1177/20552076261509210](https://doi.org/10.1177/20552076261509210), PMID 43128941. 11 studies to Aug 2026 | "Dietary findings were null, mixed, or unfavorable"; "reporting of chatbot-specific data governance, content safety, crisis management, and adverse events was limited" | B (moderate certainty for diet, per authors) | Opened (abstract) |
| Engagement with conversational agents in cardiometabolic disease, JMIR mHealth uHealth, 2025. DOI [10.2196/67913](https://doi.org/10.2196/67913), PMID 40966680. 20 studies, 18 qualitative or quasi-experimental | "integrating redundancy and anthropomorphism were identified as effective strategies for improving engagement by increasing user autonomy and investment". Full text defines redundant features as "those that offer additional input options and delivery channels of content", and warns: "care must be taken to avoid inundating users with excessive redundancy" | C | Opened (full text, PMC12491886) |

**What this means for Nouri.** Chat can carry the coaching that 0012 needs, but the diet benefit is uncertain. For 16–17-year-olds (an allowed group, 0002 #4) it is null to unfavourable, and safety reporting in those studies was poor. "Redundancy" in that review means offering more than one way to do the same thing, which favours a hybrid. Engagement with the chat itself is not the goal: health-specific interaction was low even when general chatting was high (PMID 40503914). This fits 0012's "no chat for its own sake".

### C3. Input modes for food logging

| Study (date) | Finding | Grade | Status |
|---|---|---|---|
| Patel ML et al., JMIR Form Res, 2022. DOI [10.2196/42191](https://doi.org/10.2196/42191), PMID 36512404. Randomised pilot, n = 38 | Diet self-monitoring "median of 49% of days for detailed, 97% for simplified"; weight change −3.4 vs −3.3 kg, reported descriptively. Caveat: the simplified arm logged only "red zone foods" on a web checklist, so the arms differ in *what* is logged as well as how; this is not a mode comparison | C (pilot) | Opened (abstract) |
| Chikwetu L et al., JMIR Form Res, 2023. DOI [10.2196/46659](https://doi.org/10.2196/46659), PMID 37191989. n = 18, 28 days | Logging events "1.7 times higher in the voice arm"; active days 1.5×; dropouts 1 (voice) vs 5 (text) | C (pilot) | Opened (abstract) |
| Liu YC et al., JMIR mHealth uHealth, 2020. DOI [10.2196/20317](https://doi.org/10.2196/20317), PMID 32985999. RCT, n = 57 aged 60–90 | Voice-only "required significantly (P<.001) less time" than voice plus buttons; button group "more error prone owing to the required use of button-tapping actions"; SUS not different | B (lab, older adults) | Opened (abstract) |
| Chew HSJ et al., JMIR, 2024. DOI [10.2196/46036](https://doi.org/10.2196/46036), PMID 38713909. Single group pre-post, 1-week run-in, n = 230 completers | Photo recognition then chatbot questions on triggers at mealtimes; one feedback theme was "engaging with a simple, easy, and appealing user interface" (80 of 230 gave text feedback). "Forty-one participants reported skipping at least 1 meal… summing to a total of 578 (67.1%) of the 862 meals skipped" (a skipped-meal tally, not a logging rate) | C | Opened (abstract) |
| Zhou H et al. (NutriRAG), JAMIA, 2026. DOI [10.1093/jamia/ocag003](https://doi.org/10.1093/jamia/ocag003), PMID 41617202 | Retrieval-augmented GPT-4 classified free-text meal entries with micro-F1 82.24 | C (method) | Opened (abstract) |
| Scheel R et al., Stud Health Technol Inform, 2026. DOI [10.3233/SHTI260346](https://doi.org/10.3233/SHTI260346), PMID 42175020. n = 16 | LLM nutrition coach with a validated nutrient database: "high user acceptance, while revealing limitations in efficiency and consistency" | C | Opened (abstract) |
| López Torres JF et al., Nutrients, 2026. DOI 10.3390/nu18193233 (cited in behaviour 02 [54]) | LLM energy ICC 0.71 (text), 0.53 (with photos) on repeated identical descriptions | C | Not re-opened here |
| Foody Talk (Silva, Lu, Liang, Epstein), CHI 2025. DOI 10.1145/3706598.3713875 | Co-design of conversational food journaling; "empathetic, accountable journaling with guardrails for delegated tasks" | C | **Unverified** (search summary; crossref blocked) |
| SnappyMeal, arXiv 2511.03907 (Nov 2025) | 3-week deployment; follow-up questions raised engagement but lowered estimation accuracy | C | **Unverified** (arXiv blocked) |
| Plato, arXiv 2612.05792 (Dec 2026) | Conversational multimodal meal-logging chatbot; says more work is needed on whether conversation helps | C | **Unverified** (arXiv blocked) |

**What this means for Nouri.** The lowest-burden rungs (ticks, "same as usual") gave the most logged days (Patel). Voice is promising (Chikwetu; Liu, for older adults), but the 2023 meta-analysis favoured text over voice *chatbots* for diet outcomes. LLM parsing is good but not reliable enough to save without a confirmation step (NutriRAG; López Torres; Scheel). That justifies "Here's what I understood" (#37) as a compulsory step for parsed input, and a 1-tap path that needs no parsing at all.

### C4. How many taps should logging take?

- **No trial sets a tap target for food logging.** I found none, 2015–2026, in PubMed searches. The evidence measures **time and burden**, not taps. Detailed logging took "23.2 minutes per day… in month 1 and 14.6 minutes in month 6" of a 24-week online programme (Harvey 2019, Obesity, DOI 10.1002/oby.22382, PMID 30801989; n = 142; re-opened in verification; C, observational analysis within a programme). Those losing ≥5% logged in more often (2.4 vs 1.6 times/day), while time spent did not differ by success among those still logging (same source).
- **The "three-click rule" is not supported.** Porter (UIE, 2003) found no satisfaction drop on longer click paths, and NN/g (Laubheimer, 2019) calls it an arbitrary heuristic. Grade C. **Unverified**: nngroup.com was blocked, so this rests on a search summary.
- In Liu 2020 (above), required button taps were the main source of errors for older users. Taps cost accuracy as well as time (B, lab).
- **Practical rule for Nouri (grade C, design choice):** budget by *time and decisions*, with taps as a proxy:
  - 1 tap for the bad-day minimum and "same as usual" (decided in 0012);
  - ≤10 s for a usual meal;
  - ≤30 s for photo or voice including confirmation;
  - ≤90 s for the recall card (beh 02 measures: >180 s → simplify);
  - about 60 s for the weekly review.
  - The automated screenshot runs (0010) can count taps and time per flow as regression checks.

### C5. Tab structure and adaptive layout (platform guidance)

- **Android (opened 2026-12-16; no page date shown):** "The navigation bar can hold three to five navigation destinations across the same hierarchy level. This component translates to the navigation rail for large screens." "Although the navigation drawer can hold more than five navigation destinations, the pattern isn't as ideal as the navigation bar." For the floating action button: "Provide only one action at a time at this level." On large screens: "Don't: Use a bottom navigation bar on large screen sizes." Source: https://developer.android.com/design/ui/mobile/guides/layout-and-content/layout-and-nav-patterns. Grade C.
- **Flutter (page updated 2026-12-16):** "Generally, you want to switch between a BottomNavigationBar and a NavigationRail depending on available screen space." Source: https://docs.flutter.dev/ui/adaptive-responsive/large-screens. Grade C. This matters because 0001 and 0010 ship one Flutter codebase to phone, desktop and web.
- **Apple HIG tab bars, Material 3 navigation-bar page, WCAG 2.2 target size (2.5.8):** could not be read (blocked or empty). **Unverified.**

### C6. Constraints from Nouri's own decisions that shape navigation

1. **Tap paths are mandatory.** Nouri must work "through simple taps and forms" without the model (0005). A chat-only design would still need the full form UI, so chat-first adds a second interface rather than replacing one.
2. **The hard stop sits above navigation.** Level 3 means "Nothing else is shown" (0003 p2), so it cannot live inside a tab or a chat thread.
3. **The AI must be disclosed.** Chat must disclose AI from the first interaction (09 R22, AI Act Art. 50). A labelled Chat destination makes that disclosure permanent and obvious.
4. **Hide-numbers must hold everywhere.** Every surface must respect hide-numbers (0003 p4). Free-text chat is the hardest place to enforce it, so the engine's cards, not model prose, must carry anything numeric.
5. **iPhone runs as a web app for now.** Notifications are limited and there is no Apple Health (0010). Notification quick actions (#42) will be weaker on iPhone, so the in-app Today path must be just as short.
6. **Model terms may exclude 16–17-year-olds from chat.** The Gemini API terms read in 0005 (2026-12-16) require users to be 18+. If that provider is kept, chat is unavailable to an allowed group (0002 #4), so the tap paths must be complete, not a fallback. Another reason to reject chat-first (Option B).
7. **Romanian digital skills.** Romania has the EU's lowest basic digital skills (27.7%; gaps G33, from web summaries, **not opened**). This favours picture tiles, ticks and Romanian voice over free typing (gaps, "Low income and low digital skills").

---

## Part D. Candidate navigation structures

### Option A. Today-first hybrid (4 destinations + one capture action)

- **Destinations:** **Azi / Today** (day cards, ring, habit tick, Not today, Craving now; Day | Week toggle) · **Plan** (ladder and habits, meal plan, recipes, shopping, fasting calendar) · **Chat**, labelled "Nouri AI" (conversation; engine cards inline; capture from the composer) · **Eu / Me** (progress history, profile, medicines, data sources, settings, export and delete).
- **The one primary action:** "Add" (the capture sheet) as a FAB on Today, and also inside Chat. Safety screens, the lapse flow, the weekly review and onboarding open as full-screen routes above the tabs.
- **Adaptive layout:** bottom bar on phones, navigation rail on wider windows, plus a side panel on desktop (e.g. Today with Chat beside it).

### Option B. Chat-first

- **Destinations:** **Chat** (home: a conversation where Nouri posts the day's cards, such as capture prompts, ticks and the weekly review as a card sequence) · **Library** (recipes, plans, medicines, fasting calendar) · **Me** (progress, settings). Possibly only 2–3 destinations.
- **Logging:** typing, talking or tapping the buttons inside cards.

### Option C. Card/form-first, chat as a tool

- **Destinations:** **Today** · **Log** (capture modes, history) · **Food** (plan, recipes, shopping) · **Progress** (week, habits, reviews) · **Me**. Five destinations.
- **Chat:** only an "Ask" button in the top bar or on cards (e.g. "Explain this"), opening a sheet.

### Trade-offs

| Criterion | A. Today-first hybrid | B. Chat-first | C. Card-first, chat as tool |
|---|---|---|---|
| Taps to log a usual meal | 1 (meal card) | 1 if the card is visible in the thread; more if it has scrolled away | 1 (Today) or 2 (Log tab) |
| Bad-day 1 tap (0012) | Yes, fixed on Today | Yes, as a pinned chip; harder to keep visible | Yes |
| Works with no model (0005) | Full parity; Chat shows #45 | Weak: the home screen depends on the model; needs a full fallback UI anyway | Full parity |
| Hard stop and red flags (0003 p2) | Root modal above the tabs | Risk of a "conversation feel" around emergencies; must break out of the thread | Root modal |
| Hide-numbers enforcement | Engine cards carry numbers; chat prose filtered | Hardest: most content is model prose | Easiest |
| Fit with the evidence | Matches "redundancy" (C2) and in-chat buttons (C1); lowest-burden rungs first (C3) | Matches one-off chat preference (C1); weak and null diet evidence, especially for teens (C2) | Matches the burden evidence; under-uses the coaching that 0012 asks for |
| "No chat for its own sake" (0012, beh §4) | Chat is one destination among four | Chat *is* the app, which pushes time-in-chat | Chat is rarely seen |
| Platform guidance (C5) | 4 destinations, one FAB: inside 3–5 | 2–3 destinations; fine | 5: at the limit; Log duplicates the FAB |
| Desktop / web | Rail plus a Chat side panel | Fine, but wastes wide screens | Rail |
| Build cost | Medium: one card library serves both chat and screens | High: chat UI plus the full fallback UI | Lowest |
| Main risk | Chat may feel secondary; needs good entry points ("Tell Nouri about yesterday" on Today) | Slow, repetitive logging; safety and offline gaps | Feels like a form; weakest at recall and the coaching dialogue |

---

## Part E. Recommendations

1. **Choose Option A** (grade C: built from the evidence in C1–C3 and the constraints in C6; no head-to-head trial exists). It keeps the decided 1-tap behaviours on a fixed home screen, gives the LLM its own labelled place, and needs only one UI library.
2. **Build one card library used everywhere.** The engine returns typed results (capture-confirmation chips, observation, plan tick, interaction, red-flag level, recipe, weekly-review card). Today, Plan and Chat all render these same widgets. This enforces 0005 (the model only shows what the engine returned) and hide-numbers in one place.
3. **Use one capture sheet with the ladder built in** (#31). It opens on the user's lightest working rung. Parsed input always passes through "Here's what I understood" (#37), and the 1-tap rungs never need parsing.
4. **Put safety routes above the navigation.**
   - Level 3 replaces the whole app root and stays until the user taps call 112 or confirms "I'm safe now". The exit wording is still to be agreed and vetted.
   - Level 2 and level 1 are full screens.
   - None of them can be rendered by the model.
5. **Use adaptive navigation:** `NavigationBar` under a medium width, `NavigationRail` above it (Flutter guidance, C5). On desktop, show Today and Chat side by side.
6. **Treat time budgets as acceptance tests** (C4): bad day 1 tap; usual meal ≤10 s; photo or voice ≤30 s with confirmation; recall ≤90 s; weekly review about 60 s. Measure them in the automated screen runs (0010).
7. **Test before locking in** (grade C → B on Nouri's own data):
   - a within-person comparison, in the private build, of "Tell Nouri" (chat) versus card capture for 2 weeks each, measuring counted days, time per log and the confirmation-edit rate;
   - the template-vs-LLM rendering experiment already planned (beh §6 E5).
8. **Questions for Daniel (for 0011):**
   1. Chat as its own tab (A), or only inside Today?
   2. Onboarding order: the full Tier 0 (about 2 min, 0002) before the first log, or the safety-critical fields first and the rest just-in-time? This resolves the conflict in A1.
   3. Level-3 exit wording.
   4. Is "Week" a toggle on Today (recommended) or a fifth destination?
   5. Where do pantry and household live (A14)? Suggested: pantry and the shared list under Plan; household setup under Me; the shared-dish split inside the capture sheet.

---

## Part F. Unverified or not opened

- Kim, Lee and Gweon, CHI 2019 (DOI 10.1145/3290605.3300316): findings come from a search summary; the PDF was not opened.
- Zarouali and Araujo, chatbot vs web survey: mentioned in a search summary only. Citation and date not confirmed.
- Foody Talk, CHI 2025 (DOI 10.1145/3706598.3713875): search summary only (crossref and ACM blocked).
- SnappyMeal (arXiv 2511.03907), Plato (arXiv 2612.05792), and "When LLMs Can't Help" (arXiv 2511.20652): arxiv.org was blocked; search summaries only.
- Porter 2003 "Testing the Three-Click Rule" (UIE) and NN/g "The 3-Click Rule" (Laubheimer, 2019): nngroup.com was blocked; search summary only.
- Apple Human Interface Guidelines, tab bars: the page returned no body text.
- Material 3 navigation-bar guidelines (m3.material.io) and WCAG 2.2 SC 2.5.8 target size (w3.org): blocked.
- Android layout and navigation page: opened, but it shows no last-updated date.
- Romania's basic digital skills figure (27.7%): taken from research/behaviour/gaps.md [G33], itself from web summaries.
- López Torres 2026: cited through behaviour file 02 [54], not re-opened here. (Harvey 2019 was re-opened in verification.)
- No study found compares chat-first, card-first and hybrid navigation for *daily* food logging. This is a real evidence gap, not a search failure. The PubMed queries run on 2026-12-16 are listed below.

**Searches run (PubMed, 2026-12-16):** "chatbot versus questionnaire user experience comparative" (2018–); "conversational agent food logging dietary self-monitoring" (2018–); "virtual conversational agents versus online forms health data collection"; "large language model meal logging app usability" (2023–); "chatbot nutrition randomized controlled trial dietary intake app" (2020–); "(chatbot OR conversational agent) AND (diet OR nutrition) AND systematic review" (2022–, 27 hits, 12 screened); "food logging time burden voice photo barcode comparison app" (0 hits); "dietary assessment app time to record entry usability comparison" (0 hits); "chatbot graphical user interface comparison task efficiency health app randomized" (0 hits). Web: three searches (Kim 2019; LLM food journaling 2024–2025; Material navigation bar).

**Privacy:** no personal data was sent to any service. Only generic search terms were used.

---

## Verification

Adversarial check on 2026-12-16 by a separate agent. Sources re-opened through PubMed (abstracts, and PMC full text where marked), developer.android.com and docs.flutter.dev. No personal data was sent anywhere.

**Checked (sources re-opened):** Soni 2022 (PMID 36310920), Nguyen 2024 (39348188, full text), Te Pas 2020 (33284125), Singh 2023 (37353578), NLP-chatbot RCT review 2025 (40503914), dietary CA mixed review 2025 (41328816, full text), adolescent review 2026 (43128941), cardiometabolic CA engagement review 2025 (40966680, full text), Patel 2022 (36512404), Chikwetu 2023 (37191989), Liu 2020 (32985999), Chew 2024 (38713909, full text), NutriRAG 2026 (41617202), Scheel 2026 (42175020), Harvey 2019 (30801989). Android layout and navigation page (re-fetched 2026-12-16; still no page date) and Flutter large-screens page ("Page last updated on 2026-12-16"). Kim, Lee and Gweon CHI 2019: existence, authors, DOI and 2 × 2 design confirmed via search listings (dblp, Springer DOI page); PDF host blocked. Internal references checked: beh §2 stage 1 (≤90 s, 0–3 messages), beh §4 fixes 1, 3, 7, gaps [G33], 09 R22, 0005, 0008, 0010, 0012, 0013, 0014.

**Correct as written:** all 15 PMIDs and DOIs exist and match title, journal and year. Quotes from Soni, Te Pas, Singh, 40503914 (the "no such evidence" sentence is in its Conclusions), 41328816, 43128941, Patel, Chikwetu, Liu, NutriRAG and Scheel match the abstracts. Android quotes ("three to five navigation destinations", "Provide only one action at a time at this level", "Don't: Use a bottom navigation bar on large screen sizes") and the Flutter quote are verbatim. Grades are honest overall. Singh at B (not A) is right, because it pools non-randomised and pre-post trials, 74% low quality. The level-3 hard stop above navigation, tap parity without the model, engine-only numbers and hide-numbers enforcement all follow 0003 p2 and p4 and 0005. Option A follows from the evidence as a grade-C design inference, and the file says so.

**Fixed:**
1. *Contradiction with 0012:* #20 and #96 offered 0–3 messages a day (the research default). 0012 caps prompts at **at most 1 a day**, so both are now 0–1.
2. *Contradiction with 0012:* F9 started win-back on day 2. 0012 sets days 3, 7, 14, 30, so it now starts on day 3.
3. *Misquote (Nguyen 2024):* "reported more conditions" was quoted as if about the form. The abstract says the reverse of its own numbers. Now quoted from the full text (form 10.1 vs KIT 7.8), with the authors' measurement-bias caveat.
4. *Misreading (Chew 2024):* "67.1% of meals reported skipped" was really a tally of skipped meals among 41 participants. Corrected and quoted; n set to 230 completers, design to a 1-week pre-post.
5. *Overstatement (Harvey 2019):* grade B → C (an observational analysis within a programme). "With short sessions" is not in the source and was removed; exact minutes quoted; PMID added.
6. *Missing caveat (Patel 2022):* the simplified arm logged only red-zone foods, so the arms are not a pure comparison of input modes.
7. *Wrong journal:* PMIDs 40503914 and 40966680 are in JMIR mHealth uHealth, not JMIR. For 40966680, "redundancy" is now quoted from the full text, with the authors' warning against excessive redundancy.
8. *Miscount:* the summary said "about 75" surfaces and the count said "55–60 full screens". Tallied by type column it is about 71 full screens, 18 sheets, about 10 cards and 2 notifications; about 17 daily surfaces, not 10.
9. *Inventory gaps against accepted scopes:* pantry ("what's already at home"), a flexible plan period (0013), household mode with shared dish splits (0014), and a dish-variant and portion picker (Daniel's *ciorbă* bowl-size concern) were missing. Added as provisional section A14 (#102–108). #75 and #79 were updated for 0013. #76 notes that 0008 is under review with a 10,000–15,000 recipe target.
10. *Safety ordering (0003 p4.1):* goal selection precedes SCOFF in F1. Added the rule that a weight-loss goal is applied only after the gate. #53 now routes urgent risk to the engine's level-3 hard stop instead of a link.
11. *New constraint:* added C6.6. The Gemini terms read in 0005 require users to be 18+, so chat may be unavailable to 16–17-year-olds, which strengthens full tap parity.

**Still unverified:** Kim 2019 findings (PDF not reachable); Zarouali and Araujo; Foody Talk, SnappyMeal, Plato and "When LLMs Can't Help" (ACM and arXiv blocked); Porter 2003 and NN/g Laubheimer 2019 (three-click rule); Apple HIG, Material 3 navigation bar, WCAG 2.2 SC 2.5.8; Romania's 27.7% basic digital skills (gaps G33, search summaries only); López Torres 2026 (taken via behaviour file 02); the claim that notification quick actions are weaker in the iPhone web app (rests on 0010's "limited notifications"; no Apple source opened). The A14 rows are placeholders until research/planning and research/household report. The tap and time budgets (C4) are design choices with no trial behind them, as the file already says.

**Verdict: sound after fixes.** The evidence base is real and mostly quoted correctly. The main problems were two contradictions with 0012 (message budget, win-back day), one inverted quote, one misread statistic, an inflated grade, a miscount, and missing pantry and household screens from accepted scopes. All are now corrected. The recommendation (Option A, Today-first hybrid) stands; it is grade C by the file's own account.

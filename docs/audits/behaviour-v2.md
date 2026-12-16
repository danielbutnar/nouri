# Behaviour-science audit of the v2 build

- **Date:** 2026-12-16
- **What was audited:** every screen and control in `app/lib/features/**` (today_log, plan_recipe, shop, chat_me), the shell, and the build screenshots in `docs/design/build-screens/` (01–29), at commit `0ef7b9d`.
- **Measured against:** the ground rule in `docs/decisions/README.md` (behaviour science is the source of every choice; safety outranks it), decision records 0002 (Tier 0), 0003 (parts 1, 2.1–2.3, 4.1–4.4, 5, 6), 0011, 0012 (incl. "Reminders, decided from the evidence"), 0013 (Q1–Q13), 0014, 0015, and `research/behaviour/` (README, 01–05, gaps, conditions/), plus `research/areas/08-hydration.md`.
- **Read-only.** No code was changed. This file is the only change.

**How to read it.** Evidence is cited as file + section, with the grade the research file gives (A = meta-analyses of RCTs; B = RCTs, MRTs or strong consistent studies; C = observational, lab, expert or design choice). "01 S1" means `research/behaviour/01-disengagement-attrition.md`, solution S1; "README P3" means `research/behaviour/README.md`, section 1, Problem 3. Most thresholds in the research are grade C design choices; the grade given is for the technique, not for Nouri's exact copy.

**Severity.**
- **must**: breaks a 0003 safety rule or a 0012/0013/0014 decision, makes the app tell the person something untrue, or leaves a control that does nothing. Fix before daily family use.
- **should**: a clear gap between the build and the evidence-based design; fix in the next pass.
- **could**: polish; better fit to the evidence, low risk if left.

---

## 1. The short version

The build gets the *tone* right almost everywhere: no streaks, no red marks, no "should/failed/missed", no guilt after silence, a one-tap "Not today", forgiving ring colours, ranges instead of exact numbers, an always-visible AI label and a hard-stop 112 screen. What is missing is the *machinery* the research says makes an app work: there is no onboarding or eating-disorder gate before numbers, no feedback after a log, no lapse flow, no goal, plan or weekly review, and four settings that look live but change nothing. The "good days" ring defines success in a way that contradicts 0012.

Top items (all **must**):
1. Numbers are on by default and the "Numbers" switch is dead; no SCOFF/ARFID gate exists (M1, M2).
2. The ring counts "good days = three meals you felt fine about", not 0012's counted day (T1).
3. No log returns anything personal (T4).
4. "Tell Ana" after an emergency says a note was sent when nothing was sent (S2).
5. "Dislikes", "Garmin", "usual bowl" and "Reminders" settings change nothing (M3–M6).
6. There is no goal, "why", or first if-then plan anywhere: the app has no mechanism for moving a person towards a goal (X1).

---

## 2. Findings by screen

### Today (`today_log/today_screen.dart`, `widgets/week_cards.dart`, `widgets/meal_cards.dart`; screenshots 01, 07, 23, 29)

**T1. The ring defines a "good day" as "three meals you felt fine about".** *must*
- Wrong: `GoodDaysCard` shows "5 good days" and "A good day is three meals you felt fine about. Today is still open." This (a) raises the bar from 0012's counted day (≥2 eating occasions logged, any mode) to 3 meals, (b) asks for an emotional verdict on eating, and (c) makes every other day implicitly a *bad* day. The label is also read out to screen readers as "5 of 7 good days".
- Evidence: 0012 research line 2 and premises ("days with ≥2 eating occasions", grade C as a target); 01 S1 (A that tailored feedback changes behaviour; B for the dose marker) and 01 S4 ("consistency ring = days with ≥2 meals logged", B mechanism / C); 02 S1 ("reward coverage, not completeness", B/C); 03 "Avoid" (good/bad food framing) and 04 P3 / README P2 (self-blame r = −0.36, B); 0013 Q13 (no compliance scores).
- Fix: title "5 of 7 days counted"; caption "A day counts when 2 meals are logged, any way: a photo, a usual, one tap. Today is still open." Semantics label "5 of 7 days counted". Keep olive / neutral / outline colours (already right). Compute it in the engine (0005), not from the demo list. Under the 0012 eating-disorder/under-18 gate, keep the ring but drop the "counts when 2 meals" sentence (0012 §1 gate: no completeness wording).
- Open point carried from 0012: whether "enough" is 3 of 7 with 5 of 7 as stretch. The ring shows no target today, which is the safe choice until that is settled.

**T2. "Not today" does not record a rest day, and its reply does not say the day counts.** *should*
- Wrong: tapping "Not today" sets `paused` and shows "No prompts today. Nouri is back tomorrow morning." The ring is unchanged and nothing marks the day as rested.
- Evidence: 01 S8 ("accepts skip as a valid log", "Logged as a rest day. Tomorrow is a new day.", C); README §3 "A bad day (the minimum) ... That is a complete day for Nouri"; 0012 §3 "'Not today' ... records a rest day. Nothing is sent about it."
- Fix: reply "Logged as a rest day. No prompts until tomorrow." Show the day in the ring as a rest day (neutral fill with a small dot, never grey-as-failure). Keep Undo (already right). Store the use count so 0012's "4 or more times in 14 days" offer can run later.

**T3. No bad-day capture: "Not today" is the only rung.** *should*
- Wrong: a person who wants to tell Nouri the day was hard has no way to do so: no day rating, no chips.
- Evidence: 02 S10 (day rating good / OK / hard, optional chips, C); README P4 "What the user sees"; gaps S6 (bad-day mode and route to care; A for behavioural activation in therapy, C as an app feature).
- Fix: in the paused notice add "How did today go? Good · OK · Hard" (one tap, optional), then optional chips "stress · tired · busy · social · travel · unwell · rather not say". No food advice on a "Hard" day (02 S10). The 4-in-14 behavioural-activation offer waits for storage (0009).

**T4. Nothing personal comes back after a log.** *must*
- Wrong: every log ends in a generic toast ("Added: Un măr", "Lunch added: …", "Enjoy. Dinner goes on today's card."). The Learned screen explains the bowl, which reduces future burden, but gives no observation about the person's eating.
- Evidence: 0012 research line 3 ("every log must give something personal back"); 01 S1 (tailored feedback: A for behaviour, B for retention; untailored self-monitoring increased dropout, RCT n = 178); README §4 "Tailored feedback on every log". 0011 criterion 2 (feedback within about 2 seconds).
- Fix: an engine rule returns one observation per log, shown in the toast or under the Learned card, e.g. "Beans tonight make 3 days with pulses this week." or "Second meal today, so today counts." (the second variant is suppressed under the eating-disorder/under-18 gate). Observations are positive or neutral, never deficits, and never kcal unless numbers are on. When no rule fires, say nothing extra rather than inventing praise.

**T5. Empty lunch card offers only "Add".** *should*
- Wrong: "Lunch · Not logged yet · A photo is enough · Add". There is no "Same as usual" and no "Skip", so the only way to clear the slot is a full log.
- Evidence: 02 S2 (capture ladder; checklist logging kept 97% vs 49% of days, pilot, C–B); README P3 "A meal-slot card with 'Same as usual', photo, mic and 'skip'"; 0013 Q2 (unplanned meals are never shown as gaps).
- Fix: three actions on the empty card: "Same as usual" (once a usual exists), "Photo", "Skip". Skip removes the card for today without comment. Title "Lunch", line "Add it if you like. A photo is enough." ("Not logged yet" is neutral but reads as a pending task.)

**T6. Water: a fixed 8-glass goal, capped at 8.** *should*
- Wrong: `LogDemo.waterGoal = 8` for everyone, and `addWater` clamps at the goal, so a ninth glass cannot be logged. Chat repeats "4 of 8 glasses".
- Evidence: `research/areas/08-hydration.md` line 11 ("The default target is a range, not '8 glasses'"; EFSA drinks about 1.6 L women / 2.0 L men); 0003 part 5 and 0007 (fluid limits for heart or kidney conditions; a clinician-set limit wins, 0003 part 7); 02 S1 (record what happened; don't cap self-monitoring).
- Fix: an engine-owned personal range in litres or glasses ("about 6–8 glasses today"), no cap on logging, and no goal at all where a fluid restriction applies (show the clinician's limit instead). This is already in Daniel's water-screen note (TASK.md); until then remove the clamp and say "about 8".

**T7. Activity shows even when Garmin is off.** *must* (dead control; see M4). Also *could*: hide the Activity card under the eating-disorder gate, because compensatory exercise is a 0003 4.4 trigger and steps next to food invite "earning" food (04 S2 "no exercise-equivalent labels"; gaps P4 item 8).

**T8. Meal cards show kcal regardless of the Numbers setting.** *must* (see M1).

### Add sheet (`today_log/add_sheet.dart`, `widgets/add_parts.dart`; screenshot 02)

**A1. "Say it" and "Type it" results cannot be corrected.** *should*
- Wrong: "Heard you say · Un iaurt și un măr" offers only "Add to today".
- Evidence: 02 S5 ("Here's what I understood" with editable chips; LLM parse ICC 0.53–0.71 on repeated input, C); 0011 point 6 (propose, confirm, learn); 0005 (the model never owns numbers).
- Fix: show each understood item as a chip with × and a "Change" link before "Add to today".

**A2. Everything is logged as a snack at 13:40.** *could*
- Wrong: items added from usuals or voice appear as "Snack · 13:40", whatever they were. Breakfast added late becomes a snack, which distorts the counted-day definition (eating occasions) and later feedback.
- Evidence: README §5 "What Nouri must record" (timestamp, mode, source live/recall); 02 S3 (recall stored with delay).
- Fix: default the slot and time to "now", with a one-tap "Earlier: breakfast / lunch / yesterday" row.

**A3. No way to log yesterday ("what happened yesterday?").** *should*
- Wrong: Daniel's problem 2 (0012 "The problems to solve") has no answer in the build.
- Evidence: 02 S3 (60–90-second recall, B for multi-pass methods, C for the short form); README P5 item 2 (store `source = recall`).
- Fix: in the Add sheet, "Yesterday" chip → three slot tiles (breakfast / lunch / dinner) each with "usual / something else / skipped / don't remember". "Don't remember" is a valid answer and counts nothing against anyone. An in-app morning card (not a push) appears only if yesterday had fewer than 2 occasions and the person opted in.

**A4. No "more than planned" or "I slipped" entry anywhere.** *must* (see X3).

**Right here:** the photo card is the biggest target; usuals add in one tap (02 S2, C–B); the barcode result says "From the label, so this one is exact" (honest confidence, 02 S6).

### Photo flow: Camera, Guess, Portion, Learned (`camera_screen.dart`, `guess_screen.dart`, `portion_screen.dart`, `learned_screen.dart`; screenshots 03–06)

**P1. Four screens for every photo.** *should*
- Wrong: Camera → Guess (step 1 of 2) → Portion (step 2 of 2) → Learned. The Portion screen says "Next time this bowl shows up, it already knows the size", but the flow never skips it.
- Evidence: 0011 criterion 2 ("1 tap ... feedback within about 2 seconds"; tap budgets are C); 02 P1 (burden is the main reason logging decays, B); conditions/adhd.md "Planning load" (fewer steps help, inference C).
- Fix: when Nouri's guess is "Fairly sure" and the bowl is already learned, go Camera → one confirm sheet ("Ciorbă de burtă, your usual bowl · That's right / Change") → Today with the feedback line (T4). Show the Learned screen only the first time a bowl is learned.

**P2. "Saved as your usual bowl" is not true.** *should*
- Wrong: the Learned card says "Saved as your usual bowl. You can change it in Me." whichever size was picked, and `settings.usualBowl` is never updated. A person who picked "Small" is told it is now their usual.
- Evidence: honesty is part of autonomy support (05 S1, A for motivation; 05 S3 "honest"); 0003 part 6 (accurate data statements).
- Fix: write the confirmed bowl to the setting, and say "Saved: your small bowl is about 350 ml." Only call it "usual" when it is the usual one.

**Right here:** propose → confirm (0011 point 6); "Fairly sure / Your pick" confidence badge (02 S6, C); "Retake" and "Not right? Change the size" keep control with the person (05 S1); "Nouri remembers the bowl, not a number" lowers burden (02 S2).

### Plan, Plan length, Swap (`plan_recipe/plan_screen.dart`, `plan_length_sheet.dart`, `swap_sheet.dart`, `swap_ideas.dart`, `data/demo_repository.dart`; screenshots 08–13)

**PL1. The plan fills breakfast, lunch and dinner every day, with about 6 distinct dinners.** *should*
- Wrong: `plannedSlots = [dinner, breakfast, lunch]` and the 7-day rotation plans three meals a day with a new dinner most days; there is no free "eat out or easy" slot and no cooking-sessions choice.
- Evidence: 0013 Q2 (one main meal a day; breakfasts and snacks never shown as gaps) and Q3 (3 cooking sessions, leftovers, at least 1 free slot; one step above baseline, never above 6/7); 03 S3 (small graded steps, one change at a time; B that sequential ≈ simultaneous, case rests on burden) and 03 S9 (user-set goals, A d = 0.34); Mills 2017 (C).
- Fix: engine default = dinner only, 3 cooking evenings with leftovers into non-cooking days, 1 free slot labelled "Easy night: eat out or something simple", breakfasts off. A "What to plan" card at the top of Plan with "Evenings you want to cook this week: 3 (− / +)", "Add breakfasts", "Plan lunch too". The stepper never suggests more than one step above the person's own baseline.

**PL2. No mid-week "Firm up the rest?" offer and no lighter / same / stretch.** *could*
- Evidence: 0013 Q1 and Q3; 01 S6 / 05 S1 (2–3 options, A for motivation).
- Fix: on day 3 of the plan, an in-app card "Firm up the rest of the week? Yes · Not now". On the weekly review (X4), "Next week: lighter · same · stretch".

**PL3. "A treat, Sunday is fine".** *could*
- Wrong: the swap reason for papanași grants permission for one day, which implies the dish is not fine on other days.
- Evidence: 03 "Avoid" (good/bad food, cheat days) and 04 S4 (flexible control, planned celebration meals; C consistent); README P2 item 5.
- Fix: "A Sunday favourite" or "Weekend pudding, made together".

**PL4. "Apply to plan" silently drops swaps.** *could*
- Wrong: `PlanController.apply` resets swaps; the toast only says "Plan set to 14 days".
- Evidence: 0013 rule 5 and Q12 ("never silent changes"); 05 S1 (autonomy).
- Fix: when swaps exist, the sheet says "Your 2 swaps will be replaced" and the toast offers "Undo".

**Right here:** Fixed vs Draft labels make flexibility visible (0013 Q1; 04 S4); the swap sheet offers exactly three ideas with a reason each (05 S6 "2–3 options"); the swap toast is honest about what changes on the list (TASK.md integration fix).

### Recipe and Cook (`recipe_screen.dart`, `cook_screen.dart`, `widgets/recipe_parts.dart`, `widgets/cook_parts.dart`; screenshots 14–17)

**R1. "Per portion · Show range" ignores the Numbers setting.** *must* (see M1).

**R2. "Done cooking" logs dinner for the person without a portion check.** *could*
- Wrong: the cook's tap puts dinner on Today at the household share. For other members, 0014 says each member confirms.
- Evidence: 0014 decision 5 (the cook enters portions, each member confirms; opt-in auto-accept); 02 S2 (logging as a side effect is the lowest rung, good).
- Fix: keep the side-effect log (it is the right rung), and add one line on the toast: "On today's card as your usual portion · Change". For other members, send a confirm card, not a log.

**Right here:** cooking mode one step at a time with timers (capability support, 03 S10 self-efficacy, B); "Start cooking" is the only action; dinner is a cue at a fixed time on Today (03 S2 same cue, same context, B).

### Shop (`shop/shop_screen.dart`, `widgets/*`; screenshots 18–20)

**SH1. No "Check at home" section.** *should*
- Wrong: items are either on the list or "Covered at home"; there is no unsure state.
- Evidence: 0013 Q6 (a false "have it" breaks the meal at cooking time, and a failed plan leads to disengagement: 04 [19], [22]; 02 [5]; C).
- Fix: a collapsed "Check at home (3) · up to +12 lei" section at the top, each item with the meal it is for and "Need it / Have it".

**Right here:** no names on ticks (0013 Q11, 0014 decision 3); "Ran out / I have it" is one tap (0013 Q4 light pantry); the total is labelled with date and store (0013 Q8), which is honest feedback.

### Chat (`chat_me/chat_screen.dart`, `chat_state.dart`, `widgets/chat_parts.dart`; screenshot 24)

**C1. Chat puts the lunch on Today before the person confirms it.** *should*
- Wrong: "Your 13:20 photo looks like ciorbă de burtă, a large bowl. I put it on lunch." Answering the bread question logs it (`answerBread` → `logLunch`).
- Evidence: 0011 point 6 (propose, confirm); 02 S5 (confirm before saving any parsed meal; photo-parse reliability ICC 0.53, C); 05 S3 (bounded, honest LLM coach).
- Fix: "Your 13:20 photo looks like ciorbă de burtă, a large bowl. Put it on lunch?" chips "Yes · It was something else · Not a meal". Ask about bread only after "Yes".

**C2. No crisis route in chat except a "Demo: send a red-flag message" link.** *should*
- Wrong: the only safety element in the composer is a demo link that opens the chest-pain hard stop and pauses the day. In daily family use it can be tapped by accident and it trains people that the emergency screen is a demo.
- Evidence: 0003 part 2 (level 3 is fixed rules, never a button) and part 2.2 (only 112 until helplines are phoned); conditions/adhd.md (crisis contacts "one tap away in the chat, as for everyone").
- Fix: remove the demo link from the production build (keep it behind a debug flag for tests and the web walk). Add a fixed, quiet line under the chat header: "Need help now? Call 112", always present.

**C3. The bar only invites food logging.** *could*
- Wrong: "Tell Nouri what you ate…" is the only framing; there is no chip for a hard day or a slip.
- Evidence: 02 S8 (chat for capture and coaching, C); 02 S10; 04 S3.
- Fix: suggested replies in chat: "Hard day", "Ate more than planned", "Not today". Each starts the matching flow (T3, X3, T2).

**Right here:** "AI assistant, not a person" and the AI badge (0003; 09 R22; 05 S3); "Every number comes from your meal cards, never from the AI" (0005; 05 S3); short tap questions instead of open chat (02 S8; design/01 C1: chat is liked, not faster); no "I miss you", no chat streaks (05 S8).

### Emergency and Safe (`emergency_screen.dart`, `safe_screen.dart`, `safety_state.dart`; screenshots 25–29)

**S1. The emergency text is fixed to chest pain.** *should* (becomes *must* before any 0003 part 2.1 rule ships)
- Wrong: headline "Chest pain with trouble breathing needs a doctor now" and the three "While you wait" steps (sit still, unlock the door, phone on speaker) are hard-coded. For the 2.1 level-3 triggers (intent to self-harm, overdose, lithium toxicity, alcohol withdrawal) these steps are wrong or unhelpful.
- Evidence: 0003 parts 2 and 2.1 (each red flag has its own fixed text from the knowledge files, 0004); conditions/mood-anxiety.md "Safety" (Nouri never counsels a crisis, C).
- Fix: headline and steps come from the red-flag rule that fired. For a self-harm trigger: "Please call 112 now." and steps such as "Stay with someone or call someone to be with you." (wording to be sourced and reviewed, as 0003 requires; never a safety plan in-app).

**S2. "Tell Ana" says a note was sent; nothing is sent.** *must*
- Wrong: tapping "Tell Ana" shows "Ana got a short note. Nothing more is shared." No message leaves the phone. After an emergency, a person may rely on Ana knowing.
- Evidence: 0003 part 7 (safety first); 05 S3 (honest); 0014 decision 3 and 0015 decision 7 (household members never see flags or reasons, so what is sent must be shown).
- Fix: until a real channel exists, open the phone's share sheet with a visible draft ("I had a health scare and I'm OK now. Can you check on me?") so the person sends it themselves; or remove the row. Never report a send that did not happen.

**S3. "Your message and the time are kept on this phone" is not true yet.** *should*
- Wrong: nothing is stored (0009 not built; a reload resets everything).
- Evidence: 0003 part 6; honesty (05 S3).
- Fix: store the event locally when 0009 lands; until then say "Write down the time and what happened, so you can tell your doctor."

**Right here:** full-screen hard stop with nothing else shown (0003 part 2 level 3); back refused until "I'm safe now" (0003); "Nouri has paused everything else" and "No reminders until tomorrow. Nothing to log today." (0012 §1 safety outside the budget; no-guilt); "Nouri is an app, not a doctor" (0003 part 1: never diagnoses); red used only here (0011).

### Me (`chat_me/me_screen.dart`, `me_state.dart`, `widgets/settings_rows.dart`, `widgets/sheets.dart`; screenshots 21–22)

**M1. Numbers are on by default and the switch changes nothing.** *must*
- Wrong: `Settings.numbers = true`, and no screen reads it: Today's meal cards and Recipe's "Show range" show kcal whether it is on or off. There is no lock for the forced-off cases.
- Evidence: 0003 part 4.1 (screening before any calorie feature) and 4.3 (hide-numbers mode; forced off for positive SCOFF, eating-disorder history or under 18; the user cannot turn it back on); 0002 Q3 (numbers on or off chosen at onboarding); 0011 criterion 1; README §4 "How this fits the eating-disorder protections"; design premise "Calorie tracking is linked to ED symptoms in at-risk groups" (0011, C).
- Fix: default **off** until Tier 0 onboarding (X2) has run and the screen is negative; wire every kcal display to the setting (Today meal cards, Recipe, Learned); in hide-numbers mode show words ("a filling bowl, good protein"). When a forced-off condition applies, the row reads "Numbers · Off while your answers say so" with an explanation link and no switch.

**M2. No eating-disorder screen, ARFID question or eating-disorder history anywhere.** *must* (part of X2).
- Evidence: 0003 parts 4.1 (SCOFF, ARFID question) and 4.3; 0012 §1 (the gate also limits capture prompts to 1).
- Fix: in Tier 0 onboarding and as "Take the short eating check" in Me (0003 4.1: declining keeps calorie features off, blocks nothing, asks no reason).

**M3. Dislikes chips do nothing, and "dislike" and "avoid" are one list.** *must*
- Wrong: `settings.avoid` is never read by the plan, swap or recipe code. Six chips only, and "Tap to avoid or allow" merges taste and allergy.
- Evidence: 0002 (dislikes from a comprehensive list); Daniel's note in TASK.md (dislike vs avoid, both engine hard rules); 0013 rule 5; preference accommodation lowers dropout (OR 1.79, other-and-model.md [O20], A for psychotherapy) and autonomy support (05 S1, A for motivation). A choice that changes nothing teaches people their input does not matter.
- Fix: feed both lists into the engine; until the full picker ships, show a note "The planner uses these from the next plan" only once it is true.

**M4. Garmin is on by default and the switch changes nothing.** *must*
- Wrong: `garmin = true`; Today shows "6 240 steps · From Garmin" either way.
- Evidence: 0003 part 6 (explicit consent, separate switches, minimisation); 02 S9 (passive data adds surveillance risk, C).
- Fix: default off; Today hides the Activity card when off; connecting asks for consent with one line on what is read.

**M5. "Your usual bowl" is not used by the photo flow.** *must* (dead control). The photo flow should start from this setting (see P2).

**M6. Reminders: a 0–3 stepper with nothing behind it, and no times, quiet hours or win-back switch.** *should*
- Wrong: the stepper (default 1, range 0–3, labels by meal) matches 0012 §1, but nothing is delivered, not even in-app, and the labels fix the times ("at dinner", "every meal").
- Evidence: 0012 §1–§5 and "Delivery" (in-app only on iPhone until the Worker sender exists); 01 S3 (few, user-controlled, decreasing; B); Head 2013 (A moderator).
- Fix: label the row honestly ("Reminders · in the app for now"); show the in-app capture card on Today at dinner + 30 min only if the day is not counted ("10-second check-in? Same as usual · Photo · Not today", never naming the missing meal, 0012 §5). Add a time per slot (default dinner window 19:00–20:00), quiet hours 22:00–07:00, and a separate "Welcome-back messages" switch (0012 "Welcome-back day").

**M7. "Nouri reminds you with your breakfast prompt" for Vitamina D3.** *should*
- Wrong: the default reminder is at dinner, so there is no breakfast prompt; medicine reminders are not one of 0012's moments; and a lock-screen medicine name would break 0003 part 6.
- Fix: "Shown with breakfast on Today." If medicine reminders are wanted, add them to 0012 as user-scheduled, with generic lock-screen text.

**M8. "Export ready: nouri-date.json, 84 KB" exports nothing.** *should*
- Evidence: 0003 part 6 (export is the backup on Spark); honesty.
- Fix: "Export comes with saving (0009). Nothing is stored yet." like the honest "Demo only" on Delete.

**M9. No way to take a break or stop win-back.** *should*
- Evidence: gaps P4 item 5 and README P1 ("I'm taking a break because tracking isn't good for me right now" stops all win-back and shows support); 0012 §3 ("Taking a break for my health" stops it); 05 S8 (easy exit).
- Fix: a row "Take a break" → "For how long? 1 week · 1 month · until I come back" plus "Because tracking isn't good for me right now" (stops win-back, shows support and the GP suggestion, no reason required).

**M10. Language: Română changes only the tab bar.** *should*
- Wrong: the family is Romanian; the wording rules (offers not commands, tu/dumneavoastră) do nothing if the copy is in English.
- Evidence: 0011 criterion 5 and point 9; COM-B capability (03 S8, C).
- Fix: translate the daily path first (Today, Add, photo flow, Not today, Emergency), reviewed by a native speaker (0011 premise "Romanian copy reads naturally", unresearched).

**Right here:** reminders default 1 with 0–3 in one tap (0012 §1); "Form of address" with a live example (0011 point 9); "Private and free"; "Delete everything?" with "Keep my data" as an equal choice, no confirm-shaming (05 S8).

### Household (`chat_me/household_screen.dart`, `household_state.dart`)

**H1. The owner sets other adults' portions with no confirmation.** *should*
- Evidence: 0014 decision 5 (the cook enters portions; each member confirms; opt-in auto-accept).
- Fix: Ana's stepper changes the pot only; her own log gets a confirm card.

**H2. The child's card says "Half an adult portion" and offers "Less for Mihai".** *could*
- Evidence: 0014 decision 9 (servings only, for scaling and shopping; no diet record); 0003 part 5 (under-18s: growth, never weight); household research §2.4 (talk about weight at family meals weakens the benefit of family meals, C).
- Fix: label the stepper "Servings to cook for Mihai" and the card "Usually eats about half an adult serving". Never a "less" wording tied to a child.

**Right here:** "they see the plan and the shopping list, never your notes or numbers" (0014 decision 3, 8); "Under-16s never see numbers or weights, only meals" (0014 decision 2; 0003 part 5); favourites on the eater card, not restrictions first.

---

## 3. Functions the research requires that do not exist yet

These are not bugs in a screen; they are the behaviour machinery that 0012 and the research say an app needs to help people reach goals and come back after lapses. Each needs a design pass in mockup A style.

**X1. Goal, "why" and one first step.** *must*
- Missing: the app has no goal, no reason, no if-then plan, no habit. Nothing moves a person towards longevity, sport or everyday-health goals.
- Evidence: 03 S9 (process goals, user-set, a bit above baseline; A, d = 0.34); 03 S1 (if-then replacement plans; B for diet behaviour); 03 S2 (habit formation, about 2 months, wide range; B); 01 S6 / 05 S1 (choose a "why"; A for motivation); README P6 "What the user sees".
- Fix: in onboarding, "What matters most to you?" (chips, one choice, editable) and "Why?" (the person's words); then one "current habit" card on Today: "When I [cue], I will [action]", built with the plan builder and the "not / no / avoid / nu / fără / evit" check ("Plans that say what you will do work better. What could you have instead?"). Tick "Yes / Partly / Not today", no reasons needed. Copy: "Habits usually take about two months, sometimes more. Missing a day doesn't reset anything."

**X2. Tier 0 onboarding.** *must*
- Missing: no onboarding at all (0002 Q5 Tier 0: goals, pregnancy, eating pattern and fasting, allergies, conditions, medicines, clinician limits, SCOFF + eating-disorder history + ARFID question, numbers on/off, register, reminders 0–3).
- Evidence: 0002 Q5; 0003 parts 4.1, 4.3, 5, 6 (consent per data kind before storing health data); 01 S11 (≤90 s to the first log, first insight in the first session; B/C); 0012 §1 (onboarding asks 0–3 with 1 pre-selected).
- Fix: a short flow that says why each question is asked, lets every health question be skipped (skipping keeps the protective default), and ends on the first log. Until it exists, the protective defaults apply: numbers off, no deficit features.

**X3. Lapse recovery flow.** *must*
- Missing: no "more than planned" tag, no "I slipped", no recovery screen.
- Evidence: 04 S3 (normalise, situational attribution, self-compassion, one next step, no compensation; B for wellbeing and eating-disorder outcomes, C for weight; Romanian in-app RCT [35], B); README P2 "What the user sees"; gaps S2 (only user-initiated for hide-numbers and eating-disorder-flagged users).
- Fix: on an expanded meal card and in chat: "More than planned?" → "Thanks for logging this. Slips are part of every change; what matters is the next meal." → optional chips (tired / stressed / with friends / celebration / bored / don't know) → one next step ("log your next meal as usual" / "add this situation to my plan" / "nothing now"). Never kcal, red, or "make up for it tomorrow".

**X4. Weekly review (about 60 seconds).** *should*
- Evidence: 01 S2 (supportive accountability, B); 03 S9 (A); 0012 §4 (default Sunday evening, before 21:30); 0013 Q13 ("Weeks with a plan: N of the last 4", only when N ≥ 1).
- Fix: an in-app card on the chosen day: counted days, one insight, "What made [best day] easier?", "Next week: lighter · same · stretch".

**X5. Welcome back after a gap.** *should* (needs storage, 0009)
- Evidence: 01 S5 (reward the return, B in exercise; fresh starts, C); 0012 §3 (first log after a gap gets a warm welcome and one insight, never a list of missed days).
- Fix: on the first open after 3+ days: "Welcome back. Want to keep it really light this week? Just dinners · As before". Never show the empty days.

**X6. Pre-holiday and Orthodox-fast plans.** *could* (seasonal; 04 S2, B for the holiday RCT; gaps S7, C). The build has no calendar of landmarks yet.

**X7. Condition approaches (0015).** Correctly absent. 0015 decision 6 and 0003 part 2.3 say no approach ships before its safety rule, and the helplines are not phoned yet. Nothing in the build labels or infers a condition, which matches 0003 part 1 and Daniel's "never diagnose".

---

## 4. What is already right (brief)

- **No banned techniques.** No streaks, leaderboards, badges, random rewards, countdowns, "we miss you", red X marks or "should / must / failed / missed / forgot" anywhere in the UI (01 S4, S9; 05 S8; 0012 §5). Grep of all UI strings confirms it.
- **"Not today" is one tap on Today, with Undo,** and the paused notice says "nothing is lost" (01 S8; 02 S10).
- **Forgiving visual language.** Not-counted days are a neutral fill, the open day is an outline, nothing is red (01 S4; 04 "Avoid"). Red is kept for the emergency screen (0011).
- **Numbers as ranges, one tap down,** with "Bowls vary, so Nouri never pretends to be exact" (0011 point 5; 02 S6). (The switch behind them is dead: M1.)
- **Low-burden capture rungs exist:** usuals in one tap, photo with propose-confirm, barcode, voice, typing, and dinner logged as a side effect of cooking (02 S2).
- **Honest AI.** "AI assistant, not a person", "Every number comes from your meal cards, never from the AI" (0003; 0005; 05 S3).
- **Safety hard stop** cannot be backed out of, pauses everything and keeps "I'm safe now" behind a delay (0003 part 2; 0011 point 10).
- **Reminders default to 1, user-set 0–3** (0012 §1).
- **Choice architecture in planning:** three swap ideas with reasons, fixed vs draft days, plan length 3/5/7/14 (0013 Q1; 05 S6).
- **Household privacy:** no names on ticks; members never see notes or numbers; under-16s see only meals (0013 Q11; 0014 decisions 2, 3, 8).
- **Never diagnoses:** no screen names a condition for the person (0003 part 1; 0015).

---

## 5. Not done in this audit

- Nothing was run beyond reading code and screenshots, and text searches (`grep`) for wording and for which settings are read. I did not build or run the web app; the screenshots in `docs/design/build-screens/` and the code were enough to judge every control. No tests, analyze or format runs were needed because no code changed.
- The mockup files (`docs/design/v2/A/*.dc.html`) were not audited line by line; several findings (T1 "good days", PL3 "A treat, Sunday is fine", T6 "8 glasses") come from the mockup's own copy and should be fixed there too.
- Screens that do not exist yet (water detail, dislikes picker, account, more stores) are not audited; the water finding T6 and dislikes finding M3 say what they must respect.
- While this audit ran, another change (local storage and a real current date: `app/lib/data/storage/`, `current_date.dart`, edits to `today_log_state.dart`, `plan_state.dart`, `chat_state.dart`) was in progress in the working tree and is not committed. The audit is against commit `0ef7b9d` as read. Once that change lands, re-check S3 ("kept on this phone"), M8 (export), A2 (times), T6 (water now starts at 0) and X5 (welcome back becomes possible).
- `research/behaviour/gaps.md` is not fact-checked (0012 status); findings that rest only on it (gaps S2, S6, P4) are marked by citation so they can be weighed.

## 6. Open questions

1. **Ring target (0012 open item):** "enough" = 3 of 7 with 5 of 7 as stretch, or 5 of 7? The fix in T1 shows no target until this is settled.
2. **Telling a household adult after an emergency (S2):** is any automatic note acceptable under 0014 decision 3 and 0015 decision 7, or should it always be the person's own message from the share sheet? The audit recommends the share sheet.
3. **Medicine reminders (M7):** are they wanted? If yes, 0012 needs them as a user-scheduled moment inside the budget, with generic lock-screen text.
4. **Activity card under the eating-disorder gate (T7):** hide steps entirely, or show them without any food context? No study found; the audit leans to hiding (gaps P4 item 8; 0003 4.4 compensatory exercise).
5. **Order of work:** the audit's view is X2 (onboarding and gate) + M1 (numbers) + T1 + T4 + S2 first, because they are safety or truthfulness issues for the family using the app daily; X1 and X3 next, because they are the core of "how the app helps people reach goals and recover from lapses".

---

## Resolution

Applied on 16 December 2026, against the working tree that already held persistence, food preferences, onboarding, stores, water, account, reminders and the voice hint. Those newer screens were checked against the same evidence; the findings they already closed are marked *resolved earlier*. The counting rules (counted day, rest days, observations, welcome-back timing, weekly review timing, recall, the avoidance-word check) live in the engine: `packages/engine/lib/src/behaviour.dart`, tested in `packages/engine/test/behaviour_test.dart`. App flows are tested in `app/test/features/today_log/behaviour_flow_test.dart` and the existing flow tests. New screens have goldens at 390 x 844 (`app/test/goldens/habit.png`, `recall.png`).

No 0003 rule was loosened. The emergency hard stop, the 112 screen, the pause and the "I'm safe now" delay are unchanged.

### Must

| Finding | Status | What changed |
|---|---|---|
| T1 ring | Done | `WeekCard` reads "N of 7 days counted" (also the semantics label). The caption "A day counts when 2 meals are logged, any way: a photo, a usual, one tap." is left out under the eating-disorder/under-18 gate. The engine computes marks with `weekMarks` (counted = 2 or more eating occasions, including dinner). The ring shows no target (open question 1). |
| T4 feedback after a log | Done | `logObservation` in the engine; `LogFeedback` adds one line to the toast after every log path (usuals, voice, typing, barcode, photo, chat, Done cooking). It says "Welcome back. One log is all it takes." on the first log after 3 or more quiet days, "Second meal today, so today counts." (not under the gate), or "That makes N days with pulses/fish this week." (from 2 days). When no rule fires, nothing extra is added. Never kcal and never a deficit. |
| T7 / M4 Garmin and Activity | Done | The Activity card is gone from Today. Garmin defaults to off and its dead switch is replaced by a plain row: "Garmin: not connected. Connecting comes later and will ask first. Nothing is read now." |
| T8, M1, M2, R1, X2 numbers and onboarding | Resolved earlier | Onboarding (SCOFF, eating-disorder history, ARFID, numbers question) and `numbersShownProvider` gate every kcal and range. Rechecked: meal cards, the recipe and Learned read it. |
| M3 dislikes | Resolved earlier | The food preferences picker separates dislike from avoid, and `dishAllowedProvider` filters plans and swaps. |
| M5 usual bowl | Done | The photo flow starts from `settings.usualBowl` once the bowl is learned (see P1/P2). |
| S2 "Tell Ana" | Done | "Tell Ana" opens a sheet showing the note in full, with "Open my messages" (an `sms:` link the person sends themselves) or "Copy the note". After that: "Your note to Ana is ready for you to send. Nouri sends nothing itself." Nouri has no channel to anyone. |
| A4, X3 lapse | Done | "More than planned?" on every expanded meal card and as a reply chip in chat opens `LapseSheet`. It says "Thanks for logging it. Slips are part of every change; what matters is the next meal.", offers optional situation chips (not stored) and three next steps: "Log my next meal as usual", "Add this moment to my plan" (opens the plan with the situation as the cue) and "Nothing now". It never shows kcal, red or "make up for it". |
| X1 goal and first step | Done | The goal and "why" come from onboarding and show as a note on the new plan screen (`habits/habit_screen.dart`). "When I…, I will…" has idea chips and checks for "not / no / avoid / nu / fără / evit"; the check is advisory and does not block saving. On Today the habit card offers "Yes · Partly · Not today" with "Habits usually take about two months, sometimes more. Missing a day doesn't reset anything." |
| "Done cooking" copy | Done | The cook screen said dinner goes on the card but did nothing. It now logs dinner at the person's usual bowl, with feedback (R2, partly). |

### Should

| Finding | Status | What changed |
|---|---|---|
| T2 rest day | Done | "Logged as a rest day. No prompts until tomorrow." The day is stored in `notToday` and shown on the ring as a rest day: tinted, with a dot, never grey-as-failure. Undo is kept. |
| T3 day rating | Done | The rest-day notice asks "How did today go? Only if you like. Good · OK · Hard". "Hard" adds "Thanks for telling Nouri. Hard days happen; there is nothing to do today." and optional reason chips. There is no food advice. Ratings are kept for 60 days (`day_notes_state.dart`). |
| T5 empty lunch | Done, in part | "Photo · Add · Skip", with the line "Add it if you like. A photo is enough." Skip clears the card without a word. **Not done: "Same as usual".** There is no per-slot lunch usual to repeat yet (usuals are a flat list in the Add sheet, one tap away under "Add"). It needs a stored usual per slot. |
| T6 water | Resolved earlier | The water screen has an engine-owned range, no cap, and no target where a fluid limit or a heart, kidney or liver condition applies. |
| A1 correct voice/typed result | Done | Each understood item is a chip with × ("Take out …"), with a "Change" link (or "Not this? Type it" for a scan) before "Add to today". |
| A3 yesterday | Done, in part | "Add yesterday, roughly" sits on Today and in the Add sheet. `RecallScreen` asks, for breakfast, lunch and dinner: "The usual · Something else · Skipped it · Don't remember". Remembered meals count for yesterday, stored apart from logs. **Not done: the opt-in morning card.** It needs a reminder moment in 0012's budget, and 0012 has no recall moment yet. |
| P1 four screens per photo | Done | Once the bowl is learned, the second and later photos are one tap: the guess ("Nouri's guess · … (your bowl)") with "That's right" logs at the usual bowl. "A different size this time?" opens the size step. |
| P2 "saved as your usual bowl" | Done | Confirming the first photo really stores the bowl (`learnBowl`): "Saved: your bowl holds about N ml (…). You can change it in Me." A bowl chosen in Me is not overwritten. |
| SH1 check at home | Done | "Check at home (N) · up to +X lei" is folded at the top of Shop. Each line has "Need it / Have it". Confirmed lines move to "Covered at home", which keeps "Ran out". The engine prices the "up to" with `ranOutPriceBani`. |
| C1 chat confirms first | Done | "… a large bowl. Put it on lunch?" with "Yes · It was something else · Not a meal". Only "Yes" logs; bread is asked only after "Yes", or when lunch is already on Today. |
| C2 crisis route | Done | "Demo: send a red-flag message" shows only in debug builds or with `--dart-define=NOURI_DEMO=true` (tests and `tool/web_walk.mjs`). A fixed "Need help now? Call 112" line sits under the chat header and dials 112. |
| S1 emergency text | Done structurally | The emergency screen takes its headline and steps from a `RedFlagStop`. The event stores which rule fired. Only the chest-pain stop exists. **No other rule texts were written:** 0003 part 2.1 needs sourced, reviewed wording for each, so adding them is a safety decision, not a copy edit. |
| S3 kept on this phone | Resolved earlier | Safety events are stored by persistence. |
| M6 reminders | Resolved earlier | The reminders screen has times, quiet hours, pauses and the welcome-back switch. In-app delivery happens through the banner. |
| M7 medicine reminder text | Resolved earlier | No screen promises a medicine reminder any more (checked with grep). Whether to add medicine reminders is still open question 3. |
| M8 export | Done | "Export my data" opens a sheet showing what is kept. "Copy all as text" puts every stored record on the clipboard as JSON. Nothing is sent anywhere; there is still no file export. |
| M9 break | Done | "Take a break" is in Me: "1 week · 1 month · Until I come back". "Tracking isn't good for me right now" also turns win-back off and shows "your GP can help. If you feel unsafe, call 112." No reason is asked. |
| M10 Romanian | **Declined here** | Translating the daily path is a copy job that 0011 says needs a native speaker's review. A machine-made Romanian path would break the premise "Romanian copy reads naturally". The toast is now honest: "Română: the tab bar switches now. The rest of the app is still in English." |
| H1 portions of other adults | Done (copy) | The steppers read "Half a serving more/fewer in the pot (Name)". The caption says "Only the pot changes: what each adult logs stays their own." Ana's confirm card waits for multi-user accounts (0014). |
| X4 weekly review | Done | On Sunday from 17:00 to before 21:30, 6 or more days after setup, a card shows "N of 7 days counted[, R rest days]", "What made [best day] easier?" and "Next week: Lighter · Same · Stretch". Lighter takes one reminder off; Stretch opens the plan. "Not now" closes it for the day. It is quiet during a break or after an emergency. |
| X5 welcome back | Done | After 3 or more quiet days, Today shows "Welcome back." with "Just dinners" (one reminder a day) or "As before". The empty days are never listed. It is quiet during a break. The first log also gets the welcome observation (T4). |
| PL1 plan shape | **Declined here** | The change is dinner only, 3 cooking evenings with leftovers, and a free night. It rewrites the planner, the shopping totals, every plan and shop test and golden, and the web walk, and it needs a design pass for the "What to plan" card. That is a pass of its own, not a fix inside this one. 0013 Q2/Q3 still apply as written. |

### Could

| Finding | Status |
|---|---|
| PL3 papanași reason | Done: "A Sunday favourite". |
| H2 child's card | Done: "Servings to cook", "Usually eats about half an adult serving."; no "less" wording for Mihai. |
| R2 portion check on Done cooking | Partly: dinner is logged at the person's own learned bowl and can be changed on the card. There is no separate check step. |
| C3 chat invites more than food | Partly: a "More than planned?" chip. |
| A2 slot and time | Not done. Usuals and voice still log as extras at the current time. "Earlier: breakfast / lunch / yesterday" needs a slot picker design. Yesterday is covered by A3. |
| PL2 mid-week firm-up | Not done; lighter/same/stretch is in the weekly review (X4). |
| PL4 apply drops swaps | Not done. |
| X6 holiday and fast plans | Not done (no landmark calendar). |
| T7 *could* (Activity under the gate) | Moot: the Activity card is gone for everyone. |

### Open after this pass

1. Ring target (open question 1) is still unset; the ring shows no target.
2. Reminder copy says "It is skipped when you have logged two meals by then." This is factual scheduling text, but under the gate it is a completeness reference. Should it be reworded there?
3. Garmin: when connecting is built, should steps stay off under the eating-disorder gate (open question 4)?
4. S1: who writes and reviews the texts for the other 0003 part 2.1 red-flag rules?

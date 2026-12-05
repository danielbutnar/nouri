# TASK — Nouri (healthy, tasty, on budget)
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

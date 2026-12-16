# 0012. Behaviour change: keeping people engaged and moving towards their goal

- **Status:** Accepted (2026-12-16). Research: research/behaviour/README.md (all files 'sound after fixes').
- **Depends on:** 0003 (eating-disorder protections), research/areas/09, research/behaviour/

## What we are deciding
How Nouri uses behavioural science and behaviour therapy so that it works in real life. Daniel's principle (2026-12-15): eating healthily is hard for most people, and most nutrition apps fail because they don't meet people where they are. **For each problem, use what the research shows is the best solution.**

## The problems to solve (Daniel's words)
1. People stop using the app and go back to old habits.
2. They don't log everything or photograph every meal, so Nouri doesn't know what really happened ("what happened yesterday?").
3. On a bad day they're not in the mood to talk to Nouri or do anything.
4. They start with old habits (sugar, fast food) and need a transition, step by step, to their goal (longevity, sport performance and so on).
5. Slips and relapses.
6. Keeping people using Nouri long enough to reach the goal: Daniel says "almost addicted". To be weighed against the evidence on harm and against the eating-disorder protections in 0003.

## What the research says (research/behaviour/README.md)
1. Dropping out is normal (about 40% leave in app trials, more in real life): design for coming back, not for never leaving.
2. Aim for *enough* use: the best marker so far is days with at least 2 eating occasions logged (one study, grade C as a target).
3. Every log must give something personal back.
4. Lapses are the main event; the reaction to a lapse (shame, quitting) does more damage than the lapse.
5. Change one small thing at a time, written as "If X, then I will Y".
6. Habits take about 2 months, with a huge spread ("21 days" is a myth).
7. Coach in an autonomy-supportive way (Self-Determination Theory).
8. The LLM speaks, the rule engine decides (0005).
9. "Almost addicted" = a habit the person values: no variable rewards, no streak threats, no guilt.
10. Contact gets lighter but never stops; success is needing Nouri less.

## Answered 2026-12-15
| Research §7 question | Answer |
|---|---|
| 1. First goal to tune for | **Everyday health and longevity** (the always-on base layer); sport and body-composition modules on top. All goals stay supported. |
| 6. Engagement defaults | **Research defaults:** at most 1 prompt a day, timed to the person's routine (e.g. dinner), tapering as habits form; a forgiving "5 of 7 days" ring instead of streaks (streaks opt-in, with grace days and backfilling; off when the eating-disorder gate is positive); shame-free welcome-back after gaps (days 3, 7, 14, 30); no leaderboards or random rewards; humour off by default. |
| 7. Age floor | 16+ (0002). |
| 8. Orthodox fasting | Yes, all levels (0002). |
| 9. Self-experiments | **Yes, with consent:** opt-in, transparent micro-randomised variations of harmless things only (timing, wording), never safety rules; results shown to the user. |
| 10. Data sources | Apple Health / Health Connect, Garmin, Strava (0002). Receipt photos: not decided. |
| 13. Social features | **Optional one-to-one buddy or share-with-a-friend, later**, after the core works. No public feeds. |
| 3. Clinical sign-off | AI review now; a human clinician before any publication (0002). |

## Answered 2026-12-16
| Research §7 question | Answer |
|---|---|
| 4. Weight in maintenance | **Behaviour band by default** (logged days, key foods, regular meals); a weight zone (e.g. ±1.5 kg with a gentle reset plan) only if the person opts in and has numbers on. |
| 2. Human tier | **Not now, but designed for it:** Nouri can export a clear summary for a dietitian or doctor visit; room is left for a human tier later. |
| 5. Business model | **Decided later**, before any publication. Principle recorded now: **Nouri never earns money from compulsive use or hard-to-cancel plans.** |
| 11. Romanian conversation test set | **Claude drafts about 200 realistic messages** (slang, diacritics, mixed RO/EN, bad days, red flags) with expected behaviour; **Daniel adds 20–30 real ones over time.** Used in CI (0010). The model choice itself is in 0005. |
| 12. Commitment devices | Not in version 1 (phase 2 at best; legality in Romania unchecked). |
| 10. Receipt photos | Not in version 1. |

## Welcome-back day (2026-12-16)
Daniel asked for the research to decide between day 2 and day 3. No study compares them; both are grade C design choices (decision audit D5). **Choice: day 3.** Reasons: it matches the primary research file (behaviour/01 S5) and the "gap of 3 or more days" trigger in behaviour/02. A single quiet day, such as a weekend, is normal and should not draw a message, and that is less nagging, which matches 0012's own rules. The ladder (3/7/14/30) stays a grade C default, to be tuned on Nouri's own data. Win-back messages get their own one-tap off switch.

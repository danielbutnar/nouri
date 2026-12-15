# 0012. Behaviour change: keeping people engaged and moving towards their goal

- **Status:** In progress. Research done (research/behaviour/README.md, all files 'sound after fixes'). First answers recorded 2026-12-15.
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

## Still open
2. Human tier (a dietitian for at-risk users?) · 4. Weight in maintenance (behaviour band by default, weight band opt-in?) · 5. Business model vs "needing Nouri less" · 11. LLM quality in Romanian and the 200-dialogue safety test set (with 0005) · 12. Commitment devices (phase 2 at best)

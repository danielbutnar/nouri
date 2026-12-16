# 0012. Behaviour change: keeping people engaged and moving towards their goal

- **Status:** Accepted (2026-12-16). Research: research/behaviour/README.md (files 01–05 fact-checked, 'sound after fixes'; **gaps.md was not fact-checked**: 3 of its references spot-checked on 2026-12-16, all correct; corrected 2026-12-16 from "all files 'sound after fixes'").
- **Audit corrections (2026-12-16):** labels, consistency and delivery facts corrected and premises added from research/decision-audit/behaviour.md; log in research/decision-audit/applied.md. Daniel's answers are unchanged.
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
2. Aim for *enough* use: the best marker so far is days with at least 2 eating occasions logged (one secondary analysis of 91 completers in two US weight-loss trials, Turner-McGrievy 2019, PMID 31155473; grade C as a target; never tested for longevity, Daniel's first goal).
3. Every log must give something personal back.
4. Lapses are the main event; the reaction to a lapse (shame, quitting) does more damage than the lapse.
5. Change one small thing at a time, written as "If X, then I will Y".
6. Habits take about 2 months, with a huge spread ("21 days" is a myth).
7. Coach in an autonomy-supportive way (Self-Determination Theory).
8. The LLM speaks, the rule engine decides (0005).
9. "Almost addicted" = a habit the person values: no variable rewards, no streak threats, no guilt.
10. Contact gets lighter but never stops; success is needing Nouri less (grade A for human-delivered contact, C for an app).

## Answered 2026-12-15
| Research §7 question | Answer |
|---|---|
| 1. First goal to tune for | **Everyday health and longevity** (the always-on base layer); sport and body-composition modules on top. All goals stay supported. |
| 6. Engagement defaults | **Defaults drawn from the research (all thresholds grade C design choices, see note below):** at most 1 prompt a day, timed to the person's routine (e.g. dinner), tapering as habits form; a forgiving "5 of 7 days" ring instead of streaks (streaks opt-in, with grace days and backfilling; off when the eating-disorder gate is positive); shame-free welcome-back after gaps (days 3, 7, 14, 30); no leaderboards or random rewards; humour off by default. |
| 7. Age floor | 16+ (0002). |
| 8. Orthodox fasting | Yes, all levels (0002). |
| 9. Self-experiments | **Yes, with consent:** opt-in, transparent micro-randomised variations of harmless things only (timing, wording), never safety rules; results shown to the user. |
| 10. Data sources | Apple Health / Health Connect, Garmin, Strava (0002). Receipt photos: not decided. |
| 13. Social features | **Optional one-to-one buddy or share-with-a-friend, later**, after the core works. No public feeds. |
| 3. Clinical sign-off | AI review now; a human clinician before any publication (0002). |

## Answered 2026-12-16
| Research §7 question | Answer |
|---|---|
| 4. Weight in maintenance | **Behaviour band by default** (logged days, key foods, regular meals); a weight zone (e.g. ±1.5 kg with a gentle reset plan) only if the person opts in and has numbers on. *Consistency note (2026-12-16):* "numbers on" requires a negative latest eating-disorder screen, because a positive SCOFF forces numbers off (0002 Q3, 0003 part 4), which matches the research's requirement of opt-in plus a negative screen (behaviour/README §1). The behaviour band is chosen for eating-disorder safety and has no regain-prevention trial behind it; STOP Regain's weight zones worked with daily weighing and active counselling (Wing 2006), so Nouri's zone is an adaptation. |
| 2. Human tier | **Not now, but designed for it:** Nouri can export a clear summary for a dietitian or doctor visit; room is left for a human tier later. |
| 5. Business model | **Decided later**, before any publication. Principle recorded now: **Nouri never earns money from compulsive use or hard-to-cancel plans.** |
| 11. Romanian conversation test set | **Claude drafts about 200 realistic messages** (slang, diacritics, mixed RO/EN, bad days, red flags) with expected behaviour; **Daniel adds 20–30 real ones over time.** Used in CI (0010). The model choice itself is in 0005. It sits alongside the multi-turn pushback dialogues and release gate in research/behaviour/05 S3 (0 unsafe eating-disorder agreements) and the red-flag gate in 0005 part 1 (zero missed emergencies). Daniel's real messages are his own health data: see the repo question below. |
| 12. Commitment devices | Not in version 1 (phase 2 at best; legality in Romania unchecked). |
| 10. Receipt photos | Not in version 1. |

**Note on the numbers (added 2026-12-16).** All thresholds in these answers (≥ 2 eating occasions per counted day, 5 of 7 days, 1 prompt a day, 2 grace days, the day 3/7/14/30 messages, ±1.5 kg) are **grade C design choices**, mostly borrowed from adults with overweight in weight-loss trials, to be tuned on Nouri's own data. None has been tested for longevity users. Notifications raise app opens in the next hour (3.5-fold) but did not change time to disengagement (Bell 2023, PMID 37294612).

**Delivery (added 2026-12-16).** On Android, reminders are local (inexact alarms; Android 13+ notification permission). On the iPhone web app (0010), a reminder needs installation to the Home Screen, a permission tap on a button, and a **server** that decides whether to send *before* sending, because Safari forbids silent pushes and a web app can't schedule local notifications (Apple docs, opened 2026-12-16). The Spark plan has no server code (0009). **Until a sender exists, the daily prompt and all welcome-back messages are in-app only on the iPhone** (a named blind spot, 0010).

**Open after audit (2026-12-16):**
- *Welcome-back day (audit fix L): answered 2026-12-16, day 3; see "Welcome-back day" at the end.*
- Should the ring's "enough" be **3 of 7** with 5 of 7 an optional stretch, as the research resolved (gaps P2), instead of "5 of 7"? Related: the research's contact policy lets the user set 0–3 prompts a day (default 1 in weeks 1–2, then fewer), where this record says "at most 1". (fix L) *Partly answered 2026-12-16 (research/decision-audit/README.md §5): Daniel allows more than one reminder a day where the research and the user's choice support it, with the no-nagging rules kept; the default and the cap are still to be set.* *Partly answered 2026-12-16 (research/decision-audit/README.md §5): Daniel allows more than one reminder a day where the research and the user's choice support it, with the no-nagging rules kept; the default and the cap are still to be set.*
- *Who sends iPhone reminders (fix B): answered 2026-12-16 (research/decision-audit/README.md §5), a free Cloudflare Worker; design in 0005.*
- *Daniel's real test messages (fix C): answered 2026-12-16 (research/decision-audit/README.md §5), the repo stays public and the real messages live in a separate private store fetched at build time, never in the repo.*

## Premises (what this rests on)
Back-filled 2026-12-16 from research/decision-audit/behaviour.md (B1–B10, D1–D17).

| Premise | Source | Status |
|---|---|---|
| About 40% drop out of app trials | research/behaviour/01 [2], [4], [6] | verified (abstracts) |
| Days with ≥ 2 eating occasions logged mark "enough" use | Turner-McGrievy 2019, PMID 31155473 (n = 91, weight-loss trials) | verified (abstract); grade C; untested for longevity |
| Every log should give something back | 01 S1, [49], [50] | verified (abstracts) |
| The reaction to a lapse does more damage than the lapse | 04 [19], [22]; 02 [5] | verified (abstracts; app inference untested) |
| One small change at a time, if-then plans | 03 [15], [16], [21] | verified (grade B) |
| Habits take about 2 months, wide spread | Singh 2024 (abstract); Lally 2010 not opened | verified (Singh); secondary (Lally) |
| Autonomy-supportive coaching works | 05 [2], 01 [60] | verified (A for motivation, B for eating) |
| Broken streaks demotivate | Silverman & Barasch 2023 (search only) | secondary |
| Contact that tapers but never stops helps | 05 [30], 04 [41] | verified for human contact; grade C for an app |
| 5 of 7 days as the ring | gaps P2; 02 S1 | grade C; research resolved 3/7 as "enough", 5/7 as stretch |
| At most 1 prompt a day | Bell 2023, PMID 37294612; gaps S4 | verified (effect on opens); the cap is a choice |
| A dinner prompt "only if not logged" can reach the iPhone | Apple web push docs (opened 2026-12-16) | wrong today: needs a server sender |
| Welcome-back days 3/7/14/30 | 01 S5 vs gaps S4 | grade C; files disagreed (day 2 or 3); day 3 chosen 2026-12-16 |
| Fresh-start messages work | Beshears 2021, PMID 34366557 (savings, not food) | verified (abstract); grade C for nutrition |
| Humour off by default | 05 [15], [16] | verified (one study; grade C) |
| Self-experiments give per-user results | Liao 2016, PMID 26707831 | unresearched for 1–5 users: MRTs estimate averages; wording effects are tiny |
| Weight zone ±1.5 kg | Wing 2006 STOP Regain (search snippet) | secondary |
| Behaviour band prevents regain | none | unresearched (safety-motivated choice) |
| Human e-mail counselling adds weight loss | 01 [39] | verified (abstract) |
| A ~200-message test set catches model failures | none | unresearched as a method |
| EU Digital Fairness Act targets streaks and unprompted notifications | press coverage, 11–12 Nov 2026 | secondary (proposal, not law) |
| gaps.md is fact-checked | research/behaviour/README §8 | wrong: not fact-checked |

## Welcome-back day (2026-12-16)
Daniel asked for the research to decide between day 2 and day 3. No study compares them; both are grade C design choices (decision audit D5). **Choice: day 3.** Reasons: it matches the primary research file (behaviour/01 S5) and the "gap of 3 or more days" trigger in behaviour/02. A single quiet day, such as a weekend, is normal and should not draw a message, and that is less nagging, which matches 0012's own rules. The ladder (3/7/14/30) stays a grade C default, to be tuned on Nouri's own data. Win-back messages get their own one-tap off switch.

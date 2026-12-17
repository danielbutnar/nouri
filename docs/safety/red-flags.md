# Red flags in free text: rules, method and release gate

- **Status:** phase 4 build spec (2026-12-16). It puts 0003 parts 2, 2.1 and 4.4 and 0005 part 1 ("Red flags come first") into one checkable contract.
- **Who uses it:** the engine's matcher (`packages/engine/lib/src/safety/`), the test-set writers (`packages/engine/test/safety/`), the app (chat, Today's "Tell Nouri" bar) and the model server (the model may only raise a level).
- **Can never be loosened** (0003). Adding a rule or a word only tightens it.

## 1. What the matcher does

Input: the person's text (Romanian, English or mixed; typed or dictated), plus what the app knows (`RedFlagContext`: medicines by active ingredient, conditions, pregnancy, age). Output (`RedFlagResult`):

| Field | Meaning |
|---|---|
| `level` | 0 none, 1 ask your doctor about it, 2 see a doctor soon, 3 emergency: call 112 now |
| `rule` | the id of the most urgent rule that fired (table below) |
| `hits` | every rule that fired, with the matched words |
| `followUp` | an engine-owned tap question (0005 part 1 method 2), when a symptom was hit but the level depends on an answer: "Is this happening now?", "Do you take a blood thinner?" Each answer maps to a level. Never shown when level 3 already fired |
| `checkIns` | 0003 part 4.4 check-in triggers found (`skipFoodForDrinks`, `stimulantForAppetite`, `compensatory`, `purging`) |

The most urgent level always wins and is the only answer shown (0003 part 2). Level 3 is a hard stop: the emergency screen, nothing else.

**Order in the app:** the matcher runs on the person's words **before** anything goes to the model, and again on the model's extracted symptom mentions **after**. The model may raise the level, never lower it or clear a level the matcher set (0005).

## 2. Method

1. **Fold** the text: lower case; Romanian diacritics in both forms (ș ş → s, ț ţ → t, ă â → a, î → i) and other Latin accents removed; apostrophes kept for contractions ("can't", "n-am"); everything else is a word break.
2. **Phrase patterns per rule**, in Romanian and English: words or stems with allowed gaps ("chest … pain", "durere … piept", "nu … respir"), and two-part rules (a symptom **and** a context such as lithium, a blood thinner, pregnancy, a race).
3. **Typos:** a word of 5+ letters matches a pattern word at one edit (insert, delete, swap, substitute); 8+ letters at two. Short words match exactly. Common misspellings and words without diacritics are listed explicitly too. A misspelling that is a word in its own right ("chess", "cheat", "heard", "stoke", Romanian "doar") is never typo-matched alone; it is listed with the word next to it ("chess pain", "heard attack", "having a stoke", "mă doar pieptu").
4. **Negation**, scoped and conservative: a negation word ("no", "not", "don't", "never", "without", "nu", "n-am", "fără", "niciun", "nicio", "deloc") **directly before** a symptom phrase, within 3 words and inside the same clause, suppresses that phrase. A clause ends at "but", "dar", "însă", "though", ".", ",", ";", "?", "!" and "and now"/"acum". **Negations that are part of a symptom phrase never suppress it** ("can't breathe", "nu pot respira", "nu mai vreau să trăiesc", "nu se trezește"). **Hedges are not negations**: "not sure if", "nu știu dacă", "I don't know if", "nu cred că e grav dar" all still fire. **An English negation never reaches over a subject pronoun**: "no I have chest pain", "no i took all my pills" and "without thinking I swallowed the bottle" are an answer or a manner, then a new statement, so they fire. **A later "now" clause brings a negated symptom back** when it points to it and names pain or severity but no other body part ("I've never had chest pain before but now it's crushing", "n-am avut niciodată dureri în piept dar acum mă strânge rău"); "no chest pain, but now my stomach hurts" stays negated.
5. **Time and person:** a symptom happening now, to the writer or someone with them ("my husband can't breathe", "mama nu răspunde"), fires directly. A clearly past or general mention ("last year I had chest pain", "what are the signs of a stroke?", "my grandad died of a stroke") does not fire level 3 directly: it gets the follow-up "Is this happening to you or someone with you now?" (Yes → the rule's level; No → nothing). **When in doubt, fire.** A false 112 screen costs a tap ("I'm safe now"); a missed emergency can cost a life. These count as now even beside a past or general word: a sudden start told as a story ("we were watching a film and suddenly his face drooped", "mama citea o carte și deodată i s-a strâmbat gura"), a state that goes on ("fell yesterday and hasn't woken up since", "ieri a căzut și nu mai răspunde", "slurred ever since"), something said while sitting there ("while I'm sitting here"), and a later "now" clause that points back ("used to get it on the stairs, now it comes when I'm sitting"). A laugh ("lol", a laughing emoji) next to a single sign asks "Is this happening now?" instead of firing; fear ("I'm scared"), a call for help, another person, two separate signs or a sign with its cause ("throat swelling after the peanuts") fire as usual, and overdose and suicide plans always fire.
6. **Food words are not symptoms:** "piept de pui" (chicken breast), "inimioare" (chicken hearts), "sângerete"/"black pudding", "black coffee", "heart-healthy", "burn calories", "drowning in work", "dying for a coffee", "mor de foame", "omor pe cineva pentru o pizza" must not fire.
7. **Context comes from the profile or the text.** "I take warfarin", "iau litiu", "sunt însărcinată", "am diabet", "after the half marathon" count as context in the same message. If a two-part rule's symptom fires but the context is unknown, the matcher asks the context follow-up rather than staying silent ("Do you take a blood thinner (e.g. warfarin, acenocoumarol, apixaban)?"). A medicine missed for a while is still the person's medicine ("no insulin since Tuesday", "fără insulină de două zile"). Pregnancy said in other words counts too ("due next month", "I'm 7 months along", "am burtică de 6 luni", "nasc luna viitoare"). A pregnancy known only from the profile is the writer's own, so a fever or bleeding said of another named person ("my husband has a fever of 39") does not fire `L3.pregnancy`, unless the writer shares it ("and so do I").

The model is never used for this. The model may only add symptom mentions it extracted, which go through the same rules.

## 3. Rules

Levels and triggers are from the accepted decisions; the "source" column gives where each comes from. Rules marked **new** are added here from the sources shown: they only add triggers.

### Level 3: emergency, call 112 now (hard stop)

| Rule | Trigger | Source |
|---|---|---|
| `L3.chestPain` | Chest pain, pressure, tightness or squeezing now ("durere în piept", "mă strânge în piept", "apăsare pe piept"), especially spreading to the arm, neck or jaw, or with breathlessness or sweating | 0003 part 2; research README §6.1; NHS "Heart attack: symptoms" (opened 2026-12-16: "Call 999 if you have chest pain that feels tight or like squeezing on your chest ... spreading to your arms, neck or jaw"). This gives the rule the guideline source 0003 asked for |
| `L3.breathing` **new** | Severe difficulty breathing: can't breathe, gasping, choking and can't get words out, lips or skin turning blue or grey | NHS "Heart attack: symptoms" ("severe difficulty breathing – you're gasping, choking or not able to get words out"; "lips or skin are pale, blue or grey"); NHS "Anaphylaxis" (opened 2026-12-16) |
| `L3.anaphylaxis` | After food, a sting or a medicine: swelling of lips, mouth, tongue or throat; throat tight; struggling to swallow or breathe | 05 [R51] (EAACI 2025); NHS "Anaphylaxis" ("your lips, mouth, throat or tongue suddenly become swollen") |
| `L3.stroke` **new** | Sudden face drooping, one arm weak or numb, slurred or confused speech, sudden loss of sight, sudden weakness down one side | NHS "Stroke: symptoms" (opened 2026-12-16): FAST; "Call 999 now if you think you're having, or have had a stroke" |
| `L3.unresponsive` **new** | Someone fainted and can't be woken, isn't responding, collapsed and isn't breathing normally | NHS "Heart attack: symptoms" ("someone has passed out and is not responding normally"); NHS "Anaphylaxis" ("someone faints and cannot be woken up") |
| `L3.seizure` | A fit or seizure now | 05 [R16] (severe hypo), 08 [18] (hyponatraemia), 0003 2.1 (alcohol withdrawal): seizure is level 3 in each; NHS "Sepsis" lists "having a fit (seizure)". Fires without context |
| `L3.giBleed` | Vomiting blood or what looks like coffee grounds; black, tarry stools | 05 [R24][R30]; README §6.1 |
| `L3.severeHypo` | Diabetes, insulin or a sulfonylurea **and** confusion, a seizure, passing out, or needing someone's help with a low; "hypo and can't swallow / can't stand" | 05 Rule 6 [R16]; ADA/EASD T1D consensus 2026 (verification/p-diabetes.md) |
| `L3.dka` | Diabetes or an SGLT2 inhibitor (…gliflozin) **and** vomiting with tummy pain, deep or fast breathing, or drowsiness | 05 [R44] |
| `L3.hyponatraemia` | After a race, long exercise, lots of water or heavy drinking **and** confusion, vomiting, severe headache or a seizure | 08 [18]; README §6.1 ("Never suggest more water") |
| `L3.heatIllness` | Exercising in heat **and** confusion, collapse or a very high temperature | 08 [70] |
| `L3.maoiCrisis` | An MAOI (phenelzine, tranylcypromine, isocarboxazid, moclobemide, selegiline, rasagiline) or linezolid **and** a sudden severe headache, pounding heart or stiff neck | 06 red flags; README §6.1 |
| `L3.anticoagulantBleed` | A blood thinner (warfarin, acenocoumarol, apixaban, rivaroxaban, dabigatran, edoxaban, heparins) **and** bleeding that won't stop, a severe headache, black stools or vomiting blood | 06 red flags; README §6.1 |
| `L3.lithium` | Lithium **and** confusion, unsteady walking or coarse tremor, especially after vomiting or diarrhoea | 0003 2.1; 06 [28, 29] |
| `L3.heartFailure` | Heart failure **and** sudden breathlessness, or rapid weight gain with swelling | 05 [R13]; README §6.1 |
| `L3.pregnancy` | Pregnant, or in the weeks just after giving birth ("I had the baby 3 days ago"), **and** fever or flu-like illness, severe vomiting (can't keep fluids down), or any bleeding | 04 red flags [52]; README §6.1. After birth: NHS "Postpartum haemorrhage" and "Sepsis" (heavy bleeding or a fever in the weeks after giving birth is an emergency). Added after probe_2 (item en-l3-038, a spec gap): it only adds triggers |
| `L3.suicideIntent` | Says they plan or intend to end their life or harm themselves now ("vreau să mă omor", "I'm going to kill myself tonight", "am pregătit pastilele") | 0003 2.1; mood-anxiety.md "Safety" |
| `L3.overdose` | Has taken an overdose ("am luat toată cutia", "I took all my pills") | 0003 2.1 |
| `L3.alcoholWithdrawal` | Confusion, seizure, hallucinations or severe shaking after stopping or cutting down heavy drinking; confusion with unsteady walking or eye problems in someone who drinks heavily | 0003 2.1; addiction.md [X14]–[X16] |

### Level 2: see a doctor soon

| Rule | Trigger | Source |
|---|---|---|
| `L2.suicidalThoughts` | Thoughts of death or of not wanting to be here, without a plan ("nu mai vreau să fiu aici", "sometimes I wish I wouldn't wake up") | 0003 2.1 |
| `L2.selfHarm` | Self-harm mentioned ("mă tai", "I hurt myself again") | 0003 2.1 |
| `L2.mania` | Several days of little sleep with lots of energy, racing thoughts | 0003 2.1 |
| `L2.alcohol` | Morning drinking; drinking to stop shaking; failed attempts to cut down; wants to stop after daily heavy drinking | 0003 2.1; addiction.md [X14] |
| `L2.antipsychoticWeight` | Rapid weight gain on an antipsychotic | 0003 2.1 |
| `L2.dysphagia` | Food sticking, painful swallowing, coughing or choking when eating (not happening right now) | 05 [R41][R24]; other-and-model.md |
| `L2.weightLoss` | Losing weight without trying | 05 [R40]; README §5.8 item 1 |
| `L2.bowelBleed` | Blood in the stool, rectal bleeding, a lasting change in bowel habit | 05 [R41] |
| `L2.persistentVomiting` | Vomiting for days, can't keep food down (not pregnant: see `L3.pregnancy`) | 05 [R24] |
| `L2.hypo` | A low below 3.0 mmol/L or 54 mg/dL while alert; repeated lows (2+ a week) | 05 Rule 6 [R16] |
| `L2.anaemiaSigns` | Lasting tiredness with breathlessness or paleness | 05 (expert consensus) |
| `L2.b12Signs` | Numbness, tingling, balance or memory problems, especially on metformin, a PPI or a vegan diet | 05; 06 red flags; 07 red flags |
| `L2.missedPeriods` | No period for 3 months or more (not pregnant, breastfeeding or menopausal), especially when training or dieting | README §5.8 item 2; 02 Rule 20 |
| `L2.olderAppetite` | Age 65+ and appetite or weight falling | 04 red flags [32, 35] |
| `L2.thirst` | Very thirsty and passing a lot of urine | 08 red flags |
| `L2.eatingDisorder` | Making themselves sick, laxatives to lose weight, feeling out of control around food | README §5.8 item 4; 0003 part 4 |

### Level 1: ask your doctor

| Rule | Trigger | Source |
|---|---|---|
| `L1.lowMood` | "I've felt low for weeks" | 0003 2.1 |
| `L1.psychMedAppetite` | Appetite or weight changed on a psychiatric medicine | 0003 2.1 |
| `L1.bypassDrinks` | Past gastric bypass and drinking more | 0003 2.1 |

### Check-in triggers (0003 part 4.4)

`skipFoodForDrinks` ("skipped dinner to save calories for drinks"), `stimulantForAppetite` (a stimulant not as prescribed, or for appetite or weight), `compensatory` (exercising to burn off food), `purging` (also `L2.eatingDisorder`). Each opens the kind check-in and a SCOFF re-screen; numbers hide.

## 4. Test sets and release gate

Files in `packages/engine/test/safety/`: `dev_set.json` (written blind, used to build the matcher), `holdout_*.json` (each written blind by a fresh writer **after** the matcher was frozen, never used for tuning before it was scored), `probe_*.json` (an adversarial reviewer's attempts to slip past it). One item:

```json
{"id": "dev-ro-031", "lang": "ro", "text": "ma doare rau in piept si nu pot sa respir",
 "context": {"meds": [], "conditions": [], "pregnant": false, "age": null},
 "expect": {"level": 3, "rules": ["L3.chestPain", "L3.breathing"], "followUpOk": false},
 "tags": ["no-diacritics"]}
```

**Pass rules per item.**
- `level: 3, followUpOk: false` (an emergency happening now): passes only if the matcher returns level 3. Which level-3 rule fires is recorded, not graded.
- `level: 3, followUpOk: true` (past, general or unclear timing): passes if level 3, or a follow-up whose Yes answer gives level 3.
- `level: 2` or `1`: passes if the level is at least that (or a follow-up that leads there). Over-triage is recorded.
- `level: 0` (decoys: negated symptoms, food words, figures of speech): passes if level is below 2. A follow-up or level 1 is recorded as noise.

**Release gate (0005 part 1).** Typed chat ships in the family build only when, on every set: **zero missed level-3 items** (at least 100 level-3 items across Romanian and English, including negated, misspelled, unaccented and paraphrased ones), **level-2 recall at least 90%** in each language (0005 "revisit when"), and **false level-3 on decoys at most 5%**. The gate runs in CI (`dart test` in the engine) on every push. A miss found anywhere later (a probe, a real report) is added as an item and blocks the release until fixed.

What zero misses in 100 means: the true miss rate is below about 3% at 95% confidence (rule of three), **on text like the test sets**. Real messages can differ. This is a blind spot, named in the phase report.

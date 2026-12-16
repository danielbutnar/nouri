# Decision audit: 0004 (Knowledge format) and 0005 part 1 (Hybrid engine)

Audit date: 2026-12-16. Auditor: Claude (adversarial pass). Scope: every premise in `docs/decisions/0004-knowledge-format.md` and in Part 1 of `docs/decisions/0005-engine.md`, checked against `research/` and, where research was missing, against sources opened today.

Status key: **VERIFIED** (primary source opened, today or in research marked [V]/[OPENED]); **SECONDARY** (search snippet, third-party summary, or a research file that is itself secondary); **UNRESEARCHED** (asserted in the decision and never investigated in `research/`); **CONTRADICTED** (a source says otherwise).

**Headline finding.** Neither decision has a research file behind its *architecture*. `grep -ri "yaml|json schema|rule engine|CQL|FHIR|CDS Hooks|openEHR|JSON Logic|CEL|Rego"` over `research/` finds:
- the per-rule metadata list in `research/README.md` §5.1;
- the "rule engine decides what, LLM decides how" design in `research/behaviour/05-motivation-coaching-ethics.md` S3 (lines 151-180) and `research/behaviour/README.md` (lines 22, 192-206);
- FHIR only as the format of EMA's PMS API (`research/verification/v4-smpc-b-atc.md` lines 240-245).

Nothing compares knowledge formats or rule languages. Nothing looks at clinical decision-support standards, conflict-resolution semantics, or whether a Dart engine behaves the same on the web build. Nothing checks whether rule-based red-flag detection works on free Romanian and English text. These are the same kind of gap as 0008: the choices are plausible, but nobody checked them. The *hybrid* idea itself is the best-supported part. Today's search found direct evidence for it (Investigations 0005-1 and 0005-2).

Hosts blocked in this session, so those claims stay SECONDARY: dart.dev, cql.hl7.org, cds-hooks.hl7.org, specifications.openehr.org, genai.owasp.org, yaml.org, cel.dev, www.omg.org, jsonlogic.com. pub.dev (API), raw.githubusercontent.com, docs.flutter.dev, firebase.google.com and PubMed worked.

---

## 0004. Knowledge format: sourced YAML in the repo, CI-checked, compiled per build

### Premises

| # | Premise (as written or implied in 0004) | Source in repo | Status after this audit |
|---|---|---|---|
| K1 | Advice must be traceable to source and evidence grade; each rule carries id, sources, grade, population, last_reviewed | `research/README.md` §5.1 ("Each rule is a record with (05 'Safety design')") | **SECONDARY, sound.** Consistent with research. The grade scale A/B/C is Nouri's own; it isn't GRADE. Fine for private use, but it should be recorded. |
| K2 | Files in Git, compiled at build time, beat a database (B) and live Firebase delivery (C) for one developer with rare updates | Daniel's statement, 2026-12-15 | **UNRESEARCHED but sound by reasoning.** No better option found (see Missed options). On the web build (0010) a "new build" is just a redeploy, so a rule fix reaches the iPhone in minutes. That makes option C even less needed. |
| K3 | YAML is the right authoring format | none | **UNRESEARCHED.** No comparison with JSON, TOML, CUE/Pkl, or a rule DSL (JSON Logic, CEL, Rego, CQL, DMN) exists. Investigated below (0004-2, 0004-3). Result: YAML is acceptable **only if** the condition language inside `applies_to` is closed and typed and the YAML gotchas are fenced off. |
| K4 | "Conflict order" (priority classes) settles which rule wins | 0003 part 7 | **UNRESEARCHED as semantics.** The order is a policy choice and is fine. But "the higher class wins" is the wrong operator for numeric targets that *combine* (floors and caps). See 0004-4. |
| K5 | 0004's conflict order equals 0003 part 7 | 0003 part 7 | **CONTRADICTED (wording).** 0004 says "safety and red flags > clinician-set targets > ...". 0003 level 1 is "safety and red flags, **eating-disorder protection, vulnerable-group hard rules**". As written, 0004 would rank an ED calorie floor or a pregnancy food-safety rule *below* a clinician target and a medicine rule. |
| K6 | CI can prove "no unresolved conflicts ... for the same person" | none | **UNRESEARCHED; not achievable as specified** unless `applies_to` is restricted to a decidable vocabulary (enumerations, numeric intervals, booleans). With free-form expressions, "can these two rules apply to the same person?" means checking whether a logic formula can be true (satisfiability), and a build script can't answer that in general. Personas (0010) only sample the space. See 0004-4. |
| K7 | "The engine never contains medical numbers in code" | 0004 Consequences | **CONTRADICTED by the content.** Energy equations (e.g. Mifflin-St Jeor coefficients), unit conversions, the EFSA energy add-ons by trimester (0003 part 5) and the weight-trend thresholds (0003 part 4) are formulas, not single values. The record doesn't say where the coefficients live. Either they go into YAML as named formula parameters, or the rule is false. |
| K8 | Units can be written as free strings and checked ("every unit exists") | none | **UNRESEARCHED; a reusable standard exists.** UCUM (Unified Code for Units of Measure) has a Dart port: `ucum` 0.9.1 (pub.dev, published 2026-10-05, MIT, publisher fhirfli.dev, tagged `platform:web`): "unit validation, conversion, and quantity arithmetic for healthcare. Port of the reference Java library." |
| K9 | Conditions are referenced by some identifier ("every referenced condition ... exists") | none | **UNRESEARCHED.** No coding system is named (ICD-10, ICD-11, SNOMED CT, or internal ids). Medicines use INN/ATC (0007), and that is sound. Conditions and nutrients have no external code, so later EU reuse or clinician review has no anchor. |
| K10 | The compiled asset is "a JSON or SQLite file, decided in 0005" | 0004 | Still open (0005 "Still open" 4). For the web build, JSON is the low-risk choice: SQLite on Flutter web needs a Wasm build of sqlite and its own storage. Not decisive. |
| K11 | User-facing text is "worded within EU health-claims rules" | none in this record | Out of this group's scope (see 0002/0003 audits). Under the private-first principle (0002) it applies on publication only. Record it as a "before publishing" item. |
| K12 | Claude drafts, Daniel approves, each rule links to research | 0002 #13 (independent AI reviewer now; human clinician before publication) | Consistent with 0002. Not re-examined. |

### Investigations

**0004-1. Is YAML safe to use as the source of truth?** (K3)
- The Dart `yaml` package is the de facto parser: v3.1.4, published 2026-08-28, publisher tools.dart.dev, tagged `platform:web`, about 21 million downloads in 30 days (pub.dev API, fetched 2026-12-16). Its loader follows the YAML 1.2 core schema for booleans. `pkgs/yaml/lib/src/loader.dart` (dart-lang/tools, main) maps only `'true' || 'True' || 'TRUE'` and `'false' || 'False' || 'FALSE'` to booleans, so `no`/`NO` stays a string in Dart. **VERIFIED (source code opened).**
- Known YAML traps remain if any other tool (for example a Python/PyYAML script, which follows YAML 1.1) ever reads the files:
  - `NO` (Norway) and `off` become false;
  - `1.10` becomes the float 1.1, which matters for `version` fields;
  - `010` can be read as octal;
  - `1:30` can be read as sexagesimal (90).

  Even in Dart, unquoted `1.10` is a number. These are general YAML facts; yaml.org was blocked, so the spec wasn't re-opened (**SECONDARY**).
- **Conclusion:** YAML is fine for hand-written, commented, diff-friendly rules if (a) the only parser in CI and the build is the Dart `yaml` package, (b) a JSON Schema validates every file after parsing (Dart `json_schema` 5.2.2 exists, published 2025-10-08), (c) ids, versions and codes must be quoted strings (enforced by the schema: `type: string` rejects a parsed float), and (d) anchors, aliases and merge keys are banned by a lint.

**0004-2. Should conditions be YAML data, or an expression language (JSON Logic, CEL, Rego, CQL)?** (K3, K6)

The real design risk is not YAML. It is what goes *inside* `applies_to` and `effect`. Without a decision, rule files tend to grow an ad-hoc expression language in strings (`"age >= 65 and not ckd"`), which nothing type-checks.

| Option | Dart / Flutter-web runtime today (pub.dev, 2026-12-16) | Fit |
|---|---|---|
| **Closed, typed condition schema in YAML** (`all`/`any`/`not` + comparisons on an enumerated list of profile fields) | Plain Dart, no dependency | **Best fit.** CI can type-check it fully and test for overlaps (0004-4). Claude and Daniel can read it. |
| **JSON Logic** | `jsonlogic` 2.0.2, **last published 2022-02-16**, no verified publisher, about 15.5k downloads/30 days | Unmaintained Dart port; untyped. Reject. |
| **CEL** (Google Common Expression Language) | `cel` 0.6.2 (publisher wafrat.com, 2026-12-09, `platform:web`, wasm-ready). Its README: "cel-go supports checking types at compilation time, whereas we throw runtime errors at evaluation time." The CEL spec README (github google/cel-spec) says: "CEL evaluates in linear time, is mutation free, and not Turing-complete." | Good language, but the Dart port has **no compile-time type checking**, so a typo in a rule fails only when a user hits it. Type-checking would need cel-go in CI and cel-dart at runtime: two implementations that can disagree. Only worth it if the closed schema becomes too limiting. |
| **OPA / Rego** | No Dart runtime. OPA compiles policies to Wasm, so the web build would need a separate Wasm host. | Heavy, built for authorisation policy. Reject. |
| **HL7 CQL** | `cql` 0.8.0 (publisher fhirfli.dev, 2026-10-08, `platform:web`, wasm-ready, **0 likes, about 1,000 downloads/30 days, pre-1.0**), plus `fhir_r4_cql` 0.16.0 (2026-12-15) | A Dart CQL engine exists (a surprise). But CQL is designed to query FHIR clinical records, and Nouri's profile is not FHIR. Adopting it means modelling the profile as FHIR resources and depending on a single small publisher's pre-1.0 engine. Not for the private build. Revisit if Nouri ever has to exchange data with clinical systems. |

**0004-3. Prior art in clinical decision support (CDS) that Nouri should reuse instead of inventing** (task question)
- **CDS Hooks 2.0.x (HL7, STU2).** Search summaries (SECONDARY; cds-hooks.hl7.org blocked) say v2.0.1 STU2 is the current release. It is a protocol in which an EHR calls a *remote* CDS service at "hooks" and gets back "cards". Nouri has no EHR, and its engine runs offline on the device. **Nothing to adopt now.** Borrowing the *card* shape (summary, indicator `info`/`warning`/`critical`, source label and URL, suggestions) for the engine's output objects costs nothing and maps one-to-one onto 0003's urgency levels and 0004's `sources`.
- **CQL.** CQL 1.5.3 is the ANSI-normative version; 2.0 is trial-use (search summaries citing cql.hl7.org changelog pages; SECONDARY, host blocked). See 0004-2.
- **openEHR GDL2.** The openEHR specifications index lists GDL2 as STABLE in CDS Release 2.0.1, dated 31 July 2024, and the original GDL as RETIRED. The editorial committee plans convergence with the Expression Language and Task Planning, with a "future GDL3" under consideration (search summary of specifications.openehr.org and discourse.openehr.org; SECONDARY, host blocked). GDL2 is tied to openEHR archetypes and has no Dart runtime. **Don't adopt.** Its rule metadata (authors, references, a "rules + preconditions + priority" layout) is close to what 0004 already specifies, which is mild support for 0004's design.
- **OMG DMN (Decision Model and Notation) decision tables.** Not mentioned anywhere in `research/`. DMN tables use declared *hit policies*: Unique (rules must not overlap), Priority (the highest output priority wins), First, Collect with min/max/sum. That is exactly the "conflict order" and "the build fails on ambiguity" idea, already standardised, and with a literature on detecting overlapping rules in decision tables. No Dart DMN engine exists (pub.dev search "dmn": no results). **Borrow the hit-policy vocabulary, not a runtime.** omg.org was blocked; DMN facts are SECONDARY (general knowledge, not re-opened today).
- **Units:** UCUM via the `ucum` Dart package (K8). **Reuse it.**
- **Medicines:** INN/ATC (0007) is already the standard choice. Sound.
- **Conditions:** use internal ids plus an *optional* `icd10`/`icd11` mapping field. SNOMED CT licensing for Romania was not checked (UNRESEARCHED). Under the private-first principle it doesn't block the build, but it must be listed before publishing.

**0004-4. Conflict semantics (K4, K5, K6).** No research covers this, so the analysis is below.
- 0003's examples ("muscle-gain goal + CKD protein limit → the doctor's limit wins") are *cap versus target* cases. Most real overlaps are **compatible constraints**: a goal says protein 1.6-2.2 g/kg, age 65+ says ≥ 1.0-1.2 g/kg, CKD says ≤ 0.8 g/kg unless the clinician says otherwise.
  - Winner-takes-all by class throws away compatible lower-class constraints. Example: if a level-3 medicine rule exists for a nutrient, a level-4 pregnancy *floor* on the same nutrient would vanish, even though both could hold.
  - The correct operator is: **intersect the bounds** (max of floors, min of caps). Use the priority order **only when the intersection is empty**, and then drop the lower-class bound and record why. DMN calls this "Collect with min/max" plus "Priority". CQL rule authors do the same.
- The "same level, same person" check (K6) can be decided if `applies_to` uses only enumerations, booleans and numeric intervals. Two rules can co-apply exactly when, for every shared field, their sets or intervals intersect. That is a simple pairwise check, which works for a few hundred rules. With free-form expressions it can't be decided. This is the strongest argument for the closed condition schema in 0004-2.
- Fix K5: copy 0003's level 1 verbatim into 0004.

### Missed options
- **Typed configuration languages (CUE, Pkl)** as the authoring format. They have built-in types and constraints instead of YAML plus JSON Schema. Not recommended: they add a toolchain Claude and Daniel must install in CI, for little gain over YAML + JSON Schema. Named so the choice is explicit.
- **DMN hit policies** as the vocabulary for conflict resolution (0004-3). This is the most useful missed piece of prior art.
- **UCUM** for units, **CDS Hooks card shape** for engine output, and **optional ICD codes** for conditions: reuse instead of inventing.
- **Formula registry:** named, unit-tested Dart functions (`energy.mifflin_st_jeor`, `protein.g_per_kg`) whose *coefficients and sources* live in YAML. This resolves K7.

### Conflicts
- **0004 vs 0003 part 7** (K5): level 1 is incomplete in 0004.
- **0004 "no medical numbers in code" vs the formulas the research needs** (K7).
- **0004 vs 0005**: the asset format is deferred to 0005, which still lists it as open. That's harmless, but the web build favours JSON (K10).
- No conflict with 0006/0007/0008, which reuse "compiled, checked files like 0004" for food, medicine and recipe data.

### Verdict: **SOUND WITH FIXES**
The core choice (text files in Git, CI-checked, compiled and stamped per build) is right for one developer and needs no reversal. Live updates are even less needed on the web build. The gaps are in the parts that were never designed: the condition language, the conflict semantics, units and codes.

Exact fixes to 0004:
1. Replace the conflict-order line with 0003 part 7 level 1 verbatim: "safety and red flags, eating-disorder protection, vulnerable-group hard rules > clinician-set targets > conditions and medicines > life stage > goals > preferences".
2. Add **conflict semantics**: "Numeric effects are bounds (`min`/`max`/`target`) on a nutrient or quantity. Bounds from all applicable rules are intersected. The conflict order is used only when the intersection is empty; then the lower class is dropped and the drop is logged with both rule ids. Non-numeric effects (avoid/allow/timing) use the order directly."
3. Add a **closed condition schema**: `applies_to` may use only `all`/`any`/`not` and comparisons on an enumerated, typed list of profile fields (from 0002 Tier 0) with enum or interval values. No free-text expressions. CI checks pairwise overlap of same-class rules with conflicting effects (the decidable check in 0004-4) as well as running personas.
4. Add a **formula registry**: coefficients and their sources live in YAML; the code holds only the named formula shape, unit-tested against worked examples from the source. Reword "the engine never contains medical numbers in code" accordingly.
5. **Units in UCUM** (validated with the `ucum` package). **Nutrients** get a fixed internal id list mapped to the food database's component codes (0006). **Conditions** get internal ids with optional ICD-10/ICD-11 codes. Add "check SNOMED CT/ICD licence terms" to "before publishing".
6. **YAML hygiene:** parse only with Dart `package:yaml`. Validate with JSON Schema after parsing. ids, versions and codes are quoted strings. Anchors, aliases and merge keys are banned.
7. Choose **JSON** for the compiled asset unless a measured size or speed problem appears. This keeps the web build simple.
8. Shape engine outputs like CDS Hooks cards (summary, indicator, source, rule ids, knowledge version). No new dependency.

---

## 0005 Part 1. Hybrid: the language model talks; a Dart rule engine on the device owns every number; red flags are rule-based

### Premises

| # | Premise | Source in repo | Status after this audit |
|---|---|---|---|
| E1 | A model alone can't guarantee exact, sourced numbers | `research/behaviour/05` S3 "hallucinated nutrition facts" | **VERIFIED today.** Goodell et al. 2025 (npj Digit Med): ChatGPT gave "incorrect responses in one-third of trials" across 48 medical calculation tasks. Multimodal LLMs estimating meal energy from photos: MAPE about 36% for the best models (Fridolfsson 2025). LLM nutrient estimates for described meals "fall short of the precision required for clinical deployment or commercial consumer-facing applications" (Carrillo-Larco 2026). |
| E2 | Tool calls ("the model calls the engine like a calculator") fix that | none in research | **VERIFIED, with a limit.** Goodell 2025: with task-specific tools, wrong answers fell 5.5-fold (LLaMa) and 13-fold (GPT) "compared to the unimproved models". Errors dropped but **didn't reach zero**. So "it never invents them" needs an output check; tool access alone doesn't guarantee it. |
| E3 | Behaviour change needs natural conversation that fixed rules can't provide | `research/behaviour/05` S3, `behaviour/README.md` | **SECONDARY and partly a hypothesis.** The research grades chatbots **B** for modest short-term behaviour gains and **C** for long-term nutrition outcomes. Its own planned experiment (05 line 358, "Template vs LLM-rendered message MRT ... Tests whether the LLM adds anything beyond templates") shows the benefit is not established. That doesn't sink the decision, because 0005 already makes the model optional. But "can't provide" overstates the evidence. |
| E4 | Red flags are detected by fixed rules on user text, before and after the model replies | 0003 part 2; research area 05 lists the red flags | **The policy has support. The mechanism was never researched.** For the policy: a structured stress test of ChatGPT Health (Ramaswamy et al., Nat Med 2026) found it "undertriaged 52%" of gold-standard emergencies and that "crisis-intervention messages activated unpredictably". Symptom-checker reviews (Wallace 2022; Riboli-Sasco 2023) found triage accuracy of 48.8-90.1% and "suboptimal" in 9/13 studies. Not handing urgency to a model is right. **UNRESEARCHED:** how fixed rules *read free text* in Romanian and English. Diacritics or their absence, negation ("n-am dureri în piept"), slang, typos and paraphrase all defeat plain keyword rules. No recall figure exists for the approach. |
| E5 | The engine is a pure Dart package: deterministic, offline, and it runs on the phone | 0001, 0005 | **VERIFIED for native.** **For the web build (the iPhone path, 0010):** pure Dart compiles to JS and Wasm, and every candidate dependency checked (`yaml`, `json_schema`, `ucum`, `cel`, `cql`) is tagged `platform:web` on pub.dev. Caveats: (a) on the web, `int` and `double` share one 64-bit float, so integers are exact only to 2^53 and integral doubles behave as ints (Dart numbers page via dart.cn mirror and the `avoid_js_rounded_ints` diagnostic; SECONDARY, dart.dev blocked). This is harmless for nutrition values but can break type checks and string formatting between VM and web. (b) **Offline on the web is not automatic.** Flutter docs (Flutter 3.50, page updated 2026-11-30): "Flutter no longer generates or manages a caching service worker by default ... If your application requires offline support ... you need to configure a service worker yourself." **VERIFIED.** |
| E6 | "Same output for the same input" | 0005 | **Incomplete.** Age, pregnancy week, fasting days (the Orthodox calendar, 0002 #9) and weight trends all depend on *today's date and time zone*. Unless `now`, the time zone and the knowledge version are explicit inputs, the engine isn't deterministic. |
| E7 | Structured model outputs (parsed meals) are validated against schemas; anything touching a rule is re-checked by the engine | 0005 | **Sound, with a gap.** Parsing "a plate of sarmale" into grams *is* a portion number. 0005 says portions belong to the engine only, yet the model is asked to parse meals. Unless the model returns food + a portion *descriptor* (plate, piece, cup) and the engine converts it from a sourced portion table, the model is producing a number (E1 data: about 36% energy error). |
| E8 | The model may only show numbers the engine returned | 0005 | **No mechanism specified.** `research/behaviour/05` S3 specifies one: an output filter (tone linter, **number filter for hide-numbers mode**, ED keyword and calorie-floor check, medical-claims check), with fallback to a vetted template. 0005 dropped it. E2 shows it is needed. |
| E9 | Firebase AI Logic tool calls come back to the app, which runs the Dart engine (also on the web) | `research/engine-hosting/02` line 107 | **VERIFIED today** (firebase.google.com/docs/ai-logic/function-calling): "your app needs to make the actual call to that function ... After the function returns ... your app needs to pass it back to the model"; "The model does not call the function directly." Code tabs include Web and Dart. The page doesn't discuss invalid or hallucinated arguments beyond "TODO(developer): Handle invalid arguments." |
| E10 | Safety under adversarial input (prompt injection) | none | **UNRESEARCHED.** OWASP's LLM Top 10 ranks prompt injection first and "excessive agency" in the top half (2025 list; a 2026 edition reportedly moves excessive agency to third; SECONDARY via CSA/HackerOne summaries, genai.owasp.org blocked). Nouri-specific vector: **Open Food Facts product names and ingredients are user-contributed** (0006 uses OFF live). If they enter the model's context, that is an indirect-injection path. |
| E11 | Without the model, the app still works through taps and forms | 0005 | Design premise; consistent with 0003 and 0012. Sound. |
| E12 | LLM behaviour is tested | 0010 (fixed RO/EN conversation test set: "correct tool calls, red flags caught, no invented numbers"); 0012 #11 (about 200 messages); 05 S3 (200+ pushback dialogues, release gate) | **Sound, and stronger than 0005's text suggests.** 0005 should reference it explicitly. |

### Investigations

**0005-1. Is "LLM talks, deterministic tools compute" the accepted pattern?** Yes. Goodell 2025 (above) is the clearest direct test. Tool-augmented agents ("OpenMedCalc") beat RAG and code interpreters for medical calculations. Ramaswamy 2026 shows why urgency must not sit with a general model. A narrative review in respiratory care (Porcella 2026) concludes: "When inputs are complete, structured and guideline-concordant, outputs stabilise ... When inputs are ambiguous or incomplete, errors expand, often through dangerous omissions." That supports 0005's split. No evidence found for a better alternative architecture.

**0005-2. Does rule-only red-flag detection on free text work?** No study found tests keyword or regex red-flag detection on lay free text in Romanian. The evidence cuts both ways:
- a general LLM undertriaged about half of emergencies (Ramaswamy 2026);
- an LLM used for ED triage prospectively had only 2.0% under-triage but 21.5% over-triage (Taş & Yorgun, Int Emerg Nurs 2026, n = 4,553);
- prompting shifted models "toward safety" with more over-triage (Xu 2025).

The defensible design is **layered and asymmetric**, consistent with 0003 ("never by a model's judgement"):
1. A deterministic lexicon layer: Romanian and English, diacritic-folded, with negation handling and common misspellings, run before and after every model turn. It is the floor and can't be switched off.
2. Structured follow-up questions (taps) owned by the engine whenever a symptom term is hit. These yes/no answers drive the level-2/3 decision, as 0003 intends.
3. The model may only *extract* symptom mentions into a schema, which the engine's rules then score. It can **raise** urgency (trigger the structured questions) but can never lower or clear a level the lexicon set.

This keeps the decision with the rules while catching paraphrases the lexicon misses. The red-flag recall of layer 1 alone, and of layers 1+3, must be measured on the 0012 #11 test set (red-flag items in both languages, including negated and misspelled ones) before the private build relies on it.

**0005-3. Does the Dart engine run unchanged in the Flutter web build?** Yes, as code (E5). Two things must be added: (a) run the engine and persona tests on the VM **and** in the browser (`dart test -p chrome`, and the Wasm compiler if the web build uses `--wasm`), and pass all number formatting through one formatter, so that VM and web results are byte-identical; (b) offline web use of the engine needs a custom service worker that precaches the knowledge asset (Flutter 3.50 FAQ, verified). This overlaps with the 0001/0010 audit's iPhone web spike.

**0005-4. Tool-calling safety.** Today's Firebase docs leave argument validation to the developer (E9). Best practice (OWASP LLM06 "excessive agency", SECONDARY):
- every tool the model can call is **read-only and side-effect-free** (compute targets, look up an interaction, score a meal);
- anything that writes (saving a log, changing a profile field) goes through a **user-confirmed** UI step;
- all tool arguments are schema-validated, with out-of-range values rejected rather than clamped;
- untrusted text (OFF names, recipe text, earlier user messages) is passed to the model as quoted data, never as instructions.

### Missed options
- **Template-first rendering, with the LLM only where it measurably helps.** The research proposes it (05 MRT, line 358); 0005 doesn't mention it. It costs nothing to record: "fixed templates are the default for advice text; the model adds conversation, parsing and reflection".
- **Asymmetric model use for red flags** (0005-2): the model as extractor and escalator, never as the decider.
- **The output filter from 05 S3** (number provenance, hide-numbers, ED and calorie-floor, tone, medical claims), with template fallback. It is designed in research but missing from the decision.
- **Off-the-shelf guardrail models and frameworks** (e.g. Llama Guard, NeMo Guardrails) were not considered. They can't run in a Dart/browser client without a server, and the rule-based filter above covers the main risks, so this is noted, not recommended.

### Conflicts
- **0005 (portions are engine-only) vs 0005 (the model parses meals)** (E7): needs a portion-descriptor contract and a sourced portion table in `knowledge/`.
- **0005 vs research/behaviour/05 S3 and 0012 point 8:** 0012 adopts "the LLM speaks, the rule engine decides", but the output filter and template fallback that make that true are not in 0005.
- **0005 ("works offline") vs the Flutter web reality** (E5b): no offline web use without a custom service worker. It also links to the 0001/0010 audit.
- **0005 vs 0003 part 2:** no conflict, *provided* the model is extraction and escalation only (0005-2). Record this explicitly so it isn't later read as "the model judges red flags".
- **0005 "Still open" 2 (hosting) vs 0009 (Spark plan):** already noted in 0005; not this group's scope.

### Verdict: **SOUND WITH FIXES**
The hybrid split is the best-supported decision in this group. Direct 2025-2026 evidence shows LLMs are unreliable at calculations and emergency triage, and that task-specific tools cut those errors sharply. What is missing is the enforcement layer, which the research already designed, and the red-flag mechanism on free text, which nobody researched.

Exact fixes to 0005 Part 1:
1. Add the **output filter** from `research/behaviour/05` S3 as a binding rule:
   - every model reply passes a deterministic check before display;
   - any number in the reply must match a number in that turn's engine tool results (same value and unit, after formatting);
   - in hide-numbers mode, no numbers at all;
   - ED and calorie-floor phrases, the tone linter (12 `language.food_moral` etc.) and the medical-claims check run too;
   - on failure, show the vetted template for that engine result.
2. Specify the **red-flag mechanism** as layered and asymmetric (0005-2): lexicon floor (RO/EN, diacritic-folded, negation-aware), engine-owned structured follow-up questions, and the model allowed only to extract or escalate, never to downgrade. Add a release gate: on the red-flag items of the 0010/0012 test set, **zero missed level-3 items** and a recorded recall figure for level 2.
3. **Meal-parsing contract:** the model returns `{food_ref or free name, portion_descriptor, count}`, never grams or kcal. The engine converts descriptors using a sourced portion table in `knowledge/`.
4. **Determinism:** the engine's inputs include `now`, the time zone (default Europe/Bucharest) and the knowledge version, and every output records them.
5. **Web parity:** CI runs engine and persona tests on the Dart VM and in Chrome (dart2js, plus Wasm if used); one shared number formatter; no `is int` / `is double` checks on decoded JSON.
6. **Offline web:** precache the compiled knowledge asset and food database with a custom service worker (Flutter 3.50 no longer generates one). Cross-reference the 0001/0010 spike.
7. **Tool-calling safety:** model-callable tools are read-only; writes need user confirmation; arguments are schema-validated and rejected (not clamped) when out of range; OFF product text and recipe text go to the model as quoted data only.
8. Tone down the "why": "Conversation is expected to help engagement (research grade B short-term, C long-term) and is tested against templates (05 MRT). The model is optional, so safety never depends on it."
9. Link 0005 to the existing test commitments (0010 item 1, 0012 #11, 05 S3 anti-sycophancy release gate).

Private-first (0002): none of these is a publication-only restriction; all apply to the private build. Before publishing: AI Act Art. 50(1) disclosure is already in research (09 R22), and the MDR status of the red-flag and differential features is already in 0003 part 1. No new publication-only items from this group except the SNOMED/ICD licence check in 0004 fix 5.

---

## Sources

Opened today (2026-12-16):
- pub.dev API (`/api/packages/<name>` and `/score`): yaml 3.1.4 (2026-08-28); json_schema 5.2.2 (2025-10-08); jsonlogic 2.0.2 (2022-02-16); cel 0.6.2 (2026-12-09); cql 0.8.0 (2026-10-08); fhir_r4_cql 0.16.0 (2026-12-15); fhir_path 0.15.16; ucum 0.9.1 (2026-10-05); pub.dev search "dmn" (no results).
- https://raw.githubusercontent.com/dart-lang/tools/main/pkgs/yaml/lib/src/loader.dart (boolean scalars, lines 265-266) and the yaml README.
- https://raw.githubusercontent.com/google/cel-spec/master/README.md ("CEL evaluates in linear time, is mutation free, and not Turing-complete.")
- https://raw.githubusercontent.com/atn832/cel-dart/master/README.md ("cel-go supports checking types at compilation time, whereas we throw runtime errors at evaluation time.")
- https://docs.flutter.dev/platform-integration/web/faq (Flutter 3.50, updated 2026-11-30; service-worker quote).
- https://firebase.google.com/docs/ai-logic/function-calling (function execution by the app; Web and Dart tabs).
- Based on articles retrieved from PubMed:
  - Goodell AJ et al. Large language model agents can use tools to perform clinical calculations. npj Digit Med 2025;8:163. PMID 40097720. [DOI](https://doi.org/10.1038/s41746-025-01475-8)
  - Ramaswamy A et al. ChatGPT Health performance in a structured test of triage recommendations. Nat Med 2026;32(5):1671-1675. PMID 41731097. [DOI](https://doi.org/10.1038/s41591-026-04297-7)
  - Taş O, Yorgun M. Prospective real-world evaluation of LLM-assisted triage. Int Emerg Nurs 2026;90:101952. PMID 43179822. [DOI](https://doi.org/10.1016/j.ienj.2026.101952)
  - Xu L et al. Diagnosis and triage performance of contemporary LLMs on short clinical vignettes. J Med Syst 2025;49:141. PMID 41108346. [DOI](https://doi.org/10.1007/s10916-025-02284-y)
  - Porcella A et al. Large language models in respiratory care: safety and clinical integration. ERJ Open Res 2026;12(4). PMID 42577758. [DOI](https://doi.org/10.1183/23120541.01699-2025)
  - Wallace W et al. Diagnostic and triage accuracy of digital and online symptom checkers: systematic review. npj Digit Med 2022;5:118. PMID 35977992. [DOI](https://doi.org/10.1038/s41746-022-00667-w)
  - Riboli-Sasco E et al. Triage and diagnostic accuracy of online symptom checkers: systematic review. J Med Internet Res 2023;25:e43803. PMID 37266983. [DOI](https://doi.org/10.2196/43803)
  - Fridolfsson J et al. Performance evaluation of 3 LLMs for nutritional content estimation from food images. Curr Dev Nutr 2025;9(10):107556. PMID 41081011. [DOI](https://doi.org/10.1016/j.cdnut.2025.107556)
  - Carrillo-Larco RM et al. Evaluating LLM accuracy in predicting Peruvian meal nutrition. J Nutr 2026;156(10):101786. PMID 42607839. [DOI](https://doi.org/10.1016/j.tjnut.2026.101786)
  - O'Hara C et al. An evaluation of ChatGPT for nutrient content estimation from meal photographs. Nutrients 2025;17(4):607. PMID 40004936. [DOI](https://doi.org/10.3390/nu17040607)

Secondary (search summaries; hosts blocked, so they need re-opening when allowed):
- Dart number representation on the web: https://dart.cn/guides/language/numbers ; https://dart.dev/tools/diagnostics/avoid_js_rounded_ints
- openEHR GDL2 status: https://specifications.openehr.org/releases/CDS/latest/GDL2.html ; https://discourse.openehr.org/t/gdl2-guideline-language-v2-released/14407
- CQL and CDS Hooks status: https://cql.hl7.org/ ; https://cql.hl7.org/v2.0-changelog.html ; https://cds-hooks.hl7.org/2.0 ; https://developer.digitalhealth.gov.au/standards/cds-hooks-2-0-release
- OWASP LLM Top 10: https://cloudsecurityalliance.org/articles/the-owasp-top-10-for-llm-applications-2026-what-changed-and-why-it-matters ; https://www.hackerone.com/ai/owasp-top-10-llms-2025
- Flutter service worker deprecation announcement: https://groups.google.com/g/flutter-announce/c/0Vv-j_TyrdI

In-repo: `docs/decisions/0003, 0004, 0005, 0010, 0012`; `research/README.md` §5; `research/behaviour/05-motivation-coaching-ethics.md` S3 and line 358; `research/behaviour/README.md` lines 22, 192-206; `research/engine-hosting/02-model-providers.md` line 107; `research/areas/09-behaviour-safety-regulation.md` R22.

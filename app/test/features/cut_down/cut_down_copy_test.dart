// Every word the cutting-down screens show passes the engine's banned list
// (research/behaviour/habits.md "Wording rules", "Taste message", "Caffeine
// withdrawal headache": no labels, no detox, no streaks, no single
// withdrawal percentage, no pain-reliever name; matched on whole words of
// folded text) and 0012 section 5's list ("should", "must", "missed", ...).
// Checked twice: the copy file's strings and functions over every input,
// and every string literal in the feature's source, so nothing inline
// escapes.
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/features/cut_down/cut_down_copy.dart';

/// 0012 section 5 (reminder_copy_test.dart keeps the same list).
const _wordsOf0012 = ['should', 'must', 'failed', 'missed', 'we miss you', "i'm sad", 'streak'];

/// Every word any wave-1 condition approach bans (phase 6 D8, combined as
/// D8 combines them): cutting-down copy passes them all, so it reads the
/// same whichever approaches are on (phase 8 "Plug-in to phase 6").
final _everyApproachTone = ToneDimension.combine([
  for (final approach in wave1Approaches)
    for (final change in approach.changes) change.effectFor(InsideAnswers.none).tone,
]);

/// Engine safety lines that keep 0003's exact wording ("A headache in
/// pregnancy should be checked", 0003 part 2 level 2; H pregnancy row):
/// 0012 section 5 is about what reminders and coaching say, and a safety
/// line is quoted exactly, never reworded to fit it.
const _exempt0012 = {pregnancyHeadacheText, postpartumHeadacheText};

void _check(String text) {
  expect(bannedIn(text, tone: _everyApproachTone), isEmpty, reason: text);
  final lower = text.toLowerCase();
  for (final word in _wordsOf0012) {
    expect(RegExp('\\b${RegExp.escape(word)}\\b').hasMatch(lower), isFalse, reason: '"$word" in: $text');
  }
}

void main() {
  final drinks = [
    for (final d in CaffeineDrink.values)
      for (final b in Brew.values) DrinkAt(d, minute: 900, brew: b),
  ];

  test('the approach tone holds every banned word of wave 1', () {
    expect(_everyApproachTone.words, containsAll(['willpower', 'voință', 'challenge', 'relapse', 'detox']));
  });

  test('the fixed strings', () {
    expect(cutDownFixedStrings, isNotEmpty);
    cutDownFixedStrings.forEach(_check);
  });

  test('every worded value of every input', () {
    final texts = <String>[
      for (final k in CutDownKind.values) ...[
        kindName(k),
        kindBlurb(k),
        countNoun(k),
        reflection(k),
        quotedWord(k, 'addiction'),
        quotedWord(k, 'dependență'),
        countBaselinePrompt(k),
        countBaselineNote(k),
        setupProgress(k, 3, 9),
        activeGoalLine(k),
        reachedLine(k, 7),
        reachedLine(k, 0),
        reachedLine(k, null),
        countWeek(4, 7, k),
        countWeek(4, null, k),
        ...environmentIdeas(k, energyDrinks: true, distance: true),
        for (final (cue, action) in planIdeas(k)) planSentence(cue, action),
        insightLine(const CueInsight(fromMinute: 840, toMinute: 960, cue: CueChip.atWork), k),
        estimateQuestion(k),
      ],
      ...pauseLines(CutDownPauseReason.values.toSet()),
      for (final mgShown in [true, false]) ...[
        for (final f in CutDownForm.values) ?formLine(f, mgShown: mgShown),
        for (final n in CutDownNote.values) noteLine(n, mgShown: mgShown),
      ],
      for (final f in CutDownFlag.values) ?flagLine(f),
      for (final a in CaffeineMedicineAnswer.values) medicineAnswerLabel(a),
      for (final w in CaffeineWhy.values) whyLabel(w),
      for (final d in drinks) ...[drinkLabel(d), drinkAtLine(d), tapLabel(d), tapSemanticsLabel(d)],
      for (final s in DaySlot.values) slotName(s),
      for (final s in CupSize.values) sizeName(s),
      for (final b in FastFoodBucket.values) bucketLabel(b),
      for (final e in EndPoint.values) endLabel(e),
      for (final g in CaffeineGoal.values) caffeineGoalLabel(g),
      for (final s in CaffeineSwap.values) caffeineSwapLabel(s),
      for (final c in CueChip.values) cueChipLabel(c),
      for (final s in FastFoodStep.values) fastFoodStepLine(s),
      for (final m in MaintenanceMode.values) maintenanceLabel(m),
      for (final a in HeadacheAnswer.values) headacheAnswerLabel(a),
      for (final f in RedFlag.values) redFlagQuestion(f),
      // The Romanian for the check-in questions (headache-check.md).
      for (final f in RedFlag.values) redFlagQuestionRo(f),
      painRelieversQuestionRo,
      overAWeekQuestionRo,
      notUsualNoStepLineRo,
      for (final mgShown in [true, false]) ...[
        dayAmount(mg: 113.6, atLeast: true, cups: 3, mgShown: mgShown),
        caffeineToday(mg: 200, atLeast: false, cups: 1, mgShown: mgShown),
        limitLine(
          const CaffeineLimit(mgPerDay: 200, reason: CaffeineLimitReason.pregnancy),
          mgShown: mgShown,
          cup: const DrinkAt(CaffeineDrink.filterCoffee, minute: 0),
        ),
        limitLine(const CaffeineLimit(mgPerDay: 150, reason: CaffeineLimitReason.underEighteen), mgShown: mgShown),
      ],
      for (final withWeight in [true, false]) fastFoodEvidence(withWeight: withWeight),
      neutralReflection('I want to feel better'),
      ...sweetDrinkSwaps(dietDrinks: true, sparkling: true),
      ...sweetsSwaps(conditionLimits: false),
      ...fastFoodSwaps(dietDrinks: true),
      ...fastFoodSwaps(dietDrinks: false),
      fastFoodTargetLine(4),
      fastFoodTargetLine(null),
      cutOffLine(23 * 60),
      cueGenericLine(15 * 60),
      existingPlanLine('When I get home, I will drink a glass of water.'),
      countToday(2),
      daysAtOrUnderLine(1),
      daysAtOrUnderLine(12),
      swapLine('Water'),
      environmentLine('A smaller cup'),
      advanceLine(7),
      atOnceLine(240),
      for (final mgShown in [true, false]) ...[
        swapCaffeineLine(95, mgShown: mgShown),
        swapCaffeineLine(-60, mgShown: mgShown),
      ],
      perDay(3),
      perWeek(16),
      for (final (i, week) in taperFor([
        for (final slot in DaySlot.values) DrinkAt.atSlot(CaffeineDrink.filterCoffee, slot),
      ], const CaffeineEndGoal.coffeeFree()).indexed) ...[
        taperWeekLine(i, week, mgShown: true),
        taperWeekLine(i, week, mgShown: false),
        nextChangeLine(week),
      ],
    ];
    expect(texts.length, greaterThan(150));
    texts.forEach(_check);
  });

  test('every string literal in the feature, inline ones included', () {
    final literal = RegExp(
      r"'((?:[^'\\\n]|\\.)*)'"
      '|'
      r'"((?:[^"\\\n]|\\.)*)"',
    );
    final files = Directory('lib/features/cut_down')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    var count = 0;
    for (final file in files) {
      for (final line in file.readAsLinesSync()) {
        if (line.trimLeft().startsWith('//') || line.trimLeft().startsWith('import ')) continue;
        for (final m in literal.allMatches(line)) {
          _check(m.group(1) ?? m.group(2)!);
          count++;
        }
      }
    }
    expect(count, greaterThan(300));
  });

  test('numbers off: the form and note lines name no mg (H "Progress feedback")', () {
    for (final f in CutDownForm.values) {
      expect(formLine(f, mgShown: false) ?? '', isNot(contains('mg')));
    }
    for (final n in CutDownNote.values) {
      expect(noteLine(n, mgShown: false), isNot(contains('mg')));
    }
    expect(decafNote, isNot(contains('mg')));
  });

  test('nothing about withdrawal shows before the red flags are asked', () {
    for (final text in [headacheSubtitle, checkInDueLine]) {
      expect(text.toLowerCase(), isNot(contains('common')));
      expect(text.toLowerCase(), isNot(contains('passes')));
    }
  });

  test('the engine lines shown as they are pass too, 0012 words included', () {
    final shown = [
      ...cutDownFixedCopy,
      stopAllText,
      pregnancyReliefText,
      lithiumShakingText,
      minorEnergyDrinkLine,
      painRelieverLine,
      headacheAskGpText,
      headacheNotUsualPatternText,
      headacheNewMedicineText,
      pregnancyHeadacheText,
      postpartumHeadacheText,
    ];
    for (final text in shown) {
      expect(bannedIn(text).where((w) => w != 'out of control'), isEmpty, reason: text);
      final lower = text.toLowerCase();
      for (final word in _wordsOf0012) {
        if (_exempt0012.contains(text) && word == 'should') continue;
        expect(RegExp('\\b${RegExp.escape(word)}\\b').hasMatch(lower), isFalse, reason: '"$word" in: $text');
      }
    }
    // The exemption covers only these two, and only "should".
    for (final text in _exempt0012) {
      expect(text, contains('should be checked'));
    }
  });

  test('"addiction" and "dependență" appear only when quoting the person (H "Wording rules")', () {
    bool hasNoun(String text) => wordsIn(text).any(quotableWords.contains);
    for (final text in [...cutDownFixedStrings, ...cutDownFixedCopy]) {
      expect(hasNoun(text), isFalse, reason: text);
    }
    for (final k in CutDownKind.values) {
      expect(hasNoun(reflection(k)), isFalse, reason: k.name);
      expect(quotedWord(k, 'dependență'), contains('"dependență"'));
      expect(quotedWord(k, 'addiction'), contains('"addiction"'));
    }
  });

  test('an end of none is worded as an action, not a zero count', () {
    for (final k in CutDownKind.values) {
      expect(reachedLine(k, 0), isNot(contains('0')), reason: k.name);
      expect(reachedLine(k, 0), "You've kept to your plan for a month.", reason: k.name);
    }
  });

  test('the withdrawal reassurance is H\'s, verbatim, with "up to about 9 days", then the offer', () {
    expect(
      '$commonLine $holdOfferLine',
      "That's common in the first couple of days. For most people it passes within a few days to a week; "
          'sometimes it takes up to about 9 days. Want to hold this step?',
    );
  });

  test('the caffeine limit with numbers off or under 18: never mg, never an energy drink or cola as the unit', () {
    const minor = CaffeineLimit(mgPerDay: 150, reason: CaffeineLimitReason.underEighteen);
    // No usual drink with an mg (instant coffee): no number at all.
    expect(limitLine(minor, mgShown: false), limitNoNumberLine);
    expect(limitNoNumberLine, isNot(contains('mg')));
    expect(limitNoNumberLine, isNot(matches(RegExp(r'\d'))));
    // Name and mg from the same drink: 150 / 50 = 3 black teas.
    final cup = limitUnitCup([
      DrinkAt.atSlot(CaffeineDrink.energyDrink, DaySlot.morning),
      DrinkAt.atSlot(CaffeineDrink.blackTea, DaySlot.afternoon),
    ], minor: true);
    expect(limitLine(minor, mgShown: false, cup: cup), 'Your limit: about 3 black teas a day.');
    // A cup bigger than the limit gives no "about 0".
    expect(
      limitLine(minor, mgShown: false, cup: DrinkAt.atSlot(CaffeineDrink.largeCafeCoffee, DaySlot.morning)),
      limitNoNumberLine,
    );
  });

  test('the headache check-in wording (research/behaviour/headache-check.md L3–L11)', () {
    // L9 and G1: NHS 999's two conditions joined by "or" to NICE CG150
    // 1.1.1's peak within 5 minutes; no "within a minute" or "worst ever".
    expect(
      redFlagQuestion(RedFlag.thunderclap),
      'Did it start suddenly, and either reach its worst within about 5 minutes or become extremely painful?',
    );
    expect(
      redFlagQuestionRo(RedFlag.thunderclap),
      'A început brusc și fie a ajuns la maximum în aproximativ 5 minute, fie a devenit extrem de dureroasă?',
    );
    expect(redFlagQuestion(RedFlag.thunderclap), isNot(contains('a minute')));
    expect(redFlagQuestion(RedFlag.thunderclap), contains('5 minutes'));
    expect(redFlagQuestion(RedFlag.thunderclap), isNot(contains('worst ever')));
    // G2: CG150 1.1.1 "change in personality", in the level-3 question.
    expect(
      redFlagQuestion(RedFlag.confusionOrFainting),
      'Any confusion, trouble remembering things, a change in personality or behaviour, drowsiness, fainting or a '
      'seizure?',
    );
    expect(
      redFlagQuestionRo(RedFlag.confusionOrFainting),
      'Aveți confuzie, greutăți în a vă aminti lucruri, o schimbare de personalitate sau de comportament, somnolență, '
      'leșin sau o criză?',
    );
    expect(levelThreeFlags, containsAll([RedFlag.thunderclap, RedFlag.confusionOrFainting]));
    // G3: CG150 1.1.1 "a substantial change in the characteristics".
    expect(
      redFlagQuestion(RedFlag.newKind),
      'Is this a new kind of headache for you, or very different from your usual headaches?',
    );
    expect(
      redFlagQuestionRo(RedFlag.newKind),
      'Este un fel nou de durere de cap pentru dumneavoastră, sau este foarte diferită de durerile de cap pe care le '
      'aveți de obicei?',
    );
    // G4: no screening question is left in the copy.
    expect(cutDownFixedStrings, isNot(contains('Is anything about it new, unusual or getting worse?')));
    // L3: each sign alone; bright light at level 3.
    expect(redFlagQuestion(RedFlag.feverStiffNeckOrRash), contains('bright light'));
    expect(redFlagQuestion(RedFlag.feverStiffNeckOrRash), isNot(contains(' with ')));
    // L11: ICHD-3 8.2's 10 days a month, in the question and both level-1 copies.
    expect(painRelieversQuestion, contains('10 or more days'));
    expect(levelOneLine, cutDownSafetyCopy[CutDownSafetyMessages.headacheAskGp]!.en);
    expect(notUsualPatternLine, cutDownSafetyCopy[CutDownSafetyMessages.headacheNotUsualPattern]!.en);
    expect(newMedicineLine, cutDownSafetyCopy[CutDownSafetyMessages.headacheNewMedicine]!.en);
    // Every question has its Romanian, distinct from the English.
    for (final f in RedFlag.values) {
      expect(redFlagQuestionRo(f), isNot(redFlagQuestion(f)), reason: f.name);
      expect(redFlagQuestionRo(f), isNotEmpty, reason: f.name);
    }
    expect(painRelieversQuestionRo, contains('10'));
    // Before any step the outside-window line names no step.
    expect(notUsualNoStepLine, isNot(contains('step')));
    expect(notUsualNoStepLine, contains('GP'));
    expect(redFlagQuestionRo(RedFlag.vomiting), contains('vărsături'));
    // "Very bad or unusual" with every answer no is never called "common"
    // (browser review, 2026-12-17).
    expect(veryBadLine, isNot(contains('common')));
    expect(veryBadLine, contains('GP'));
    // The Romanian note: both forms of address, both name 112.
    expect(englishOnlyNoteRoFormal, contains('112'));
    expect(englishOnlyNoteRoInformal, contains('112'));
    expect(englishOnlyNoteRoFormal, contains('sunteți'));
    expect(englishOnlyNoteRoInformal, contains('ești'));
  });
}

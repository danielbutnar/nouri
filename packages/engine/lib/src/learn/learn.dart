// Learn: the part of Nouri that explains the research behind it (phase 9;
// Daniel, 2026-12-17: "an educational portal in which based on your profile
// you also get some summarization and also the links to the full studies").
//
// Research and content only for now: the screens wait for the regroup after
// phases 3–8 (docs/decisions/0016-learn.md, Proposed). This file holds the
// topic model and the one function that decides what a person sees, so the
// safety rules are tested here, without Flutter.
//
// The rules (research/learn/; 0003; 0015):
// - Tailored only to what the person reported, never inferred. A topic is
//   picked "for you" from profile answers alone, never from logs, chat or a
//   screen result.
// - A positive eating screen and "rather not say" are never used to pick a
//   topic: that would show the screen result back (0003 part 4.1). Only a
//   "yes" to "Have you ever had an eating disorder?" picks eating-problems.
// - Condition topics follow the same switch as condition approaches (0015):
//   the condition is reported, the "conditions and medicines" consent is on,
//   and, for a condition 0015 gives an approach, that approach is active.
//   They are never in the browsable library.
// - Numbers (calories, grams, kg, mg, servings) live only in a topic's
//   [LearnTopic.figures], shown only when numbers are on, no 0003 numbers
//   lock applies, and no safety pause or 0003 part 4.4 check-in is open.
// - During a pause or check-in, food-restriction-adjacent topics and the
//   weight topic are hidden; an eating answer hides the restriction topics.
import '../conditions/adaptation.dart' show zeroAlcoholFor;
import '../conditions/evidence.dart';
import '../profile/gates.dart';
import '../profile/profile.dart';

/// English and Romanian text. Romanian comes in both forms of address the
/// person can choose (0011 item 9): "tu" ([ro]) and "dumneavoastră"
/// ([roFormal]).
class Bilingual {
  const Bilingual(this.en, this.ro, [this.roFormal]);

  final String en;
  final String ro;

  /// The "dumneavoastră" form; null when the text addresses nobody (a title).
  final String? roFormal;

  /// The text in [language] ("ro" or "en"; anything else reads English).
  String of(String language, {bool formal = false}) => language == 'ro' ? (formal ? roFormal ?? ro : ro) : en;
}

/// What a topic is, which decides who may browse it.
enum LearnKind {
  /// Anyone may browse it (eating basics, protein, sleep).
  general,

  /// Anyone may browse it; picked "for you" by a profile answer (pregnancy,
  /// fasting, plant-based eating).
  profile,

  /// Anyone may browse it, because finding help must not need a label
  /// (eating problems). Picked "for you" only by the person's own "yes".
  support,

  /// About a condition the person reported. Only through the condition
  /// switch; never browsable by others.
  condition,
}

/// What a link points to.
enum LinkKind {
  /// A study or a systematic review.
  study,

  /// An official guideline (NICE, WHO, EFSA, a national body).
  guideline,

  /// A plain public resource (NHS pages, WHO fact sheets).
  public,
}

/// A link to a full study or a public resource. Links only: no copied text.
class LearnLink {
  const LearnLink({
    required this.title,
    required this.url,
    required this.publisher,
    required this.kind,
    required this.language,
    required this.openAccess,
    this.year,
  });

  final String title;
  final String url;
  final String publisher;
  final LinkKind kind;

  /// "en" or "ro".
  final String language;

  /// The full text is free to read.
  final bool openAccess;

  /// The year of publication or last update, shown with the publisher
  /// (research/learn/02 P9).
  final int? year;
}

/// How a topic's links may be opened (research/learn/02 P11, a tightening
/// under 0003 part 4): study pages are full of numbers.
enum LinkAccess {
  /// Links open normally.
  open,

  /// Numbers are off by the person's own choice: links open behind a note,
  /// "These pages use numbers".
  behindNumbersNote,

  /// Numbers are forced off (a 0003 lock) or a pause or check-in is open:
  /// publisher names only, no links.
  publisherOnly,
}

/// Who a topic is picked for. Every audience reads a field that already
/// exists in [Profile] or [SafetyGates]: nothing is inferred.
sealed class LearnAudience {
  const LearnAudience();
}

/// Everyone who may use Nouri.
class Everyone extends LearnAudience {
  const Everyone();
}

/// Nobody yet: a library topic whose "for you" field is not in the profile
/// yet (for example the phase 8 cut-down goals). [pending] says which.
class NotPickedYet extends LearnAudience {
  const NotPickedYet(this.pending);

  final String pending;
}

class GoalIn extends LearnAudience {
  const GoalIn(this.goals);

  final Set<Goal> goals;
}

class WhyIn extends LearnAudience {
  const WhyIn(this.whys);

  final Set<Why> whys;
}

class ActivityIn extends LearnAudience {
  const ActivityIn(this.levels);

  final Set<Activity> levels;
}

/// The person said they train for a sport.
class Trains extends LearnAudience {
  const Trains();
}

class EatingPatternIn extends LearnAudience {
  const EatingPatternIn(this.patterns);

  final Set<EatingPattern> patterns;
}

class FastingIn extends LearnAudience {
  const FastingIn(this.kinds);

  final Set<Fasting> kinds;
}

/// Only for people who are asked about pregnancy ([Profile.asksPregnancy]).
class PregnancyIn extends LearnAudience {
  const PregnancyIn(this.states);

  final Set<Pregnancy> states;
}

class AgeGroupIn extends LearnAudience {
  const AgeGroupIn(this.groups);

  final Set<AgeGroup> groups;
}

/// A reported condition, through the condition switch ([conditionOn]).
class ConditionOn extends LearnAudience {
  const ConditionOn(this.condition);

  final Condition condition;
}

/// A condition the person reported under consent, whether or not an
/// approach is on. Only for support topics (eating problems): self-report,
/// never inferred.
class ConditionReported extends LearnAudience {
  const ConditionReported(this.condition);

  final Condition condition;
}

/// The person answered "yes" to "Have you ever had an eating disorder?".
/// Never a positive screen and never "rather not say" (0003 part 4.1).
class SaidEatingDisorderHistory extends LearnAudience {
  const SaidEatingDisorderHistory();
}

class AnyOf extends LearnAudience {
  const AnyOf(this.audiences);

  final List<LearnAudience> audiences;
}

/// The conditions 0015 decision 1 gives an approach. Their topics wait for
/// the approach to be active, as the approach waits for its safety rules.
const approachConditions = <Condition>{
  Condition.adhd,
  Condition.depression,
  Condition.anxiety,
  Condition.bipolarDisorder,
  Condition.alcohol,
  Condition.bingeEating,
  Condition.autism,
  Condition.quittingSmoking,
  Condition.insomnia,
  Condition.chronicPainOrMeCfs,
  Condition.memoryProblems,
};

/// One Learn topic: a plain summary in both languages, its evidence
/// strength, and links to the full studies.
class LearnTopic {
  const LearnTopic({
    required this.id,
    required this.kind,
    required this.title,
    required this.keyMessage,
    required this.summary,
    required this.grade,
    required this.evidenceNote,
    required this.links,
    required this.forYou,
    required this.safetyNotes,
    this.figures,
    this.condition,
    this.restrictionAdjacent = false,
    this.weightTopic = false,
    this.adultsOnly = false,
    this.hiddenWhilePaused = false,
    this.quietUnderEatingAnswers = false,
    this.yieldsTo,
    this.hiddenUnderZeroAlcohol = false,
  });

  final String id;
  final LearnKind kind;
  final Bilingual title;

  /// One or two sentences shown first (research/learn/02 P2), no numbers.
  final Bilingual keyMessage;

  /// 150–300 words, plain language, evidence strength in words, no
  /// nutrient, calorie, weight or serving numbers.
  final Bilingual summary;

  /// Numbers, when the topic has any. Shown only when [LearnShelf.showFigures].
  final Bilingual? figures;

  /// How strong the evidence behind the summary is (research/behaviour grades).
  final Grade grade;

  /// For reviewers: what the grade rests on.
  final String evidenceNote;
  final List<LearnLink> links;

  /// Who sees it "for you".
  final LearnAudience forYou;

  /// For [LearnKind.condition]: the condition whose switch it follows.
  final Condition? condition;

  /// About eating less of something (sugar, fast food, salt): hidden during
  /// a safety pause or 4.4 check-in, and hidden entirely while an eating
  /// answer locks numbers (research/learn/01 L9; a tightening of 0003 part 4).
  final bool restrictionAdjacent;

  /// About losing weight: only for someone who chose that goal and whom no
  /// 0003 rule blocks from a deficit; never browsable.
  final bool weightTopic;

  /// Only for adults: hidden for 16–17-year-olds and when the age is unknown
  /// (alcohol; 0003 part 5).
  final bool adultsOnly;

  /// Hidden during a safety pause or 4.4 check-in, though not about eating
  /// less (fasting: 0003 part 4.4 counts fasting beyond the stated pattern
  /// as a check-in trigger).
  final bool hiddenWhilePaused;

  /// Not picked "for you" while an eating answer locks numbers; still in the
  /// library (fasting).
  final bool quietUnderEatingAnswers;

  /// Says that drinking less is a valid goal (alcohol-less): hidden whenever
  /// Nouri advises no alcohol at all ([zeroAlcoholFor]: pregnancy,
  /// breastfeeding, under 18, liver disease; 0003 part 5), when trying to
  /// conceive, and when the age is unknown.
  final bool hiddenUnderZeroAlcohol;

  /// A more specific topic that replaces this one in "for you" when it is
  /// shown (sleep yields to insomnia).
  final String? yieldsTo;

  /// For the app and reviewers: what must not be shown, and the rule.
  final List<String> safetyNotes;

  bool get browsable => kind != LearnKind.condition && !weightTopic;
}

/// What the app knows that changes Learn.
class LearnContext {
  const LearnContext({
    required this.profile,
    required this.gates,
    this.activeApproaches = const {},
    this.numbersOn = false,
    this.safetyPause = false,
    this.checkInOpen = false,
    this.deficitPaused = false,
  });

  final Profile profile;
  final SafetyGates gates;

  /// The conditions whose approach is active (Adaptation.resolve).
  final Set<Condition> activeApproaches;

  /// The person's own numbers setting (0002 #3).
  final bool numbersOn;

  /// The level-2 mental-health pause (0003 part 2.1; SafetyPause).
  final bool safetyPause;

  /// The 0003 part 4.4 alert fired and its check-in is not resolved.
  final bool checkInOpen;

  /// An active approach pauses a deficit (Adaptation's DeficitPause, for
  /// example the 3 months after quitting smoking).
  final bool deficitPaused;

  bool get paused => safetyPause || checkInOpen;
}

/// What Learn shows.
class LearnShelf {
  const LearnShelf({required this.forYou, required this.library, required this.showFigures, required this.linkAccess});

  /// Topics picked from the person's own answers.
  final List<LearnTopic> forYou;

  /// Everything the person may browse.
  final List<LearnTopic> library;

  /// Whether [LearnTopic.figures] may be shown.
  final bool showFigures;

  /// How links may be opened.
  final LinkAccess linkAccess;

  /// Whether [topic] is on either shelf.
  bool shows(LearnTopic topic) => forYou.contains(topic) || library.contains(topic);
}

/// The condition switch, as for approaches (0015 decision 2; adaptation.dart):
/// reported, under consent, and active when 0015 gives it an approach.
bool conditionOn(Condition condition, LearnContext context) {
  final profile = context.profile;
  if (!profile.consent.conditionsAndMedicines || !profile.conditions.contains(condition)) return false;
  return !approachConditions.contains(condition) || context.activeApproaches.contains(condition);
}

/// Whether [audience] matches the person's own answers.
bool audienceMatches(LearnAudience audience, LearnContext context) {
  final p = context.profile;
  return switch (audience) {
    Everyone() => true,
    NotPickedYet() => false,
    GoalIn(:final goals) => p.goals.any(goals.contains),
    WhyIn(:final whys) => p.whys.any(whys.contains),
    ActivityIn(:final levels) => levels.contains(p.activity),
    Trains() => p.trains ?? false,
    EatingPatternIn(:final patterns) => patterns.contains(p.eatingPattern),
    FastingIn(:final kinds) => kinds.contains(p.fasting),
    PregnancyIn(:final states) => p.asksPregnancy && states.contains(p.pregnancy),
    AgeGroupIn(:final groups) => groups.contains(context.gates.ageGroup),
    ConditionOn(:final condition) => conditionOn(condition, context),
    ConditionReported(:final condition) => p.consent.conditionsAndMedicines && p.conditions.contains(condition),
    SaidEatingDisorderHistory() => p.eatingScreen?.history == EatingDisorderHistory.yes,
    AnyOf(:final audiences) => audiences.any((a) => audienceMatches(a, context)),
  };
}

/// Whether [topic] may be shown at all.
bool _visible(LearnTopic topic, LearnContext context) {
  if (topic.kind == LearnKind.condition) {
    final condition = topic.condition;
    if (condition == null || !conditionOn(condition, context)) return false;
  }
  if (context.paused && (topic.restrictionAdjacent || topic.weightTopic || topic.hiddenWhilePaused)) return false;
  if (topic.adultsOnly && context.gates.ageGroup != AgeGroup.adult && context.gates.ageGroup != AgeGroup.older) {
    return false;
  }
  // An eating answer (0003 part 4.1) hides "eat less of" topics entirely:
  // they talk about cutting down, and some mention body weight.
  if (topic.restrictionAdjacent && context.gates.numbersLocks.contains(NumbersLock.eatingAnswers)) return false;
  if (topic.hiddenUnderZeroAlcohol &&
      (zeroAlcoholFor(context.profile, context.gates) != null ||
          context.gates.ageGroup == null ||
          (context.profile.asksPregnancy && context.profile.pregnancy == Pregnancy.tryingToConceive))) {
    return false;
  }
  if (topic.weightTopic) {
    return context.profile.goals.contains(Goal.loseWeight) &&
        context.gates.deficitBlocks.isEmpty &&
        !context.deficitPaused;
  }
  return true;
}

/// The Learn shelf for [context], from [topics] (the app passes
/// `learnTopics`). Under-16s get nothing: Nouri is not for them.
LearnShelf learnShelf(LearnContext context, List<LearnTopic> topics) {
  final gates = context.gates;
  if (!gates.mayUse) {
    return const LearnShelf(forYou: [], library: [], showFigures: false, linkAccess: LinkAccess.publisherOnly);
  }
  // An unknown age counts as locked: under-18 rules cannot be ruled out.
  final forced = gates.numbersLocks.isNotEmpty || context.paused || gates.ageGroup == null;
  final eatingLock = gates.numbersLocks.contains(NumbersLock.eatingAnswers);
  final visible = [
    for (final t in topics)
      if (_visible(t, context)) t,
  ];
  return LearnShelf(
    forYou: [
      for (final t in visible)
        if (audienceMatches(t.forYou, context) &&
            !(eatingLock && t.quietUnderEatingAnswers) &&
            !visible.any((v) => v.id == t.yieldsTo))
          t,
    ],
    library: [
      for (final t in visible)
        if (t.browsable) t,
    ],
    showFigures: context.numbersOn && !forced,
    linkAccess: forced
        ? LinkAccess.publisherOnly
        : context.numbersOn
        ? LinkAccess.open
        : LinkAccess.behindNumbersNote,
  );
}

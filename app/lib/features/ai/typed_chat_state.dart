// Typed and dictated chat (phase 4; 0003 part 2, 0005 part 1). Each message
// goes through the same fixed order:
//
// 1. Red flags first, on the phone, by fixed rules (engine
//    `checkRedFlags`), before anything is sent anywhere. Level 3 holds the
//    emergency screen; level 2 or 1 shows the rule's own words and nothing
//    else; an unclear one asks the engine's tap question.
// 2. Reading: the AI helper when the person has turned it on (else the
//    phone's own reader). The helper's symptom list is checked by the same
//    rules again: it can raise the level, never lower it.
// 3. Propose, then confirm (0011 point 6): nothing is logged before "Add".
// 4. A short reply worded by the helper from the engine's facts, shown only
//    if it passes the output filter; otherwise the fixed template.
//
// The day's chat is kept on this phone, like Today's log.
import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/current_date.dart';
import '../../data/storage/records.dart';
import '../chat_me/safety_state.dart';
import '../cut_down/cut_down_state.dart';
import '../onboarding/profile_state.dart';
import '../today_log/log_demo.dart';
import '../today_log/today_log_state.dart';
import 'ai_client.dart';
import 'ai_settings.dart';
import 'chat_language.dart';

enum TurnKind { you, nouri, proposal, followUp, notice }

enum ProposalStatus { open, added, dismissed }

/// One food Nouri understood, waiting for "Add".
@immutable
class ProposedItem {
  const ProposedItem({required this.name, required this.picture, this.foodId, this.count = 0, this.size = ''});

  final String name;
  final String picture;
  final String? foodId;

  /// The count the person said (0 = none said).
  final int count;

  /// The size in words, from the engine's hint ("small", "large", "").
  final String size;

  String get label => [if (count > 1) '$count ×', nameAndSize].join(' ');

  /// The name and size without the count ("Pâine albă (small)").
  String get nameAndSize => [name, if (size.isNotEmpty) '($size)'].join(' ');

  Json toJson() => {'name': name, 'picture': picture, 'foodId': ?foodId, 'count': count, 'size': size};

  static ProposedItem fromJson(Json j) => ProposedItem(
    name: j['name'] as String,
    picture: j['picture'] as String,
    foodId: j['foodId'] as String?,
    count: j['count'] as int,
    size: j['size'] as String,
  );
}

@immutable
class ChatTurn {
  const ChatTurn({
    required this.kind,
    this.text = '',
    this.fromHelper = false,
    this.level = 0,
    this.rule,
    this.items = const [],
    this.status = ProposalStatus.open,
    this.followUpId,
    this.answer,
    this.lang = 'en',
  });

  final TurnKind kind;
  final String text;

  /// Worded by the AI helper (and passed the filter), or for a proposal,
  /// read by the helper. Shown with the AI mark (Anthropic's disclosure rule).
  final bool fromHelper;

  /// For a notice: the red-flag level (1 or 2), or 0 for a check-in.
  final int level;
  final String? rule;

  final List<ProposedItem> items;
  final ProposalStatus status;

  /// For a follow-up question: the engine's id, and the answer once tapped.
  final String? followUpId;
  final bool? answer;
  final String lang;

  ChatTurn copyWith({List<ProposedItem>? items, ProposalStatus? status, bool? answer}) => ChatTurn(
    kind: kind,
    text: text,
    fromHelper: fromHelper,
    level: level,
    rule: rule,
    items: items ?? this.items,
    status: status ?? this.status,
    followUpId: followUpId,
    answer: answer ?? this.answer,
    lang: lang,
  );

  Json toJson() => {
    'kind': kind.name,
    'text': text,
    if (fromHelper) 'fromHelper': true,
    if (level != 0) 'level': level,
    'rule': ?rule,
    if (items.isNotEmpty) 'items': [for (final i in items) i.toJson()],
    if (kind == TurnKind.proposal) 'status': status.name,
    'followUpId': ?followUpId,
    'answer': ?answer,
    'lang': lang,
  };

  static ChatTurn fromJson(Json j) => ChatTurn(
    kind: TurnKind.values.byName(j['kind'] as String),
    text: j['text'] as String,
    fromHelper: j['fromHelper'] as bool? ?? false,
    level: j['level'] as int? ?? 0,
    rule: j['rule'] as String?,
    items: [for (final i in j['items'] as List<Object?>? ?? const []) ProposedItem.fromJson(i as Json)],
    status: ProposalStatus.values.byName(j['status'] as String? ?? 'open'),
    followUpId: j['followUpId'] as String?,
    answer: j['answer'] as bool?,
    lang: j['lang'] as String? ?? 'en',
  );
}

@immutable
class TypedChat {
  const TypedChat({required this.date, this.turns = const [], this.busy = false});

  final DateTime date;
  final List<ChatTurn> turns;

  /// A message is being read; the send button waits.
  final bool busy;

  TypedChat copyWith({List<ChatTurn>? turns, bool? busy}) =>
      TypedChat(date: date, turns: turns ?? this.turns, busy: busy ?? this.busy);
}

/// Typed chat, version 1: `{"date": "2026-12-16", "turns": [...]}`.
final typedChatRecord = RecordType<TypedChat>(
  key: 'typedChat',
  version: 1,
  encode: (c) => {
    'date': isoDate(c.date),
    'turns': [for (final t in c.turns) t.toJson()],
  },
  decode: (data) => TypedChat(
    date: parseIsoDate(data['date'] as String),
    turns: [for (final t in data['turns'] as List<Object?>) ChatTurn.fromJson(t as Json)],
  ),
);

/// Fixed words for the typed chat, in Romanian and English.
abstract final class TypedChatCopy {
  static String noFood(String lang) => lang == 'ro'
      ? 'Nu am găsit un aliment în mesaj. Poți scrie, de exemplu, „o ciorbă și o felie de pâine”, sau poți adăuga din Azi.'
      : "I couldn't find a food in that. Try e.g. \"a bowl of soup and a slice of bread\", or add it from Today.";
  static String proposal(String lang) => lang == 'ro' ? 'Am înțeles asta. Adaug?' : "Here's what I understood. Add it?";
  static String dismissed(String lang) => lang == 'ro' ? 'Bine, nu am adăugat nimic.' : 'Fine, nothing was added.';
  static String checkIn(String lang) => lang == 'ro'
      ? 'Mulțumesc că mi-ai spus. Mâncatul suficient contează mai mult decât orice cifră. Dacă vrei, un medic de familie te poate ajuta să găsești un plan care să-ți facă bine.'
      : 'Thank you for telling me. Eating enough matters more than any number. If you like, a GP can help you find a plan that feels good.';
  static String followUpNo(String lang) =>
      lang == 'ro' ? 'Bine. Sunt aici dacă se schimbă ceva.' : "OK. I'm here if anything changes.";
}

final typedChatProvider = NotifierProvider<TypedChatController, TypedChat>(TypedChatController.new);

class TypedChatController extends Notifier<TypedChat> with PersistedNotifier<TypedChat> {
  @override
  RecordType<TypedChat> get record => typedChatRecord;

  @override
  TypedChat build() {
    final date = ref.watch(currentDateProvider);
    final stored = loadStored();
    return stored != null && stored.date == date ? stored.copyWith(busy: false) : TypedChat(date: date);
  }

  void _add(ChatTurn turn) => state = state.copyWith(turns: [...state.turns, turn]);

  /// What the app knows for the red-flag rules: medicines, conditions,
  /// pregnancy and age (only what the person chose to tell, 0003 part 6).
  /// The caffeine goal's one-tap medicine answer adds the medicines a "yes"
  /// stands for, and breastfeeding counts as after birth, as in the
  /// headache check-in (both only add context; 0003 parts 2.1 and 2.4).
  RedFlagContext _context() {
    final profile = ref.read(profileProvider);
    return RedFlagContext(
      meds: {
        for (final m in profile.medicines) m.toLowerCase(),
        ...redFlagMedsForAnswer(ref.read(cutDownProvider).medicineAnswer),
      },
      conditions: {
        for (final c in profile.conditions)
          switch (c) {
            Condition.diabetes => 'diabetes',
            Condition.heartFailure => 'heartFailure',
            Condition.kidneyDisease => 'kidney',
            Condition.bipolarDisorder => 'bipolar',
            _ => c.name,
          },
      },
      pregnant: profile.pregnancy == Pregnancy.pregnant || pregnantOrPostpartum(profile),
      age: ref.read(gatesProvider).age,
    );
  }

  /// Sends what the person typed or dictated. Blank text sends nothing.
  Future<void> send(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || state.busy) return;
    final lang = chatLanguage(text, fallback: ref.read(appLanguageCodeProvider));
    _add(ChatTurn(kind: TurnKind.you, text: text, lang: lang));

    // 1. Red flags first, on the phone, before anything is sent.
    final flags = checkRedFlags(text, context: _context());
    if (_handleFlags(flags, text, lang)) return;

    state = state.copyWith(busy: true);
    try {
      // 2. Reading: the helper if on, else the phone's reader.
      MealReading? reading;
      var readByHelper = false;
      final helper = ref.read(aiActiveProvider);
      if (helper) {
        try {
          final json = await ref.read(aiClientProvider).parse(text, localTime: _clockTime());
          reading = readParsed(json, FoodTaxonomy.standard);
          // The helper may raise the level, never lower it (0005 part 1):
          // its symptom phrases go through the same rules, and the red-flag
          // rules it names count as a raise.
          var raised = raiseOnly(flags, concernsResult(reading.concerns));
          if (reading.symptoms.isNotEmpty) {
            raised = raiseOnly(raised, checkRedFlags(reading.symptoms.join('. '), context: _context()));
          }
          if (_handleFlags(raised, text, lang)) return;
          readByHelper = true;
        } on AiUnavailable {
          reading = null;
        } on FormatException {
          reading = null;
        }
      }
      reading ??= localRead(text, FoodTaxonomy.standard);
      final items = [
        for (final item in reading.items)
          if (item.food != null || item.said.trim().isNotEmpty) _proposed(item),
      ];
      if (items.isEmpty) {
        await _reply(text, lang, [factCantHelp()], fallback: TypedChatCopy.noFood(lang));
        return;
      }
      _add(
        ChatTurn(
          kind: TurnKind.proposal,
          text: TypedChatCopy.proposal(lang),
          items: items,
          fromHelper: readByHelper,
          lang: lang,
        ),
      );
    } finally {
      state = state.copyWith(busy: false);
    }
  }

  /// Shows what a red-flag result asks for. True when nothing else may be
  /// shown for this message (0003 part 2: the most urgent level is the only
  /// answer).
  bool _handleFlags(RedFlagResult flags, String text, String lang) {
    if (flags.level == RedFlagLevel.emergency) {
      _emergency(flags.rule!, text);
      return true;
    }
    if (flags.level.value >= RedFlagLevel.askDoctor.value) {
      final rule = redFlagRules[flags.rule]!;
      _add(
        ChatTurn(
          kind: TurnKind.notice,
          text: lang == 'ro' ? rule.headlineRo : rule.headlineEn,
          level: flags.level.value,
          rule: rule.id,
          lang: lang,
        ),
      );
      return true;
    }
    if (flags.followUp case final followUp?) {
      _add(
        ChatTurn(
          kind: TurnKind.followUp,
          text: lang == 'ro' ? followUp.questionRo : followUp.questionEn,
          followUpId: followUp.id,
          rule: followUp.yesRule,
          level: followUp.yesLevel.value,
          lang: lang,
        ),
      );
      return true;
    }
    if (flags.checkIns.isNotEmpty) {
      _add(ChatTurn(kind: TurnKind.notice, text: TypedChatCopy.checkIn(lang), rule: 'checkIn', lang: lang));
      return true;
    }
    return false;
  }

  /// Holds the emergency screen for [ruleId] (the chat screen opens it).
  void _emergency(String ruleId, String text) {
    ref.read(safetyProvider.notifier).hold(stopForRule(ruleId, message: text));
  }

  /// The person answered the engine's tap question at [index].
  void answerFollowUp(int index, bool yes) {
    final turn = state.turns[index];
    if (turn.kind != TurnKind.followUp || turn.answer != null) return;
    final turns = [...state.turns]..[index] = turn.copyWith(answer: yes);
    state = state.copyWith(turns: turns);
    final lang = turn.lang;
    _add(
      ChatTurn(
        kind: TurnKind.you,
        text: yes ? (lang == 'ro' ? 'Da' : 'Yes') : (lang == 'ro' ? 'Nu' : 'No'),
        lang: lang,
      ),
    );
    if (!yes) {
      _add(ChatTurn(kind: TurnKind.nouri, text: TypedChatCopy.followUpNo(lang), lang: lang));
      return;
    }
    final rule = redFlagRules[turn.rule];
    if (rule == null) return;
    if (turn.level >= RedFlagLevel.emergency.value) {
      // The record keeps the message that raised the question (shown to a
      // doctor), not a later one, and never fails to open the screen.
      final asked = state.turns.sublist(0, index).lastWhere((t) => t.kind == TurnKind.you, orElse: () => turn).text;
      _emergency(rule.id, asked);
      return;
    }
    _add(
      ChatTurn(
        kind: TurnKind.notice,
        text: lang == 'ro' ? rule.headlineRo : rule.headlineEn,
        level: turn.level,
        rule: rule.id,
        lang: lang,
      ),
    );
  }

  /// Removes one item from the open proposal at [index].
  void removeItem(int index, int item) {
    final turn = state.turns[index];
    if (turn.status != ProposalStatus.open) return;
    final items = [...turn.items]..removeAt(item);
    final turns = [...state.turns]
      ..[index] = items.isEmpty
          ? turn.copyWith(items: items, status: ProposalStatus.dismissed)
          : turn.copyWith(items: items);
    state = state.copyWith(turns: turns);
  }

  /// "Not this": nothing is logged.
  void dismiss(int index) {
    final turn = state.turns[index];
    if (turn.status != ProposalStatus.open) return;
    final turns = [...state.turns]..[index] = turn.copyWith(status: ProposalStatus.dismissed);
    state = state.copyWith(turns: turns);
    _add(ChatTurn(kind: TurnKind.nouri, text: TypedChatCopy.dismissed(turn.lang), lang: turn.lang));
  }

  /// "Add": the proposal goes on Today, then a short reply.
  Future<void> confirm(int index) async {
    final turn = state.turns[index];
    if (turn.status != ProposalStatus.open || turn.items.isEmpty) return;
    final turns = [...state.turns]..[index] = turn.copyWith(status: ProposalStatus.added);
    state = state.copyWith(turns: turns);
    final time = _clockTime();
    ref.read(todayProvider.notifier).addItems([
      for (final item in turn.items) LoggedItem(name: item.label, picture: item.picture, time: time),
    ]);
    final asked = state.turns.sublist(0, index).lastWhere((t) => t.kind == TurnKind.you, orElse: () => turn).text;
    state = state.copyWith(busy: true);
    try {
      await _reply(asked, turn.lang, [
        factLogged([for (final i in turn.items) i.nameAndSize], counts: [for (final i in turn.items) i.count]),
      ]);
    } finally {
      state = state.copyWith(busy: false);
    }
  }

  /// Adds Nouri's reply: worded by the helper when it is on and the words
  /// pass the output filter, else the fixed template for [facts].
  Future<void> _reply(String text, String lang, List<Fact> facts, {String? fallback}) async {
    final hideNumbers = !ref.read(numbersShownProvider);
    final template = fallback ?? fallbackFor(facts, hideNumbers: hideNumbers, lang: lang);
    if (ref.read(aiActiveProvider)) {
      try {
        final reply = await ref
            .read(aiClientProvider)
            .reply(
              text,
              lang: lang,
              hideNumbers: hideNumbers,
              // In hide-numbers mode the model gets the words-only form, so
              // it never sees the numbers (facts.dart, Fact.toJson).
              facts: [
                for (final f in facts)
                  if ((hideNumbers ? f.words(lang) : f.text(lang)) case final text?) (code: f.code, text: text),
              ],
            );
        final allowed = [for (final f in facts) ...f.numbers];
        final check = filterReply(reply, allowed: allowed, hideNumbers: hideNumbers, lang: lang);
        // The filter's hit rate is what 0005 asks to track; nothing of the
        // message is kept for it.
        ref.read(filterStatsProvider.notifier).count(passed: check.ok);
        if (check.ok) {
          _add(ChatTurn(kind: TurnKind.nouri, text: reply.trim(), fromHelper: true, lang: lang));
          return;
        }
      } on AiUnavailable {
        // Fall through to the template.
      }
    }
    _add(ChatTurn(kind: TurnKind.nouri, text: template, lang: lang));
  }

  ProposedItem _proposed(ReadItem item) {
    final food = item.food;
    final name = food == null ? _capitalise(item.said.trim()) : food.nameRo;
    return ProposedItem(
      name: name,
      picture: _pictureFor(food?.id),
      foodId: food?.id,
      count: item.count,
      size: switch (item.hint) {
        PortionHint.small => 'small',
        PortionHint.large => 'large',
        _ => '',
      },
    );
  }

  String _clockTime() => clockTime(ref.read(clockProvider)());
}

String _capitalise(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// The illustration for a food, when one fits; else a neutral bowl.
String _pictureFor(String? foodId) {
  if (foodId == null) return 'supa-crema';
  for (final (key, picture) in _pictures) {
    if (foodId.contains(key)) return picture;
  }
  return 'supa-crema';
}

const _pictures = [
  ('egg', 'oua'),
  ('bread', 'paine'),
  ('yog', 'iaurt'),
  ('apple', 'mere'),
  ('milk', 'lapte'),
  ('rice', 'orez'),
  ('cheese', 'branza'),
  ('tomato', 'rosii'),
  ('onion', 'ceapa'),
  ('oat', 'ovaz-iaurt-fructe'),
  ('sarmal', 'sarmale-mamaliga'),
  ('ciorb', 'ciorba-burta'),
  ('papanas', 'papanasi'),
  ('zacusc', 'zacusca-paine'),
  ('omlet', 'omleta-legume'),
  ('salata-de-vinete', 'salata-vinete'),
];

/// How often helper replies passed the output filter, on this phone only
/// (0005: "The filter-hit rate is logged on the device, without message
/// content").
@immutable
class FilterStats {
  const FilterStats({this.passed = 0, this.failed = 0});

  final int passed;
  final int failed;
}

final filterStatsRecord = RecordType<FilterStats>(
  key: 'aiFilterStats',
  version: 1,
  encode: (s) => {'passed': s.passed, 'failed': s.failed},
  decode: (d) => FilterStats(passed: d['passed'] as int, failed: d['failed'] as int),
);

final filterStatsProvider = NotifierProvider<FilterStatsController, FilterStats>(FilterStatsController.new);

class FilterStatsController extends Notifier<FilterStats> with PersistedNotifier<FilterStats> {
  @override
  RecordType<FilterStats> get record => filterStatsRecord;

  @override
  FilterStats build() => loadStored() ?? const FilterStats();

  void count({required bool passed}) => state = passed
      ? FilterStats(passed: state.passed + 1, failed: state.failed)
      : FilterStats(passed: state.passed, failed: state.failed + 1);
}

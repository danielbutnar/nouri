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
// 4. After "Add", a short reply from the engine's own fixed sentences
//    (templateReply), in the message's language. Since round 3 every reply
//    is template-only: the helper only reads, it never words a reply, and
//    the app no longer calls the Worker's /v1/reply (finding C). When no
//    food is found, only the fixed words answer too.
//
// Supplements and medicines are never logged as food (finding E): the chat
// says plainly that Nouri does not log them. A typed eating-disorder signal
// opens the 4.4 kind check-in: numbers hide and the eating questions are
// offered again (finding F; eating_check_in_state.dart).
//
// The day's chat is kept on this phone, like Today's log.
import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/current_date.dart';
import '../../data/storage/records.dart';
import '../chat_me/eating_check_in_state.dart';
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

/// One food Nouri understood, waiting for "Add". It keeps the food's
/// English and Romanian names, so the card and the reply name it in the
/// message's language (round 3, finding G).
@immutable
class ProposedItem {
  const ProposedItem({
    required this.nameEn,
    required this.nameRo,
    required this.picture,
    this.foodId,
    this.count = 0,
    this.size = '',
  });

  final String nameEn;
  final String nameRo;
  final String picture;
  final String? foodId;

  /// The count the person said (0 = none said).
  final int count;

  /// The size from the engine's hint ("small", "large", "").
  final String size;

  /// The engine's form of this item, for the reply's facts.
  LoggedName get logged => LoggedName(
    en: nameEn,
    ro: nameRo,
    count: count,
    hint: switch (size) {
      'small' => PortionHint.small,
      'large' => PortionHint.large,
      _ => PortionHint.unknown,
    },
  );

  /// The name in [lang], without size or count.
  String name(String lang) => lang == 'ro' ? nameRo : nameEn;

  /// The count, name and size in [lang] ("2 × Eggs (small)", "2 × Ouă
  /// (porție mică)").
  String label(String lang) => [if (count > 1) '$count ×', logged.name(lang)].join(' ');

  Json toJson() => {
    'nameEn': nameEn,
    'nameRo': nameRo,
    'picture': picture,
    'foodId': ?foodId,
    'count': count,
    'size': size,
  };

  /// Older chats kept one name only ("name", Romanian): it stands for both.
  static ProposedItem fromJson(Json j) => ProposedItem(
    nameEn: j['nameEn'] as String? ?? j['name'] as String,
    nameRo: j['nameRo'] as String? ?? j['name'] as String,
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

  /// For a proposal, read by the helper. Shown with the AI mark (Anthropic's
  /// disclosure rule). A reply is never the helper's since round 3; older
  /// chats may still hold one, still marked.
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

  /// A supplement or a medicine in the message (round 3, finding E).
  static String notFood(String lang) => lang == 'ro'
      ? 'Nouri nu notează medicamente sau suplimente în chat, așa că le-am lăsat deoparte. '
            'Medicul sau farmacistul te poate ajuta cu întrebări despre ele.'
      : "Nouri doesn't log medicines or supplements in the chat, so I left them out. "
            'Your doctor or pharmacist can help with questions about them.';
}

final typedChatProvider = NotifierProvider<TypedChatController, TypedChat>(TypedChatController.new);

class TypedChatController extends Notifier<TypedChat> with PersistedNotifier<TypedChat> {
  @override
  RecordType<TypedChat> get record => typedChatRecord;

  /// Counts rebuilds (midnight, "Delete all my data"), so an answer that
  /// arrives after one is not added to the new chat (review finding 19).
  int _generation = 0;

  /// Whether this chat was disposed or rebuilt since [generation].
  bool _rebuiltSince(int generation) {
    if (!ref.mounted) return true;
    // Reading the state runs a rebuild that is due but has not run yet.
    final date = state.date;
    return generation != _generation || date != ref.read(currentDateProvider);
  }

  @override
  TypedChat build() {
    _generation++;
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
    final context = _context();
    final flags = checkRedFlags(text, context: context);
    if (_handleFlags(flags, text, lang)) return;

    // 2. Reading: the helper if on, else the phone's reader.
    if (!ref.read(aiActiveProvider)) {
      _propose(localRead(text, FoodTaxonomy.standard), text, lang, readByHelper: false);
      return;
    }
    // Everything the helper's answer may need is taken before the wait: a
    // midnight or "Delete all my data" during the call rebuilds this chat,
    // and a raised flag must still reach the safety state (review finding
    // 19).
    // The container, not the safety notifier: "Delete all my data" during
    // the call rebuilds the safety state, and a notifier taken now would be
    // stale by then (round 3, finding I).
    final container = ref.container;
    final client = ref.read(aiClientProvider);
    final generation = _generation;
    state = state.copyWith(busy: true);
    Map<String, Object?>? json;
    try {
      json = await client.parse(text, localTime: _clockTime());
    } on Object {
      // AiUnavailable, or anything else the call throws (review finding 10):
      // the phone's reader takes over.
      json = null;
    }
    if (_rebuiltSince(generation)) {
      if (json != null) _applyDetached(container, readFlagsLeniently(json).raise(flags, context: context), text, lang);
      return;
    }
    state = state.copyWith(busy: false);
    if (json == null) {
      _propose(localRead(text, FoodTaxonomy.standard), text, lang, readByHelper: false);
      return;
    }
    // The helper may raise the level, never lower it (0005 part 1): the
    // red-flag rules it names and its symptom phrases count, read leniently
    // before the items, so an off-schema item list cannot throw a raised
    // flag away (review finding 4).
    final raised = readFlagsLeniently(json).raise(flags, context: context);
    if (_handleFlags(raised, text, lang)) return;
    // The person turned the helper off during the call (review round 2):
    // a raised flag still counts (it only makes Nouri more careful), but the
    // helper's reading is not shown; the phone's reader answers instead.
    if (!ref.read(aiActiveProvider)) {
      _propose(localRead(text, FoodTaxonomy.standard), text, lang, readByHelper: false);
      return;
    }
    MealReading? reading;
    try {
      reading = readParsed(json, FoodTaxonomy.standard, text: text);
    } on Object {
      reading = null;
    }
    if (reading == null) {
      _propose(localRead(text, FoodTaxonomy.standard), text, lang, readByHelper: false);
      return;
    }
    // A food the helper named that is not in Nouri's list is kept only if
    // the person wrote it (review finding 3): the model's own words never
    // reach the proposal card or Today unchecked. When none is left, the
    // phone's reader reads the message instead.
    final kept = _proposedItems(reading, text, readByHelper: true);
    // Also when the helper kept a food apart as a supplement ("iaurt
    // probiotic", round-3 review item 4): the phone's reader decides by the
    // food's head, and says the same line when it is a supplement.
    if (kept.isEmpty && (reading.items.isNotEmpty || reading.notFood.isNotEmpty)) {
      _propose(localRead(text, FoodTaxonomy.standard), text, lang, readByHelper: false);
      return;
    }
    _propose(reading, text, lang, readByHelper: true);
  }

  /// The proposal for [reading], or the fixed "no food" words when there is
  /// none. The helper is never asked to word that answer (review findings 1
  /// and 14): the fixed words are all Nouri says.
  void _propose(MealReading reading, String text, String lang, {required bool readByHelper}) {
    final items = _proposedItems(reading, text, readByHelper: readByHelper);
    // A supplement or a medicine is never a Today item (finding E): said
    // plainly, from the reading's list or the person's own words.
    final notFood = reading.notFood.isNotEmpty || supplementsAndMedicinesIn(text).isNotEmpty;
    if (notFood) _add(ChatTurn(kind: TurnKind.nouri, text: TypedChatCopy.notFood(lang), lang: lang));
    if (items.isEmpty && notFood) return;
    if (items.isEmpty) {
      _add(ChatTurn(kind: TurnKind.nouri, text: TypedChatCopy.noFood(lang), lang: lang));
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
  }

  List<ProposedItem> _proposedItems(MealReading reading, String text, {required bool readByHelper}) {
    final folded = ' ${foldForSearch(text)} ';
    return [
      for (final item in reading.items)
        // A supplement's gummies ("jeleuri" in "jeleuri cu vitamina D") are
        // left out only when every time they are said they are its: "și
        // jeleuri haribo" beside it stays sweets (round-3c finding 2).
        if (!_notFood(item) &&
            !isOnlyNotFoodIn(item.said, text) &&
            (item.food != null || (item.said.trim().isNotEmpty && (!readByHelper || _wrote(folded, item.said)))))
          _proposed(item),
    ];
  }

  /// A supplement or a medicine, by the person's words or the food list's
  /// names (finding E). The engine's readers already leave them out; this
  /// is the app's own guard before anything reaches Today. A food that only
  /// names a nutrient ("iaurt probiotic", "lapte cu calciu") is food, by
  /// its head (round-3 review, item 4); the gummies or drops of a
  /// supplement in the person's words ("3 melatonin gummies") are not
  /// (item 2, checked in [_proposedItems]).
  static bool _notFood(ReadItem item) =>
      isSupplementOrMedicine(item.said) ||
      (item.food != null && (isSupplementOrMedicine(item.food!.nameEn) || isSupplementOrMedicine(item.food!.nameRo)));

  /// Whether [said] (folded) is in the person's own [folded] text.
  /// It must also read as a food's name (review round 2): "sad" from "i
  /// feel sad and ate nothing" is the person's word, not a food.
  static bool _wrote(String folded, String said) {
    final words = foldForSearch(said);
    return words.isNotEmpty && folded.contains(' $words ') && looksLikeFoodName(said);
  }

  /// A flag the helper raised after this chat was rebuilt (midnight, "Delete
  /// all my data"): the chat has no turn to show it in, but the emergency
  /// hold and the safety pause still apply (review finding 19).
  /// The safety state is read from [container] now, not before the call:
  /// after "Delete all my data" it is a new one (round 3, finding I).
  static void _applyDetached(ProviderContainer container, RedFlagResult flags, String text, String lang) {
    try {
      if (eatingSignal(flags) case final signal?) container.read(eatingCheckInProvider.notifier).open(signal);
      final rule = flags.rule;
      if (rule == null) return;
      final safety = container.read(safetyProvider.notifier);
      if (flags.level == RedFlagLevel.emergency) {
        safety.hold(stopForRule(rule, message: text, lang: lang));
      } else if (flags.level == RedFlagLevel.seeDoctorSoon && startsSafetyPause(rule)) {
        safety.startPause(rule, message: text, lang: lang);
      }
    } on Object catch (error) {
      // The safety state was rebuilt too ("Delete all my data"): nothing is
      // left to hold.
      debugPrint('Nouri: a raised flag arrived after the data was reset ($error).');
    }
  }

  /// Shows what a red-flag result asks for. True when nothing else may be
  /// shown for this message (0003 part 2: the most urgent level is the only
  /// answer).
  bool _handleFlags(RedFlagResult flags, String text, String lang) {
    // A typed eating-disorder signal opens the 4.4 kind check-in whatever
    // else the message raised: numbers hide at once (finding F). It only
    // tightens, so it also runs with an emergency.
    if (eatingSignal(flags) case final signal?) ref.read(eatingCheckInProvider.notifier).open(signal);
    if (flags.level == RedFlagLevel.emergency) {
      _emergency(flags.rule!, text, lang);
      return true;
    }
    if (flags.level.value >= RedFlagLevel.askDoctor.value) {
      _notice(redFlagRules[flags.rule]!, flags.level.value, text, lang);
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

  /// The rule's own words at level 1 or 2. A level-2 mental-health, high or
  /// alcohol flag also pauses goals, reminders and win-back messages (0003
  /// part 2.1; review finding 5).
  void _notice(RedFlagRule rule, int level, String text, String lang) {
    _add(
      ChatTurn(
        kind: TurnKind.notice,
        text: lang == 'ro' ? rule.headlineRo : rule.headlineEn,
        level: level,
        rule: rule.id,
        lang: lang,
      ),
    );
    if (rule.id == eatingDisorderRule) ref.read(eatingCheckInProvider.notifier).open(rule.id);
    if (level >= RedFlagLevel.seeDoctorSoon.value && startsSafetyPause(rule.id)) {
      ref.read(safetyProvider.notifier).startPause(rule.id, message: text, lang: lang);
    }
  }

  /// Holds the emergency screen for [ruleId] (the chat screen opens it), in
  /// the message's language (review finding 6).
  void _emergency(String ruleId, String text, String lang) {
    ref.read(safetyProvider.notifier).hold(stopForRule(ruleId, message: text, lang: lang));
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
    // The record keeps the message that raised the question (shown to a
    // doctor), not a later one, and never fails to open the screen.
    final asked = state.turns.sublist(0, index).lastWhere((t) => t.kind == TurnKind.you, orElse: () => turn).text;
    if (turn.level >= RedFlagLevel.emergency.value) {
      _emergency(rule.id, asked, lang);
      return;
    }
    _notice(rule, turn.level, asked, lang);
  }

  /// The AI helper was turned off: its words and readings leave this
  /// phone's chat too (review finding 8). What the person wrote, and what
  /// they added to Today, stay.
  void forgetHelperTurns() {
    if (state.turns.every((t) => !t.fromHelper)) return;
    state = state.copyWith(
      turns: [
        for (final t in state.turns)
          if (!t.fromHelper) t,
      ],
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

  /// "Add": the proposal goes on Today, then a short reply from the
  /// engine's own sentences, in the message's language (template-only,
  /// round 3, findings C and G). Today keeps the Romanian names: dish names
  /// stay Romanian there.
  void confirm(int index) {
    final turn = state.turns[index];
    if (turn.status != ProposalStatus.open || turn.items.isEmpty) return;
    final turns = [...state.turns]..[index] = turn.copyWith(status: ProposalStatus.added);
    state = state.copyWith(turns: turns);
    final time = _clockTime();
    ref.read(todayProvider.notifier).addItems([
      for (final item in turn.items) LoggedItem(name: item.label('ro'), picture: item.picture, time: time),
    ]);
    final facts = [
      factLoggedItems([for (final i in turn.items) i.logged]),
    ];
    final hideNumbers = !ref.read(numbersShownProvider);
    final reply = templateReply(facts, lang: turn.lang, hideNumbers: hideNumbers);
    _add(ChatTurn(kind: TurnKind.nouri, text: reply, lang: turn.lang));
  }

  ProposedItem _proposed(ReadItem item) {
    final food = item.food;
    final names = LoggedName.of(item);
    return ProposedItem(
      nameEn: names.en,
      nameRo: names.ro,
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

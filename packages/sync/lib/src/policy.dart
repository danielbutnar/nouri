/// What may be synced, per record key (phase 5 spec, "Consent" and "Device-only keys"; slice S5.5 "Health consent per
/// kind").
///
/// Sync is opt-in (0003 part 6; the 0009 open question answered from the evidence: research area 09 decision rule
/// 16, "keep on device unless the user opts into sync", with its row "Explicit consent per data category", and the
/// storage audit recommend opt-in). The person chooses "Everyday data" and, separately, each [HealthKind] (0003 part 6:
/// "separate switches per kind"). Each record key is one of:
/// - [SyncClass.deviceOnly]: never leaves the device;
/// - [SyncClass.everyday]: synced when everyday sync is on;
/// - [SyncClass.health]: the whole record is health data of one [KeyRule.kind]; synced only when that kind is on;
/// - [SyncClass.everyday] with [KeyRule.healthFields]: the record syncs as everyday data, but each of those top-level
///   fields belongs to a kind and is stripped from what is pushed unless its kind is on; the merge keeps this device's
///   own fields of every kind not sent.
///
/// A key the policy does not know is device-only: nothing is synced until someone classified it, with a reason.
library;

import 'merge.dart';

enum SyncClass { deviceOnly, everyday, health }

/// The kinds of health answers the person switches on one by one (S5.5; 0003 part 6). Closed vocabulary, in display
/// order. Every health field and health record maps to exactly one kind (policy_test.dart). The eating answers travel
/// with conditions and medicines (S5.9 R2): a reported binge-eating disorder and the eating screen must reach a device
/// together, or one device lifts protections another keeps (0003 part 4).
enum HealthKind {
  /// Sex, height, weight, pregnancy.
  body,

  /// Conditions, medicines, the clinician's limits, the approaches chosen, and the eating answers (never a score).
  conditions,

  /// Food preferences and allergies, eating pattern, fasting.
  food,

  /// Day notes and chat.
  notes;

  /// Every kind: what the single "Health answers" switch covered before S5 (the migration maps it here, D6).
  static const Set<HealthKind> all = {body, conditions, food, notes};

  /// The kind named [name], or null for any other text (a value from the server or a stored state).
  static HealthKind? byName(Object? name) {
    for (final k in values) {
      if (k.name == name) return k;
    }
    return null;
  }

  /// [kinds] in display order, as names (what the account document and the `@healthSent` marker hold).
  static List<String> names(Iterable<HealthKind> kinds) => [
    for (final k in values)
      if (kinds.contains(k)) k.name,
  ];

  /// The kinds named in [value] (a list of names); anything else in it is ignored.
  static Set<HealthKind> parse(Object? value) => {
    if (value is List)
      for (final v in value) ?byName(v),
  };
}

/// A top-level field of a pushed record's `data` that says "this device pushed without every health kind, so some
/// health fields are left out, not deleted". A device that merges such a record keeps its own fields of every kind the
/// record did not send instead of reading their absence as a deletion (review of A2: without it, a device that had not
/// yet learned of a health withdrawal deleted the person's health answers on itself). App records never use the `@`
/// prefix (their fields are Dart names), and the engine never writes a marker into a device record. A client from
/// before S5 reads `true` here as "no health fields sent" and keeps all of its own.
const healthOmittedField = '@healthOmitted';

/// Written after [healthOmittedField], as the very last top-level field, by a device that pushes some health kinds of
/// a record but not all four: the names of the kinds whose fields the record carries (S5.5 "Markers"). A record with
/// [healthOmittedField] and no trailing [healthSentField] (a client from before S5, or no kinds) sent no kind.
///
/// Last, not before [healthOmittedField] as the design draft had it (S5a): a client from before S5 does not know this
/// field and merges it into its own record as an ordinary one, then pushes it back followed by its own
/// `"@healthOmitted":true`. Placed before the marker, that copy would read as "these kinds were sent" while the old
/// client had stripped them, and newer devices would take the missing fields for deletions. Only a newer client puts it
/// after the marker, so the position tells the two apart (here and in firebase/firestore.rules).
const healthSentField = '@healthSent';

/// The person's sync choices. All off until they switch sync on after sign-in.
class SyncConsent {
  /// "Everyday data": meals, plan, list, settings, water, habits, and the profile's everyday part.
  final bool everyday;

  /// The health kinds switched on (S5.5). Counts only with [everyday] on ([kinds]).
  final Set<HealthKind> health;

  const SyncConsent({this.everyday = false, this.health = const {}});

  static const off = SyncConsent();

  /// Everyday data and every health kind (what the old single switch on meant).
  static const all = SyncConsent(everyday: true, health: HealthKind.all);

  /// The health kinds that sync: none without everyday data (a kind needs everyday on; switching everyday off clears
  /// every kind).
  Set<HealthKind> get kinds => everyday ? health : const {};

  /// Every health kind is on.
  bool get allHealth => everyday && HealthKind.all.every(health.contains);

  /// Whether [kind] syncs.
  bool has(HealthKind kind) => everyday && health.contains(kind);

  /// The same choice without [removed] kinds.
  SyncConsent without(Set<HealthKind> removed) =>
      SyncConsent(everyday: everyday, health: {...health.where((k) => !removed.contains(k))});

  @override
  bool operator ==(Object other) =>
      other is SyncConsent &&
      other.everyday == everyday &&
      other.health.length == health.length &&
      other.health.containsAll(health);

  @override
  int get hashCode => Object.hash(everyday, Object.hashAllUnordered(health));

  @override
  String toString() => 'SyncConsent(everyday: $everyday, health: ${HealthKind.names(health)})';
}

/// How one record key syncs, and why.
class KeyRule {
  final SyncClass syncClass;

  /// Top-level fields of the record's `data` that are health answers, each with its kind (only for
  /// [SyncClass.everyday]).
  final Map<String, HealthKind> healthFields;

  /// The kind of a [SyncClass.health] record; null otherwise.
  final HealthKind? kind;

  /// Why the key is classified this way (kept next to the rule so a reviewer can check it).
  final String reason;

  /// A top-level field of `data` that names the one day the record holds (an ISO date, `YYYY-MM-DD`). Two copies
  /// of different days are never merged field by field: the later day wins whole and the earlier day is dropped, as
  /// the app itself drops an old day at midnight (review round 1: a dinner logged late on one phone landed on another
  /// phone's next day).
  final String? dayField;

  /// How some top-level fields merge when two devices both changed them: string sets, running totals (review round
  /// 2: shopping ticks and water added on two phones were lost).
  final MergeRules merge;

  const KeyRule.deviceOnly(this.reason)
    : syncClass = SyncClass.deviceOnly,
      healthFields = const {},
      kind = null,
      dayField = null,
      merge = MergeRules.none;
  const KeyRule.everyday(this.reason, {this.healthFields = const {}, this.dayField, this.merge = MergeRules.none})
    : syncClass = SyncClass.everyday,
      kind = null;
  const KeyRule.health(this.reason, {required HealthKind this.kind, this.dayField, this.merge = MergeRules.none})
    : syncClass = SyncClass.health,
      healthFields = const {};

  /// The health kinds this key carries: its own [kind], or its fields' kinds.
  Set<HealthKind> get kinds => {?kind, ...healthFields.values};
}

/// The one list of Nouri's record keys and how each syncs (keys from app/lib/**/…_state.dart `RecordType`s).
/// Tighten freely; loosening a health or device-only key needs the evidence and 0003's boundary.
const Map<String, KeyRule> nouriKeyRules = {
  'safety': KeyRule.deviceOnly(
    'Emergency state: health data, and bound to the device where it happened (phase 5 spec, "Device-only keys").',
  ),
  'dictationHint': KeyRule.deviceOnly('A per-device UI hint (phase 5 spec, "Device-only keys").'),
  'notifications': KeyRule.deviceOnly(
    'Reminders scheduled with this device\'s own notification system and its OS permission answer (phase 7, '
    'reminder_delivery.dart): bound to the device; each device schedules from the synced reminders settings.',
  ),
  'account': KeyRule.deviceOnly('Sign-in interest recorded before accounts existed; about this device only.'),
  'today': KeyRule.everyday('Meals logged today (spec: everyday data, "meals").', dayField: 'date'),
  'plan': KeyRule.everyday('The meal plan (spec: everyday data, "plan").'),
  'shop': KeyRule.everyday(
    'Shopping list choices and ticks (spec: everyday data, "list").',
    merge: MergeRules(sets: {'inBasket', 'ranOut', 'haveIt'}),
  ),
  'settings': KeyRule.everyday(
    'App settings (spec: everyday data, "settings"). Checked field by field for GDPR Art. 9 categories (F1): numbers '
    'on or off, language, form of address, reminders per day, stores, usual bowl and the Garmin switch reveal no '
    'health, belief, origin or sex-life data. "numbers" stays everyday on purpose: when the eating-safety protection '
    '(0003 parts 4 and 5) keeps numbers off, syncing that "off" is what keeps a second device from showing them; '
    'putting it behind a health kind would loosen 0003 on that device.',
  ),
  'foodPreferences': KeyRule.health(
    'Liked and avoided foods with the reason for each avoid (allergy, intolerance, medical advice, religion or ethics) '
    'and the allergen list: health data and religious belief (GDPR Art. 9; the spec itself calls allergies Art. 9 '
    'data for eater cards). Stricter than the spec, which lists "preferences" as everyday data (0003: tighten, never '
    'loosen; review of A2). Kind "food" (S5.5).',
    kind: HealthKind.food,
  ),
  'water': KeyRule.everyday(
    'Water log (spec: everyday data, "water").',
    // Per-day totals: a glass added on each of two phones is two glasses.
    merge: MergeRules(counters: {'days'}),
  ),
  'habit': KeyRule.everyday('The current habit (spec: everyday data, "habits").'),
  'reminders': KeyRule.everyday(
    'Reminder choices and history: the 0012 budget is per person, so devices share it (spec: everyday data).',
  ),
  'eaterCards': KeyRule.deviceOnly(
    'Eater cards (nickname, age band, allergies, foods skipped, fasting) of children and people who do not use Nouri: '
    'Art. 9 data about someone else, kept only on the cook\'s phone; a card reaches the household only when the cook '
    'confirms the person or their parent agreed (phase 5 spec "Eater cards"; 0014 premise correction).',
  ),
  'householdOutbox': KeyRule.deviceOnly(
    'Changes to the household\'s shared list made on this device without a connection (F3): this device\'s queue '
    'for the household\'s own server copy, bound to one account and household; another device replaying it would '
    'send stale ticks and shares again.',
  ),
  'pendingInvite': KeyRule.deviceOnly(
    'A household invite code opened on this device before setup or sign-in was done (F3): a secret for one '
    'household, meant for the person on this device; it is forgotten once used or set aside.',
  ),
  'setupRestore': KeyRule.deviceOnly(
    'Where this device is in a setup that signed in at its start (S5b, spec S5.3): it describes this device\'s setup '
    'and names an account, and it is deleted when setup ends here, so it never leaves the device.',
  ),
  'household': KeyRule.everyday('Pot shares and plan visibility per member: food logistics, no health answers.'),
  'profile': KeyRule.everyday(
    'Name, place, goals and consent sync as everyday data; each health answer stays on the device unless its kind is '
    'switched on (spec: "profile body and conditions fields"; S5.5 maps each field to one kind). Pregnancy, the eating screen and '
    'fasting are added to the body and conditions fields: pregnancy and screening are health data, fasting can '
    'reveal religious belief (GDPR Art. 9), so they are treated the stricter way (0003: tighten, never loosen). '
    'F1 (review of A3) adds sex, referenceSex and eatingPattern: a sex of "other" and the reference sex chosen with '
    'it can reveal gender identity or an intersex condition (health data; sex life and orientation are Art. 9 '
    'too), and a vegetarian or vegan pattern can reveal a religious or philosophical belief (Art. 9). Checked and '
    'kept everyday, field by field: name, birth date, country and city (identity and place, not an Art. 9 '
    'category), the two consent flags (which answers the person agreed to give, not the answers), goals and whys '
    '(what the person wants from Nouri, not a health state), activity and trains (how active, a lifestyle answer '
    'the energy estimate uses, not a diagnosis), completedOn (a date). eatingAnswered (review round 1) says only '
    'that the eating questions were answered on some device, never how: without it a device that does not hold '
    'the screen read its absence as "not screened" and lifted the reminder cap, and a fresh answer there could '
    'unlock numbers the other device keeps off (0003 parts 4 and 5: tightened, never loosened).',
    // Lists of distinct answers merge as sets (review round 3): one phone unticking a condition while another ticks
    // binge eating keeps both changes, instead of one phone's whole list winning and silently dropping a reported
    // eating disorder (and with it the numbers lock, deficit block and GP note of 0003 parts 4 and 6) without the
    // on-device ask. A condition is removed only where the person removed it, through that ask.
    merge: MergeRules(sets: {'conditions', 'medicines', 'limits', 'goals', 'whys'}),
    // S5.5: the eating screen travels with conditions (a reported binge-eating disorder and the screen reach a device
    // together; S5.9 R2); fasting and the eating pattern are belief, apart from body and conditions (K8).
    healthFields: {
      'sex': HealthKind.body,
      'referenceSex': HealthKind.body,
      'heightCm': HealthKind.body,
      'weightKg': HealthKind.body,
      'pregnancy': HealthKind.body,
      'conditions': HealthKind.conditions,
      'otherCondition': HealthKind.conditions,
      'medicines': HealthKind.conditions,
      'noMedicines': HealthKind.conditions,
      'limits': HealthKind.conditions,
      'noLimits': HealthKind.conditions,
      'eatingScreen': HealthKind.conditions,
      'eatingPattern': HealthKind.food,
      'fasting': HealthKind.food,
    },
  ),
  'days': KeyRule.health(
    'Day ratings with reasons such as "unwell" and remembered meals: health-adjacent, so health consent only (kind '
    '"notes").',
    kind: HealthKind.notes,
  ),
  'chat': KeyRule.health(
    'Free text the person typed; it may carry health details and cannot be checked yet (0003, 0005). Kind "notes".',
    kind: HealthKind.notes,
    dayField: 'date',
  ),
  'typedChat': KeyRule.health(
    'The typed chat with the AI helper (phase 4): free text the person typed and replies about it, the same class '
    'as chat. Health consent only (kind "notes"), in the person\'s own records; never in a household document.',
    kind: HealthKind.notes,
    dayField: 'date',
  ),
  'aiHelper': KeyRule.deviceOnly(
    'The AI helper\'s settings and consent on this device (phase 4); its family code is a password for the '
    'family\'s server, so it never leaves the device.',
  ),
  'eatingCheckIn': KeyRule.deviceOnly(
    'The kind eating check-in opened by what the person typed (phase 4, 0003 part 4.4): what triggered it is an '
    'eating-disorder signal, so it is kept on this phone only, like the safety record.',
  ),
  'numbersHold': KeyRule.health(
    'Only that numbers are on hold because an eating check-in is open on one of the person\'s devices (phase 4, '
    '0003 part 4.4; slice X2): never what opened it, when, or any answer; the check-in itself stays device-only. It '
    'follows an eating-disorder signal, so it is health data (GDPR Art. 9) and syncs with the kind that carries the '
    'eating screen ("conditions", S5.9 R2). Without it a second device kept showing the numbers the check-in hid '
    '(0003: tightened, never loosened).',
    kind: HealthKind.conditions,
  ),
  'approaches': KeyRule.health(
    'Which condition approaches the person turned on and which changes they kept (phase 6): they name a '
    'condition, so special-category health data (GDPR Art. 9). Health consent only, in the person\'s own '
    'users/{uid}/records; never in a household document, so household members never see it (0014). Kind '
    '"conditions".',
    kind: HealthKind.conditions,
  ),
};

/// The record `data` text of a key with health fields ends with the plain marker: `..."@healthOmitted":true}` (no
/// kind sent; a client from before S5, or a newer one with none of the record's kinds).
final _plainMarker = RegExp(r'^\{(.*,)?"' + healthOmittedField + r'":true\}$');

/// ... or with the marker and the kinds sent: `..."@healthOmitted":true,"@healthSent":["body","food"]}`.
final _sentMarker = RegExp(
  r'^\{(.*,)?"' + healthOmittedField + r'":true,"' + healthSentField + r'":\[("[a-z]+"(,"[a-z]+")*)\]\}$',
);

/// The health kinds the account must have switched on for the rules to accept a record write of [key] with [data]
/// (firebase/firestore.rules `healthAllowed`, review round 3, S5.5): none for a tombstone ([deleted]) or a key without
/// health; the key's kind for a live health record; for a key with health fields, none when [data] ends with the plain
/// marker, the kinds it names when it ends with the marker and the kinds sent, and every kind otherwise (an unmarked
/// record carries every kind). [MemorySyncRemote] uses it to refuse such writes as the rules do.
Set<HealthKind> healthKindsNeeded(String key, String data, {bool deleted = false}) {
  if (deleted) return const {};
  final rule = nouriKeyRules[key];
  if (rule == null) return const {};
  if (rule.syncClass == SyncClass.health) return {rule.kind!};
  if (rule.healthFields.isEmpty) return const {};
  if (_plainMarker.hasMatch(data)) return const {};
  final sent = _sentMarker.firstMatch(data);
  if (sent != null) {
    final names = RegExp(r'"([a-z]+)"').allMatches(sent.group(2)!).map((m) => m.group(1));
    // A name the rules do not know is refused there: needing every kind says the same here.
    if (names.any((n) => HealthKind.byName(n) == null)) return HealthKind.all;
    return {for (final n in names) HealthKind.byName(n)!};
  }
  return HealthKind.all;
}

/// The kinds a pushed record's [data] says it carries: every kind without [healthOmittedField]; with it, the kinds in
/// a trailing [healthSentField] (none when there is none, or when it is not last: a copy merged in by a client from
/// before S5, see [healthSentField]).
Set<HealthKind> healthKindsSent(Map<String, Object?> data) {
  if (data[healthOmittedField] != true) return HealthKind.all;
  final keys = data.keys.toList();
  final n = keys.length;
  if (n >= 2 && keys[n - 1] == healthSentField && keys[n - 2] == healthOmittedField) {
    return HealthKind.parse(data[healthSentField]);
  }
  return const {};
}

/// [data] without the markers ([healthOmittedField], [healthSentField]), wherever they are.
Map<String, Object?> withoutHealthMarkers(Map<String, Object?> data) =>
    data.containsKey(healthOmittedField) || data.containsKey(healthSentField)
    ? ({...data}
        ..remove(healthOmittedField)
        ..remove(healthSentField))
    : data;

/// Decides per key whether and how a record syncs, and strips health fields from what is pushed.
class SyncPolicy {
  final Map<String, KeyRule> rules;

  /// The newest record format version this app knows, per key (the app's `RecordType.version`s). A key without a
  /// known version is not synced: the engine could not tell whether a remote record is newer than it understands.
  final Map<String, int> versions;

  const SyncPolicy({required this.rules, required this.versions});

  /// Nouri's policy ([nouriKeyRules]) with the app's record versions.
  const SyncPolicy.nouri({required Map<String, int> versions}) : this(rules: nouriKeyRules, versions: versions);

  KeyRule ruleFor(String key) => rules[key] ?? const KeyRule.deviceOnly('Not classified: device-only by default.');

  int? knownVersion(String key) => versions[key];

  /// Whether [key] is synced at all under [consent].
  bool syncs(String key, SyncConsent consent) {
    if (!consent.everyday || versions[key] == null) return false;
    final rule = ruleFor(key);
    return switch (rule.syncClass) {
      SyncClass.deviceOnly => false,
      SyncClass.everyday => true,
      SyncClass.health => consent.has(rule.kind!),
    };
  }

  /// Whether [key] has fields that are pushed only with their kind's consent.
  bool hasHealthFields(String key) => ruleFor(key).healthFields.isNotEmpty;

  /// The redaction hook: [data] as it may be pushed for [key] under [consent]. The key's health fields whose kind is
  /// not on are removed. Returns a new map when anything is removed; [data] is not changed.
  Map<String, Object?> redact(String key, Map<String, Object?> data, SyncConsent consent) {
    final fields = ruleFor(key).healthFields;
    if (fields.isEmpty || consent.allHealth) return data;
    final kinds = consent.kinds;
    return {
      for (final e in data.entries)
        if (!fields.containsKey(e.key) || kinds.contains(fields[e.key])) e.key: e.value,
    };
  }

  /// What is pushed for [data] under [consent]: [redact]ed, and for a key with health fields pushed without every
  /// kind, marked with [healthOmittedField] (and, when it carries some of the key's kinds, [healthSentField] naming
  /// them) so other devices do not read the missing fields as deleted. With every kind, no marker (as before S5).
  Map<String, Object?> payload(String key, Map<String, Object?> data, SyncConsent consent) {
    final out = redact(key, data, consent);
    if (consent.allHealth || !hasHealthFields(key)) return out;
    final sent = consent.kinds.intersection(ruleFor(key).kinds);
    return {...out, healthOmittedField: true, if (sent.isNotEmpty) healthSentField: HealthKind.names(sent)};
  }

  /// [merged] with this device's health fields of every kind not in [consent] put back from [local] (or removed when
  /// [local] has none): the merge never touches the fields of a kind that does not sync, or that the remote did not
  /// send (the engine passes the consent narrowed to [healthKindsSent]).
  Map<String, Object?> keepLocalHealth(
    String key,
    Map<String, Object?> merged,
    Map<String, Object?> local,
    SyncConsent consent,
  ) {
    final fields = ruleFor(key).healthFields;
    if (fields.isEmpty || consent.allHealth) return merged;
    final kinds = consent.kinds;
    bool kept(String f) => !kinds.contains(fields[f]);
    return {
      for (final e in merged.entries)
        if (!fields.containsKey(e.key) || !kept(e.key)) e.key: e.value,
      for (final f in fields.keys)
        if (kept(f) && local.containsKey(f)) f: local[f],
    };
  }
}

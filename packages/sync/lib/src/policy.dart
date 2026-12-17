/// What may be synced, per record key (phase 5 spec, "Consent" and "Device-only keys").
///
/// Sync is opt-in (0003 part 6; the 0009 open question answered from the evidence: research area 09 decision rule
/// 16, "keep on device unless the user opts into sync", with its row "Explicit consent per data category", and the
/// storage audit recommend opt-in). Two switches: "Everyday data" and "Health answers". Each record key is one of:
/// - [SyncClass.deviceOnly]: never leaves the device;
/// - [SyncClass.everyday]: synced when everyday sync is on;
/// - [SyncClass.health]: the whole record is health data; synced only when both switches are on;
/// - [SyncClass.everyday] with [KeyRule.healthFields]: the record syncs as everyday data, but those top-level fields
///   are stripped from what is pushed unless health sync is on, and the merge keeps them on this device.
///
/// A key the policy does not know is device-only: nothing is synced until someone classified it, with a reason.
library;

import 'merge.dart';

enum SyncClass { deviceOnly, everyday, health }

/// A top-level field of a pushed record's `data` that says "this device pushed without health consent, so the
/// health fields are left out, not deleted". A device with health consent that merges such a record keeps its own
/// health fields instead of reading their absence as a deletion (review of A2: without it, a device that had not yet
/// learned of a health withdrawal deleted the person's health answers on itself). App records never use the `@`
/// prefix (their fields are Dart names), and the engine never writes the marker into a device record.
const healthOmittedField = '@healthOmitted';

/// The person's sync choices. Both are off until they switch sync on after sign-in.
class SyncConsent {
  /// "Everyday data": meals, plan, list, settings, preferences, water, habits.
  final bool everyday;

  /// "Health answers": profile body and conditions fields, and other health records. Needs [everyday] too.
  final bool health;

  const SyncConsent({this.everyday = false, this.health = false});

  static const off = SyncConsent();

  @override
  bool operator ==(Object other) => other is SyncConsent && other.everyday == everyday && other.health == health;

  @override
  int get hashCode => Object.hash(everyday, health);

  @override
  String toString() => 'SyncConsent(everyday: $everyday, health: $health)';
}

/// How one record key syncs, and why.
class KeyRule {
  final SyncClass syncClass;

  /// Top-level fields of the record's `data` that are health answers (only for [SyncClass.everyday]).
  final Set<String> healthFields;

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
      dayField = null,
      merge = MergeRules.none;
  const KeyRule.everyday(this.reason, {this.healthFields = const {}, this.dayField, this.merge = MergeRules.none})
    : syncClass = SyncClass.everyday;
  const KeyRule.health(this.reason, {this.dayField, this.merge = MergeRules.none})
    : syncClass = SyncClass.health,
      healthFields = const {};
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
    'putting it behind "Health answers" would loosen 0003 on that device.',
  ),
  'foodPreferences': KeyRule.health(
    'Liked and avoided foods with the reason for each avoid (allergy, intolerance, medical advice, religion or ethics) '
    'and the allergen list: health data and religious belief (GDPR Art. 9; the spec itself calls allergies Art. 9 '
    'data for eater cards). Stricter than the spec, which lists "preferences" as everyday data (0003: tighten, never '
    'loosen; review of A2).',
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
  'household': KeyRule.everyday('Pot shares and plan visibility per member: food logistics, no health answers.'),
  'profile': KeyRule.everyday(
    'Name, place, goals and consent sync as everyday data; the health answers stay on the device unless the '
    '"Health answers" switch is on (spec: "profile body and conditions fields"). Pregnancy, the eating screen and '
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
    healthFields: {
      'sex',
      'referenceSex',
      'eatingPattern',
      'heightCm',
      'weightKg',
      'conditions',
      'otherCondition',
      'medicines',
      'noMedicines',
      'limits',
      'noLimits',
      'pregnancy',
      'eatingScreen',
      'fasting',
    },
  ),
  'days': KeyRule.health(
    'Day ratings with reasons such as "unwell" and remembered meals: health-adjacent, so health consent only.',
  ),
  'chat': KeyRule.health(
    'Free text the person typed; it may carry health details and cannot be checked yet (0003, 0005).',
    dayField: 'date',
  ),
  'typedChat': KeyRule.health(
    'The typed chat with the AI helper (phase 4): free text the person typed and replies about it, the same class '
    'as chat. Health consent only, in the person\'s own records; never in a household document.',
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
  'approaches': KeyRule.health(
    'Which condition approaches the person turned on and which changes they kept (phase 6): they name a '
    'condition, so special-category health data (GDPR Art. 9). Health consent only, in the person\'s own '
    'users/{uid}/records; never in a household document, so household members never see it (0014).',
  ),
};

/// Whether the rules refuse a record write of [key] with [data] while the account's "Health answers" switch is off
/// (firebase/firestore.rules `healthAllowed`, review round 3): a live record of a health key, or a record of a key with
/// health fields that does not end with the [healthOmittedField] marker. A tombstone ([deleted]) is always allowed.
/// [MemorySyncRemote] uses it to refuse such writes as the rules do.
bool writeNeedsHealthConsent(String key, String data, {bool deleted = false}) {
  if (deleted) return false;
  final rule = nouriKeyRules[key];
  if (rule == null) return false;
  if (rule.syncClass == SyncClass.health) return true;
  if (rule.healthFields.isEmpty) return false;
  return !RegExp(r'^\{(.*,)?"' + healthOmittedField + r'":true\}$').hasMatch(data);
}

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
    return switch (ruleFor(key).syncClass) {
      SyncClass.deviceOnly => false,
      SyncClass.everyday => true,
      SyncClass.health => consent.health,
    };
  }

  /// Whether [key] has fields that are pushed only with health consent.
  bool hasHealthFields(String key) => ruleFor(key).healthFields.isNotEmpty;

  /// The redaction hook: [data] as it may be pushed for [key] under [consent]. Without health consent the key's
  /// health fields are removed. Returns a new map; [data] is not changed.
  Map<String, Object?> redact(String key, Map<String, Object?> data, SyncConsent consent) {
    if (consent.health) return data;
    final fields = ruleFor(key).healthFields;
    if (fields.isEmpty) return data;
    return {
      for (final e in data.entries)
        if (!fields.contains(e.key)) e.key: e.value,
    };
  }

  /// What is pushed for [data] under [consent]: [redact]ed, and for a key with health fields pushed without health
  /// consent, marked with [healthOmittedField] so other devices do not read the missing fields as deleted.
  Map<String, Object?> payload(String key, Map<String, Object?> data, SyncConsent consent) {
    final out = redact(key, data, consent);
    if (consent.health || !hasHealthFields(key)) return out;
    return {...out, healthOmittedField: true};
  }

  /// [merged] with this device's health fields put back from [local] (or removed when [local] has none): without
  /// health consent the merge never touches them.
  Map<String, Object?> keepLocalHealth(
    String key,
    Map<String, Object?> merged,
    Map<String, Object?> local,
    SyncConsent consent,
  ) {
    if (consent.health) return merged;
    final fields = ruleFor(key).healthFields;
    if (fields.isEmpty) return merged;
    return {
      for (final e in merged.entries)
        if (!fields.contains(e.key)) e.key: e.value,
      for (final f in fields)
        if (local.containsKey(f)) f: local[f],
    };
  }
}

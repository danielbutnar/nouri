// Setup steps about the person: language and form of address, what Nouri
// is, birth date (the age gate), health-data consent, sex, height and
// weight, country and city.
import '../../spine/spine_copy.dart' show spineDefine;

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/storage/records.dart';
import '../../../design/design.dart';
import '../../../router.dart';
import '../../chat_me/me_state.dart';
import '../../chat_me/widgets/sheets.dart';
import '../../chat_me/widgets/settings_rows.dart';
import '../../conditions/conditions_flags.dart';
import '../profile_state.dart';
import '../setup_copy.dart';
import '../setup_flow.dart';
import '../widgets/eating_protections_sheet.dart';
import '../widgets/setup_page.dart';

class LanguageStep extends ConsumerWidget {
  const LanguageStep({super.key, required this.editing});

  final bool editing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    return SetupPage(
      step: SetupStep.language,
      editing: editing,
      eyebrow: 'Bun venit · Welcome',
      title: 'Language',
      lead: 'Română or English. You can switch any time in Me.',
      why:
          'so Nouri talks to you in your language. Romanian has two ways to say "you"; pick the one that feels '
          'right. Dish names stay Romanian. The full Romanian text is still being written.',
      onContinue: () => continueFrom(context, ref, SetupStep.language, editing: editing),
      children: [
        NouriSegmented(
          segments: const [(Language.romanian, 'Română'), (Language.english, 'English')],
          selected: settings.language,
          onChanged: controller.setLanguage,
        ),
        // Said where the choice is made, not only in "Why" (audit pre-pass
        // FSD-5, BPS-5): most screens are English for now, and the form of
        // address applies once the Romanian text exists.
        if (settings.language == Language.romanian)
          const NouriNote(
            text:
                'Only the tab bar is in Romanian so far. Setup and the rest are still in English while the Romanian '
                'text is written and reviewed. Your choice of tu or dumneavoastră will apply to those screens as '
                'they arrive.',
          ),
        const StepLabel('How should Nouri address you?'),
        NouriSegmented(
          segments: const [(Address.informal, 'tu'), (Address.formal, 'dumneavoastră')],
          selected: settings.address,
          onChanged: controller.setAddress,
        ),
        const SizedBox(height: NouriSpace.x8),
        Text(
          settings.address == Address.informal ? '„Ce ai mâncat azi?”' : '„Ce ați mâncat astăzi?”',
          style: NouriText.quote.copyWith(color: NouriColors.textSecondary),
        ),
      ],
    );
  }
}

/// The welcome lead's first sentences: observe first in a build with the
/// spine screens (phase 10, SG-9), else the planner first.
const _spineLead =
    'First it learns how you eat now, with light logging for about two weeks. Then you pick one small step at a '
    'time, and it plans meals and shopping around that. ';
const _planLead = 'It plans meals and shopping around you and helps you notice how you eat. ';

class WelcomeStep extends ConsumerStatefulWidget {
  const WelcomeStep({super.key, required this.editing});

  final bool editing;

  @override
  ConsumerState<WelcomeStep> createState() => _WelcomeStepState();
}

class _WelcomeStepState extends ConsumerState<WelcomeStep> {
  late final _name = TextEditingController(text: ref.read(profileProvider).name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final profile = ref.read(profileProvider);
    ref.read(profileProvider.notifier).save(profile.copyWith(name: _name.text.trim()));
    continueFrom(context, ref, SetupStep.welcome, editing: widget.editing);
  }

  @override
  Widget build(BuildContext context) {
    return SetupPage(
      step: SetupStep.welcome,
      editing: widget.editing,
      title: widget.editing ? 'Your name' : 'Nouri helps you eat well, your way',
      lead: widget.editing
          ? null
          : '${spineDefine ? _spineLead : _planLead}It is not a doctor: it cannot examine or test anything, and it '
                'never changes medicines. Fixed, checked rules decide every number and every safety message.',
      why:
          'so Me and your household show your name. Setup takes about 2 minutes. Safety questions cannot be '
          'skipped; everything else can, and every answer can be changed later in Me.',
      onContinue: _save,
      children: [
        SetupField(
          label: 'What should Nouri call you? (optional)',
          controller: _name,
          hint: 'Your first name',
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: NouriSpace.x12),
        Text(
          'Everything you enter stays on this phone.',
          style: NouriText.caption.copyWith(color: NouriColors.textMuted),
        ),
      ],
    );
  }
}

class BirthDateStep extends ConsumerStatefulWidget {
  const BirthDateStep({super.key, required this.editing});

  final bool editing;

  @override
  ConsumerState<BirthDateStep> createState() => _BirthDateStepState();
}

class _BirthDateStepState extends ConsumerState<BirthDateStep> {
  late final DateTime? _stored = ref.read(profileProvider).birthDate;
  late final _day = TextEditingController(text: _stored == null ? '' : '${_stored.day}');
  late final _month = TextEditingController(text: _stored == null ? '' : '${_stored.month}');
  late final _year = TextEditingController(text: _stored == null ? '' : '${_stored.year}');
  String? _error;

  @override
  void initState() {
    super.initState();
    for (final c in [_day, _month, _year]) {
      c.addListener(() => setState(() => _error = null));
    }
  }

  @override
  void dispose() {
    _day.dispose();
    _month.dispose();
    _year.dispose();
    super.dispose();
  }

  bool get _filled => _day.text.isNotEmpty && _month.text.isNotEmpty && _year.text.length == 4;

  void _save() {
    final today = calendarDate(ref.read(clockProvider)());
    final day = int.tryParse(_day.text);
    final month = int.tryParse(_month.text);
    final year = int.tryParse(_year.text);
    DateTime? date;
    if (day != null && month != null && year != null) {
      final candidate = DateTime.utc(year, month, day);
      if (candidate.day == day && candidate.month == month) date = candidate;
    }
    if (date == null || date.isAfter(today) || ageOn(date, today) > 120) {
      setState(() => _error = 'That date does not look right. Day, month, then the year in 4 digits.');
      return;
    }
    if (ageOn(date, today) < minimumAge) {
      // Nothing is kept about someone under 16 (0002 #4): the name typed on
      // the step before goes too. When editing, the stored answers are left
      // as they were.
      if (!widget.editing) ref.read(profileProvider.notifier).save(Profile.empty);
      context.go(Routes.setupTooYoung(editing: widget.editing));
      return;
    }
    ref.read(profileProvider.notifier).save(ref.read(profileProvider).copyWith(birthDate: date));
    continueFrom(context, ref, SetupStep.birthDate, editing: widget.editing);
  }

  @override
  Widget build(BuildContext context) {
    Widget field(String label, TextEditingController c, String hint, int length) => Expanded(
      flex: length,
      child: SetupField(
        label: label,
        controller: c,
        hint: hint,
        keyboardType: TextInputType.number,
        onSubmitted: (_) => _filled ? _save() : null,
      ),
    );
    return SetupPage(
      step: SetupStep.birthDate,
      editing: widget.editing,
      title: 'When were you born?',
      why:
          'age changes calcium, protein and fluid advice, and some protections apply under 18. Nouri is for '
          'people 16 and over.',
      onContinue: _filled ? _save : null,
      children: [
        TextFieldTapRegion(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: NouriSpace.x12,
            children: [field('Day', _day, 'DD', 2), field('Month', _month, 'MM', 2), field('Year', _year, 'YYYY', 3)],
          ),
        ),
        if (_error case final text?) ...[
          const SizedBox(height: NouriSpace.x8),
          Text(text, style: NouriText.caption.copyWith(color: NouriColors.paprikaText)),
        ],
      ],
    );
  }
}

/// Under 16: Nouri is not for them yet (0002 #4). Nothing about them is
/// stored; a parent can add them to their household as an eater card (0014).
/// When the date was changed in Your answers, the stored answers stay (it
/// may be a typo), and the person can delete them here (audit pre-pass
/// FSD-7: there was no way to act on "I am under 16").
class TooYoungScreen extends ConsumerWidget {
  const TooYoungScreen({super.key, required this.editing});

  final bool editing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void back() => context.go(Routes.setup(SetupStep.birthDate, editing: editing));
    // Once "Delete my data" has emptied the phone, this screen's words no
    // longer hold: setup starts again from the first step.
    ref.listen(profileProvider, (previous, next) {
      if (editing && (previous?.isComplete ?? false) && !next.isComplete) {
        context.go(Routes.setup(SetupStep.values.first));
      }
    });
    return Scaffold(
      backgroundColor: NouriColors.paper,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: NouriInsets.top(context)),
          SizedBox(
            height: 56,
            child: Padding(
              padding: const EdgeInsets.only(left: NouriSpace.x8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: NouriIconButton(icon: NouriIcons.back, semanticLabel: 'Back', onPressed: back),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x24, NouriSpace.gutter, NouriSpace.x24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: NouriSpace.x16,
                children: [
                  Semantics(header: true, child: Text('Nouri is for people 16 and over', style: NouriText.display)),
                  Text(
                    editing
                        ? 'Nouri has not saved that date. Your answers are as they were. If you are under 16, '
                              "Nouri can't keep them: you can delete them here. If the date was a typo, change it."
                        : 'Thank you for trying it. Nouri has not kept your date of birth or anything else about you.',
                    style: NouriText.body.copyWith(color: NouriColors.textSecondary),
                  ),
                  Text(
                    'If someone at home uses Nouri, they can add you to their household so the meals they plan '
                    'suit you too.',
                    style: NouriText.body.copyWith(color: NouriColors.textSecondary),
                  ),
                  const NouriNote(
                    text:
                        'Why: in Romania, apps that keep health information need you to be at least 16 (the age '
                        'of digital consent).',
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              NouriSpace.gutter,
              NouriSpace.x12,
              NouriSpace.gutter,
              NouriInsets.bottom(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: NouriSpace.x12,
              children: [
                NouriButton(
                  label: 'Change the date',
                  variant: NouriButtonVariant.secondary,
                  expand: true,
                  onPressed: back,
                ),
                if (editing)
                  NouriButton(
                    label: 'Delete my data',
                    variant: NouriButtonVariant.destructive,
                    expand: true,
                    onPressed: () => showNouriSheet(context, const DeleteSheet()),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ConsentStep extends ConsumerStatefulWidget {
  const ConsentStep({super.key, required this.editing});

  final bool editing;

  @override
  ConsumerState<ConsentStep> createState() => _ConsentStepState();
}

class _ConsentStepState extends ConsumerState<ConsentStep> {
  late Consent _consent = ref.read(profileProvider).consent;

  Future<void> _save() async {
    final profile = ref.read(profileProvider);
    final before = profile.consent;
    // Withdrawing the conditions consent deletes a reported binge eating; it
    // asks first whether to keep its eating protections as an eating answer
    // (0003 part 6, 2026-12-17), and the toast says what happened: every
    // change visible with its why (0015 decision 2 and criterion 3; design
    // choice, grade C).
    final outcome = await saveAskingAboutEatingProtections(context, ref, profile.copyWith(consent: _consent));
    if (outcome == null || !mounted) return;
    if (widget.editing) {
      final removed = [
        if (before.body && !_consent.body) 'height and weight',
        if (before.conditionsAndMedicines && !_consent.conditionsAndMedicines) 'conditions, medicines and limits',
      ];
      if (removed.isNotEmpty) {
        final eating = eatingProtectionsToast(outcome);
        ref
            .read(toastProvider.notifier)
            .show('Removed from this phone: ${joinAnd(removed)}.${eating == null ? '' : ' $eating'}');
      }
    }
    continueFrom(context, ref, SetupStep.consent, editing: widget.editing);
  }

  @override
  Widget build(BuildContext context) {
    // Only a build with condition approaches says what withdrawing deletes
    // from them; the family build has none, so its words stay as they were
    // (docs/phases/phase-6b-conditions-design.md, "App").
    final approaches = ref.watch(enabledConditionsProvider).isNotEmpty;
    return SetupPage(
      step: SetupStep.consent,
      editing: widget.editing,
      title: 'What may Nouri keep?',
      lead: 'Health answers stay on this phone. Switch on what you are happy to share with Nouri.',
      why:
          'health data has special protection under EU law (GDPR article 9), so Nouri asks before keeping each '
          'kind. Switching one off later deletes what it covered. If that includes binge eating, Nouri first asks '
          'whether to keep its eating protections as an eating answer, which is then kept like the safety answers.'
          '${approaches ? ' $consentWithdrawApproaches' : ''}',
      onContinue: _save,
      children: [
        NouriCard(
          padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
          child: Column(
            children: [
              SettingsSwitchRow(
                title: 'Height and weight',
                subtitle: 'For portions and per-kilo advice. Off: Nouri skips these questions.',
                value: _consent.body,
                onTap: () => setState(() => _consent = _consent.copyWith(body: !_consent.body)),
              ),
              const CardDivider(),
              SettingsSwitchRow(
                title: 'Conditions, medicines and limits',
                subtitle: 'So food rules for them can apply. Off: Nouri skips these questions.',
                value: _consent.conditionsAndMedicines,
                onTap: () => setState(
                  () => _consent = _consent.copyWith(conditionsAndMedicines: !_consent.conditionsAndMedicines),
                ),
              ),
              const CardDivider(),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: NouriSpace.x12),
                child: Row(
                  spacing: NouriSpace.x12,
                  children: [
                    Expanded(child: _SafetyConsentText()),
                    NouriTag('Always kept', style: TagStyle.status),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// What withdrawing the conditions consent does to the approaches, in a
/// build that has them (spec "App"; 0003 part 6; 0015 decision 7).
const consentWithdrawApproaches =
    'For the ways Nouri adapts to you, it deletes your answers too: safe foods, sleep times, your activity level '
    'and when to hear about things worth checking. Protections based on your medicines stop, because the medicine '
    'list is deleted. Anything held for you to check is shown, never dropped.';

class _SafetyConsentText extends StatelessWidget {
  const _SafetyConsentText();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: NouriSpace.x2,
    children: [
      Text('Safety answers', style: NouriText.bodyStrong),
      Text(
        'Age, pregnancy and the eating questions keep advice safe, including an eating answer you choose to keep '
        'when binge eating is removed. Nouri keeps only the protections they switch on, never a score.',
        style: NouriText.caption.copyWith(color: NouriColors.textMuted),
      ),
    ],
  );
}

class SexStep extends ConsumerStatefulWidget {
  const SexStep({super.key, required this.editing});

  final bool editing;

  @override
  ConsumerState<SexStep> createState() => _SexStepState();
}

class _SexStepState extends ConsumerState<SexStep> {
  late Sex? _sex = ref.read(profileProvider).sex;
  late Sex _reference = ref.read(profileProvider).referenceSex ?? Sex.female;

  void _save() {
    final profile = ref.read(profileProvider);
    ref
        .read(profileProvider.notifier)
        .save(profile.copyWith(sex: _sex, referenceSex: _sex == Sex.other ? _reference : null));
    continueFrom(context, ref, SetupStep.sex, editing: widget.editing);
  }

  @override
  Widget build(BuildContext context) {
    return SetupPage(
      step: SetupStep.sex,
      editing: widget.editing,
      title: 'Sex at birth',
      why:
          'EU reference values for iron, energy, water and several vitamins differ by sex at birth. If neither '
          'fits, choose which values Nouri uses.',
      onContinue: _sex == null ? null : _save,
      onSkip: () => continueFrom(context, ref, SetupStep.sex, editing: widget.editing),
      children: [
        OptionList(
          options: [for (final s in Sex.values) (value: s, label: sexLabels[s]!, detail: null)],
          selected: _sex,
          onChanged: (s) => setState(() => _sex = s),
        ),
        if (_sex == Sex.other) ...[
          const StepLabel('Which reference values should Nouri use?'),
          NouriSegmented(
            segments: const [(Sex.female, 'Female values'), (Sex.male, 'Male values')],
            selected: _reference,
            onChanged: (s) => setState(() => _reference = s),
          ),
        ],
      ],
    );
  }
}

/// "72,5" or "72.5" as a number.
double? parseDecimal(String text) => double.tryParse(text.trim().replaceAll(',', '.'));

class BodyStep extends ConsumerStatefulWidget {
  const BodyStep({super.key, required this.editing});

  final bool editing;

  @override
  ConsumerState<BodyStep> createState() => _BodyStepState();
}

class _BodyStepState extends ConsumerState<BodyStep> {
  late final _height = TextEditingController(text: _show(ref.read(profileProvider).heightCm));
  late final _weight = TextEditingController(text: _show(ref.read(profileProvider).weightKg));
  String? _heightError;
  String? _weightError;

  static String _show(double? value) =>
      value == null ? '' : (value == value.roundToDouble() ? '${value.round()}' : '$value');

  @override
  void initState() {
    super.initState();
    _height.addListener(() => setState(() => _heightError = null));
    _weight.addListener(() => setState(() => _weightError = null));
  }

  @override
  void dispose() {
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  void _save() {
    final height = parseDecimal(_height.text);
    final weight = parseDecimal(_weight.text);
    final heightOk = height != null && height >= 100 && height <= 250;
    final weightOk = weight != null && weight >= 25 && weight <= 350;
    if (!heightOk || !weightOk) {
      setState(() {
        _heightError = heightOk ? null : 'Between 100 and 250 cm';
        _weightError = weightOk ? null : 'Between 25 and 350 kg';
      });
      return;
    }
    ref.read(profileProvider.notifier).save(ref.read(profileProvider).copyWith(heightCm: height, weightKg: weight));
    continueFrom(context, ref, SetupStep.body, editing: widget.editing);
  }

  @override
  Widget build(BuildContext context) {
    return SetupPage(
      step: SetupStep.body,
      editing: widget.editing,
      title: 'Height and weight',
      lead: 'Roughly is fine.',
      why:
          'protein and sport advice are counted per kilo, and Nouri checks them before offering any weight-loss '
          'goal. They are only for its rules: Today never shows your weight.',
      onContinue: _height.text.isEmpty || _weight.text.isEmpty ? null : _save,
      onSkip: () => continueFrom(context, ref, SetupStep.body, editing: widget.editing),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: NouriSpace.x12,
          children: [
            Expanded(
              child: SetupField(
                label: 'Height',
                controller: _height,
                hint: '175',
                suffix: 'cm',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                error: _heightError,
              ),
            ),
            Expanded(
              child: SetupField(
                label: 'Weight',
                controller: _weight,
                hint: '70',
                suffix: 'kg',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                error: _weightError,
                onSubmitted: (_) => _save(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class PlaceStep extends ConsumerStatefulWidget {
  const PlaceStep({super.key, required this.editing});

  final bool editing;

  @override
  ConsumerState<PlaceStep> createState() => _PlaceStepState();
}

class _PlaceStepState extends ConsumerState<PlaceStep> {
  static const _another = '';
  late String? _choice = switch (ref.read(profileProvider).country) {
    null => null,
    final code when countries.containsKey(code) => code,
    _ => _another,
  };
  late final _otherCountry = TextEditingController(
    text: countries.containsKey(ref.read(profileProvider).country) ? '' : ref.read(profileProvider).country ?? '',
  );
  late final _city = TextEditingController(text: ref.read(profileProvider).city);

  @override
  void initState() {
    super.initState();
    _otherCountry.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _otherCountry.dispose();
    _city.dispose();
    super.dispose();
  }

  String? get _country => _choice == _another ? _otherCountry.text.trim().nullIfEmpty : _choice;

  void _save() {
    ref
        .read(profileProvider.notifier)
        .save(ref.read(profileProvider).copyWith(country: _country, city: _city.text.trim()));
    continueFrom(context, ref, SetupStep.place, editing: widget.editing);
  }

  @override
  Widget build(BuildContext context) {
    return SetupPage(
      step: SetupStep.place,
      editing: widget.editing,
      title: 'Where do you live?',
      why:
          'your country sets local foods, prices, medicine brand names and reference values; your city sets how '
          'much winter sun you get (vitamin D). Foods and prices are Romanian for now.',
      onContinue: _country == null ? null : _save,
      onSkip: () => continueFrom(context, ref, SetupStep.place, editing: widget.editing),
      children: [
        OptionList(
          options: [
            for (final MapEntry(key: code, value: name) in countries.entries) (value: code, label: name, detail: null),
            (value: _another, label: 'Another country', detail: null),
          ],
          selected: _choice,
          onChanged: (c) => setState(() => _choice = c),
        ),
        if (_choice == _another) ...[
          const SizedBox(height: NouriSpace.x16),
          SetupField(label: 'Country', controller: _otherCountry, hint: 'For example Italy'),
        ],
        const SizedBox(height: NouriSpace.x16),
        SetupField(label: 'City or town (optional)', controller: _city, hint: 'For example Cluj-Napoca'),
      ],
    );
  }
}

extension on String {
  String? get nullIfEmpty => isEmpty ? null : this;
}

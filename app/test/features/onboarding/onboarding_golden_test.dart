// Goldens of the setup screens at 390 x 844 (design A), and Me › Your answers.
//   flutter test --update-goldens test/features/onboarding/onboarding_golden_test.dart
@Tags(['golden'])
library;

import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/onboarding/setup_flow.dart';
import 'package:nouri/router.dart';

import '../../support/seed.dart';
import 'onboarding_flow_test.dart' show open;

/// A setup under way: an adult who allowed both kinds of health data.
Profile _midway() => Profile(
  name: 'Daniel',
  birthDate: DateTime.utc(1990, 5, 1),
  consent: const Consent(body: true, conditionsAndMedicines: true),
  sex: Sex.male,
  heightCm: 180,
  weightKg: 80,
);

MemoryUserDataRepository _store(Profile profile) => storeWith((records) => records.save(profileRecord, profile));

Future<void> _golden(WidgetTester tester, String name) =>
    expectLater(find.byType(NouriApp), matchesGoldenFile('goldens/$name.png'));

void main() {
  testWidgets('setup_language', (tester) async {
    await open(tester);
    await _golden(tester, 'setup_language');
  });

  for (final (name, step) in [
    ('setup_welcome', SetupStep.welcome),
    ('setup_birth_date', SetupStep.birthDate),
    ('setup_consent', SetupStep.consent),
    ('setup_conditions', SetupStep.conditions),
    ('setup_eating_questions', SetupStep.eatingQuestions),
    ('setup_goals', SetupStep.goals),
  ]) {
    testWidgets(name, (tester) async {
      await open(tester, store: _store(_midway()), location: Routes.setup(step));
      await _golden(tester, name);
    });
  }

  testWidgets('setup_numbers_locked', (tester) async {
    final profile = _midway().copyWith(
      eatingScreen: EatingScreen(
        takenOn: DateTime.utc(2026, 12, 16),
        positive: true,
        history: EatingDisorderHistory.no,
        restrictsForOtherReasons: false,
      ),
    );
    await open(tester, store: _store(profile), location: Routes.setup(SetupStep.numbers));
    await _golden(tester, 'setup_numbers_locked');
  });

  testWidgets('setup_done', (tester) async {
    final profile = _midway().copyWith(
      eatingScreen: EatingScreen(
        takenOn: DateTime.utc(2026, 12, 16),
        positive: false,
        history: EatingDisorderHistory.no,
        restrictsForOtherReasons: false,
        binge: BingeScreen.negative,
      ),
      conditions: {Condition.adhd},
      medicines: ['Euthyrox 50'],
      goals: {Goal.strength},
    );
    await open(tester, store: _store(profile), location: Routes.setup(SetupStep.done));
    await _golden(tester, 'setup_done');
  });

  testWidgets('setup_too_young', (tester) async {
    await open(tester, location: Routes.setupTooYoung());
    await _golden(tester, 'setup_too_young');
  });

  testWidgets('me_answers', (tester) async {
    final profile = demoProfile().copyWith(
      name: 'Daniel',
      consent: const Consent(body: true, conditionsAndMedicines: true),
      heightCm: 180,
      weightKg: 80,
      country: 'RO',
      city: 'Cluj-Napoca',
      eatingPattern: EatingPattern.omnivore,
      fasting: Fasting.orthodoxGeneral,
      conditions: {Condition.adhd},
      medicines: ['Euthyrox 50'],
      noLimits: true,
      goals: {Goal.strength, Goal.everydayHealth},
      activity: Activity.active,
      eatingScreen: EatingScreen(
        takenOn: DateTime.utc(2026, 12, 16),
        positive: false,
        history: EatingDisorderHistory.no,
        restrictsForOtherReasons: false,
        binge: BingeScreen.negative,
      ),
    );
    await open(tester, store: storeWith((r) => r.save(profileRecord, profile)), location: Routes.answers);
    await _golden(tester, 'me_answers');
  });
}

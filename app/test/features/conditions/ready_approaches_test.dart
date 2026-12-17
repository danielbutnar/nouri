// Audit FSD-9: the end of setup points to each ready condition approach's
// preview, in English and Romanian, without starting it (0015 decision 2:
// Start stays on the preview). The family build shows nothing (0015
// decision 6).
import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/conditions/approaches_state.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/onboarding/setup_flow.dart';
import 'package:nouri/router.dart';

import '../../support/seed.dart';
import 'conditions_support.dart';

/// [profile] as it is while setup is still running: not finished yet.
Profile unfinished(Profile profile) => Profile.fromJson({...profile.toJson()}..remove('completedOn'));

const adhdEn = 'An approach for ADHD is ready: see what would change';
const adhdRo = 'O abordare pentru ADHD e pregătită: vezi ce s-ar schimba';

void main() {
  final done = Routes.setup(SetupStep.done);

  testWidgets('flag on: the Done step links to the preview, which opens without starting', (tester) async {
    final store = storeFor(unfinished(reporting({Condition.adhd, Condition.diabetes})));
    final c = await openApp(tester, done, store: store, enabled: allEleven);
    expect(location(tester), done);
    // The honest line stays: nothing changes until the person starts it.
    expect(find.textContaining('Nothing changes because of it yet'), findsOneWidget);
    expect(find.text(adhdEn), findsOneWidget);
    // Only approaches: diabetes has none.
    expect(find.textContaining('An approach for'), findsOneWidget);

    await tapOn(tester, find.text(adhdEn));
    expect(location(tester), Routes.adaptsPreview(Condition.adhd));
    expect(c.read(profileProvider).isComplete, isTrue);
    // Opening the preview starts nothing; Start is still the person's.
    expect(c.read(approachesProvider).choices, isEmpty);
    expect(storedApproaches(store), isNull);
  });

  testWidgets('eating-disorder gate: the link opens the preview and leaves every protection as it was', (tester) async {
    // Reported binge eating sets the eating protections at once (0003
    // parts 4.1-4.3). The link only opens the preview: it must not start
    // the approach or move any gate (0003 is tightened, never loosened).
    final store = storeFor(unfinished(reporting({Condition.bingeEating})));
    final c = await openApp(tester, done, store: store, enabled: allEleven);
    final before = c.read(gatesProvider);
    expect(before.numbersAllowed, isFalse);
    expect(before.weightLossAllowed, isFalse);
    expect(find.textContaining('Binge eating switches on the eating protections'), findsOneWidget);
    const link = 'An approach for binge eating is ready: see what would change';
    expect(find.text(link), findsOneWidget);

    await tapOn(tester, find.text(link));
    expect(location(tester), Routes.adaptsPreview(Condition.bingeEating));
    final after = c.read(gatesProvider);
    expect(after.numbersLocks, before.numbersLocks);
    expect(after.deficitBlocks, before.deficitBlocks);
    expect(after.suggestGp, before.suggestGp);
    expect(c.read(approachesProvider).choices, isEmpty);
    expect(storedApproaches(store), isNull);
  });

  testWidgets('flag on, in Romanian', (tester) async {
    final store = storeFor(
      unfinished(reporting({Condition.adhd})),
      settings: demoSettings().copyWith(language: Language.romanian),
    );
    await openApp(tester, done, store: store, enabled: allEleven);
    expect(find.text(adhdRo), findsOneWidget);
    expect(find.text(adhdEn), findsNothing);
  });

  testWidgets('one link per ready approach; none for one already chosen', (tester) async {
    final store = storeFor(
      unfinished(reporting({Condition.adhd, Condition.insomnia, Condition.depression})),
      approaches: ApproachState({Condition.depression: ApproachChoice(startedOn: today)}),
    );
    await openApp(tester, done, store: store, enabled: allEleven);
    expect(find.text(adhdEn), findsOneWidget);
    expect(find.text('An approach for insomnia is ready: see what would change'), findsOneWidget);
    expect(find.textContaining('An approach for depression'), findsNothing);
  });

  testWidgets('no link without consent or for an approach this build leaves off', (tester) async {
    await openApp(
      tester,
      done,
      store: storeFor(unfinished(reportedWithoutConsent({Condition.adhd}))),
      enabled: allEleven,
    );
    expect(find.textContaining('An approach for'), findsNothing);

    await openApp(
      tester,
      done,
      store: storeFor(unfinished(reporting({Condition.adhd}))),
      enabled: {Condition.insomnia},
    );
    expect(find.textContaining('An approach for'), findsNothing);
  });

  testWidgets('family build: no link, the Done step as before', (tester) async {
    await openApp(tester, done, store: storeFor(unfinished(reporting(allEleven))));
    expect(find.textContaining('An approach for'), findsNothing);
    expect(find.textContaining('abordare'), findsNothing);
    expect(find.textContaining('Nothing changes because of it yet'), findsNothing);
    expect(find.text('Start using Nouri'), findsOneWidget);
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/habits/habit_state.dart';
import 'features/spine/path_cards.dart' show spineScreensProvider;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'data/catalog.dart';
import 'data/timing/start_marks.dart';
import 'design/design.dart';
import 'features/chat_me/me_state.dart';
import 'features/chat_me/safety_state.dart';
import 'features/onboarding/profile_state.dart';
import 'features/spine/spine_state.dart';
import 'features/today_log/today_log_state.dart';
import 'platform/notifications/reminder_delivery.dart';
import 'router.dart';
import 'shell/app_shell.dart';
import 'shell/data_loading.dart';
import 'shell/responsive_frame.dart';

/// The app. State lives in Riverpod providers (see data/demo_repository.dart
/// for why); navigation in go_router (router.dart).
class NouriApp extends ConsumerStatefulWidget {
  const NouriApp({super.key, this.initialLocation = Routes.today});

  /// Where the app opens; tests and screenshots start on any route.
  final String initialLocation;

  @override
  ConsumerState<NouriApp> createState() => _NouriAppState();
}

class _NouriAppState extends ConsumerState<NouriApp> {
  /// Tells the router to look again when setup is finished or the data is
  /// deleted (then setup starts again).
  final _setupChanged = _Signal();
  late final GoRouter _router = createRouter(initialLocation: widget.initialLocation, refreshListenable: _setupChanged);
  final _theme = buildNouriTheme();

  /// Whether a screen has been shown once (the cold-start mark).
  bool _shown = false;

  /// "I'm safe now" was tapped while the data files were not in: the calm
  /// follow-up (Routes.safe, "If it comes back, call 112") still shows; it
  /// needs no data file in the family build. Ends when the person leaves it.
  bool _followUp = false;

  @override
  void initState() {
    super.initState();
    _router.routerDelegate.addListener(_onNavigated);
    // Reminder notifications on Android and desktop (platform/notifications);
    // nothing on the web, where reminders stay in-app.
    ref.read(reminderDeliveryProvider);
  }

  void _onNavigated() {
    ref.read(toastProvider.notifier).onNavigated();
    if (_followUp && !_inEmergencyFlow) setState(() => _followUp = false);
  }

  bool get _inEmergencyFlow {
    final path = _router.routerDelegate.currentConfiguration.uri.path;
    return path == Routes.emergency || path == Routes.safe;
  }

  @override
  void dispose() {
    _router.routerDelegate.removeListener(_onNavigated);
    _router.dispose();
    _setupChanged.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(profileProvider.select((p) => p.isComplete), (_, _) => _setupChanged.ping());
    // A pause that starts while the plan builder is open moves the person
    // off it (round 3, finding L).
    ref.listen(safetyPauseProvider, (_, _) => _setupChanged.ping());
    // A level-3 red flag holds the emergency screen (0003 part 2). Open it
    // wherever the person is: the hold can be set by a reply that arrives
    // after they left the chat. Pushed, so the page under it stays.
    ref.listen(emergencyHoldProvider, (was, holds) {
      if (!holds && was == true && !ref.read(appDataProvider).hasValue && mounted) setState(() => _followUp = true);
      if (!holds || was == true) return;
      // The router is not in the tree (the data files are still loading or
      // failed): its redirect opens the emergency screen when it shows.
      if (!ref.read(appDataProvider).hasValue && !_followUp) return;
      if (_router.state.matchedLocation != Routes.emergency) _router.push(Routes.emergency);
    });
    // The eating log keeps what Today's card holds, so a day is not lost at
    // midnight (phase 10, spine gap SG-1; features/spine/spine_state.dart).
    ref.listen(todayProvider, (_, day) => ref.read(eatingLogProvider.notifier).mirrorToday(day));
    // With the spine screens, the if-then plan is the active step's plan.
    ref.listen(habitProvider, (_, habit) {
      if (habit == null || !ref.read(spineScreensProvider)) return;
      ref.read(pathwayProvider.notifier).planWritten(cue: habit.cue, action: habit.action);
    });
    // A tap on a reminder notification opens Today, where its banner is.
    ref.listen(notificationTapsProvider, (_, _) => _router.go(Routes.today));
    // "Photo" on a check-in notification opens the photo log flow, as the
    // banner's "Photo" does (0012 section 2 moment 2). The router's redirects
    // still apply (an emergency hold or unfinished setup wins). Pushed when
    // Nouri already shows a page, so closing the camera (or Android back)
    // returns to it; on a cold start it goes, and the close leads to Today.
    ref.listen(notificationPhotoProvider, (_, _) {
      ref.read(photoLogProvider.notifier).reset();
      if (ref.read(appDataProvider).hasValue && _router.state.matchedLocation != Routes.camera) {
        _router.push(Routes.camera);
      } else {
        _router.go(Routes.camera);
      }
    });
    final romanian = ref.watch(settingsProvider.select((s) => s.language)) == Language.romanian;
    return MaterialApp.router(
      title: 'Nouri',
      debugShowCheckedModeBanner: false,
      theme: _theme,
      // The mockup hides scrollbars on every scroll area (`scrollbar-width: none`).
      scrollBehavior: const MaterialScrollBehavior().copyWith(scrollbars: false),
      routerConfig: _router,
      // Phone, tablet or desktop frame around every screen (responsive_frame.dart),
      // once the data the screens run on is in (data/catalog.dart).
      // An emergency hold shows the emergency screen whatever the data state
      // (0003 part 2; review finding 11): the router sends every address
      // there, and that screen needs no data file; so does the follow-up
      // after "I'm safe now" (independent review). A file that cannot be
      // read offers "Try again", Export and Delete (0003 part 6).
      builder: (context, child) {
        final data = ref.watch(appDataProvider);
        if (!data.hasValue && !ref.watch(emergencyHoldProvider) && !_followUp) {
          return data is AsyncError ? const DataLoadingFailure() : const DataLoadingScreen();
        }
        if (data.hasValue && !_shown) {
          _shown = true;
          // The first frame of a screen: the end of the cold start (review finding 24).
          WidgetsBinding.instance.addPostFrameCallback((_) => startMark('nouri-app-shown'));
        }
        return ResponsiveFrame(
          router: _router,
          tabs: romanian ? shellTabsRomanian : shellTabs,
          addLabel: romanian ? 'Adaugă o masă' : 'Add a meal',
          navigationLabel: romanian ? 'Navigare' : 'Navigation',
          setupComplete: ref.watch(profileProvider.select((p) => p.isComplete)),
          emergencyHold: ref.watch(emergencyHoldProvider),
          child: Stack(children: [?child, const ToastLayer()]),
        );
      },
    );
  }
}

class _Signal extends ChangeNotifier {
  void ping() => notifyListeners();
}

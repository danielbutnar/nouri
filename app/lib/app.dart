import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'design/design.dart';
import 'features/chat_me/me_state.dart';
import 'features/chat_me/safety_state.dart';
import 'features/onboarding/profile_state.dart';
import 'platform/notifications/reminder_delivery.dart';
import 'platform/push/push_controller.dart';
import 'router.dart';
import 'shell/app_shell.dart';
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

  @override
  void initState() {
    super.initState();
    _router.routerDelegate.addListener(_onNavigated);
    // Reminder notifications on Android and desktop (platform/notifications);
    // nothing on the web, where reminders stay in-app.
    ref.read(reminderDeliveryProvider);
  }

  void _onNavigated() => ref.read(toastProvider.notifier).onNavigated();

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
      if (!holds || was == true) return;
      if (_router.state.matchedLocation != Routes.emergency) _router.push(Routes.emergency);
    });
    // A tap on a reminder notification opens Today, where its banner is.
    ref.listen(notificationTapsProvider, (_, _) => _router.go(Routes.today));
    // A tap on a web push reminder (platform/push): Today, or the add sheet for "Add a meal".
    ref.listen(pushNavigationProvider, (_, next) {
      if (next != null) _router.go(next.location);
    });
    final romanian = ref.watch(settingsProvider.select((s) => s.language)) == Language.romanian;
    return MaterialApp.router(
      title: 'Nouri',
      debugShowCheckedModeBanner: false,
      theme: _theme,
      // The mockup hides scrollbars on every scroll area (`scrollbar-width: none`).
      scrollBehavior: const MaterialScrollBehavior().copyWith(scrollbars: false),
      routerConfig: _router,
      // Phone, tablet or desktop frame around every screen (responsive_frame.dart).
      builder: (context, child) => ResponsiveFrame(
        router: _router,
        tabs: romanian ? shellTabsRomanian : shellTabs,
        addLabel: romanian ? 'Adaugă o masă' : 'Add a meal',
        navigationLabel: romanian ? 'Navigare' : 'Navigation',
        setupComplete: ref.watch(profileProvider.select((p) => p.isComplete)),
        emergencyHold: ref.watch(emergencyHoldProvider),
        child: Stack(children: [?child, const ToastLayer()]),
      ),
    );
  }
}

class _Signal extends ChangeNotifier {
  void ping() => notifyListeners();
}

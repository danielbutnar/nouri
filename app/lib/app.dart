import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'design/design.dart';
import 'features/chat_me/safety_state.dart';
import 'features/onboarding/profile_state.dart';
import 'router.dart';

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
    // A level-3 red flag holds the emergency screen (0003 part 2). Open it
    // wherever the person is: the hold can be set by a reply that arrives
    // after they left the chat. Pushed, so the page under it stays.
    ref.listen(emergencyHoldProvider, (was, holds) {
      if (!holds || was == true) return;
      if (_router.state.matchedLocation != Routes.emergency) _router.push(Routes.emergency);
    });
    return MaterialApp.router(
      title: 'Nouri',
      debugShowCheckedModeBanner: false,
      theme: _theme,
      // The mockup hides scrollbars on every scroll area (`scrollbar-width: none`).
      scrollBehavior: const MaterialScrollBehavior().copyWith(scrollbars: false),
      routerConfig: _router,
      builder: (context, child) => Stack(children: [?child, const ToastLayer()]),
    );
  }
}

class _Signal extends ChangeNotifier {
  void ping() => notifyListeners();
}

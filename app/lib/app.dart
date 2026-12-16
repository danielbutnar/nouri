import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'design/design.dart';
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
  late final GoRouter _router = createRouter(initialLocation: widget.initialLocation);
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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

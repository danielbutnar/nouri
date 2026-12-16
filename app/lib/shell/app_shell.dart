// The tab shell: the current tab's screen above the tab bar. Shared file:
// owned by the lead.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../design/design.dart';
import '../features/chat_me/me_state.dart';
import '../router.dart';

const _tabs = [
  NouriTabItem(icon: NouriIcons.today, label: 'Today'),
  NouriTabItem(icon: NouriIcons.plan, label: 'Plan'),
  NouriTabItem(icon: NouriIcons.shop, label: 'Shop'),
  NouriTabItem(icon: NouriIcons.me, label: 'Me'),
];

/// The tab labels in Romanian (Me, "Language"); the rest of the app follows
/// with the full translation.
const _tabsRomanian = [
  NouriTabItem(icon: NouriIcons.today, label: 'Azi'),
  NouriTabItem(icon: NouriIcons.plan, label: 'Plan'),
  NouriTabItem(icon: NouriIcons.shop, label: 'Listă'),
  NouriTabItem(icon: NouriIcons.me, label: 'Eu'),
];

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(settingsProvider.select((s) => s.language));
    return Scaffold(
      body: Stack(
        children: [
          // Screens end at the bar's top edge (mockup: `bottom: 90px`).
          Positioned.fill(bottom: NouriTabBar.barHeight(context), child: shell),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: NouriTabBar(
              tabs: language == Language.romanian ? _tabsRomanian : _tabs,
              currentIndex: shell.currentIndex,
              onSelect: (index) => shell.goBranch(index, initialLocation: index == shell.currentIndex),
              onAdd: () => context.go(Routes.add(Routes.tabs[shell.currentIndex])),
            ),
          ),
        ],
      ),
    );
  }
}

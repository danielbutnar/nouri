// Every route of the app, one per mockup screen. Shared file: owned by the
// lead, not by a feature agent. Feature agents navigate with these paths:
//   tabs and their sheets: context.go(Routes.planLength)
//   full-screen pages:     context.push(Routes.recipe('fasole'))
// Full-screen pages and sheets sit on the root navigator, above the tab bar.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'design/design.dart';
import 'features/chat_me/chat_screen.dart';
import 'features/chat_me/emergency_screen.dart';
import 'features/chat_me/household_screen.dart';
import 'features/chat_me/me_screen.dart';
import 'features/chat_me/safe_screen.dart';
import 'features/chat_me/safety_state.dart';
import 'features/plan_recipe/cook_screen.dart';
import 'features/plan_recipe/plan_length_sheet.dart';
import 'features/plan_recipe/plan_screen.dart';
import 'features/plan_recipe/recipe_screen.dart';
import 'features/plan_recipe/swap_sheet.dart';
import 'features/shop/shop_screen.dart';
import 'features/today_log/add_sheet.dart';
import 'features/today_log/camera_screen.dart';
import 'features/today_log/guess_screen.dart';
import 'features/today_log/learned_screen.dart';
import 'features/today_log/portion_screen.dart';
import 'features/today_log/today_screen.dart';
import 'shell/app_shell.dart';

abstract final class Routes {
  // Tabs, in tab-bar order.
  static const today = '/today';
  static const plan = '/plan';
  static const shop = '/shop';
  static const me = '/me';
  static const tabs = [today, plan, shop, me];

  /// The Add sheet over a tab: `/today/add`, `/plan/add`, ...
  static String add(String tab) => '$tab/add';

  // Photo logging flow.
  static const camera = '/log/camera';
  static const guess = '/log/guess';
  static const portion = '/log/portion';
  static const learned = '/log/learned';

  // Plan sheets.
  static const planLength = '/plan/length';
  static String swap(int day, MealSlot slot) => '/plan/swap/$day/${slot.name}';

  // Recipes.
  static String recipe(String dishId) => '/recipe/$dishId';
  static String cook(String dishId) => '/recipe/$dishId/cook';

  // Chat, safety and household.
  static const chat = '/chat';
  static const emergency = '/emergency';
  static const safe = '/safe';
  static const household = '/household';
}

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

GoRoute _addSheet() => GoRoute(
  path: 'add',
  parentNavigatorKey: _rootKey,
  pageBuilder: (context, state) => SheetPage(key: state.pageKey, child: const AddSheet()),
);

GoRoute _page(String path, Widget Function(GoRouterState state) build) =>
    GoRoute(path: path, parentNavigatorKey: _rootKey, builder: (context, state) => build(state));

GoRouter createRouter({String initialLocation = Routes.today}) => GoRouter(
  navigatorKey: _rootKey,
  initialLocation: initialLocation,
  // While an emergency holds (0003), every address leads to the emergency
  // screen: a reload or a typed address cannot skip it. The hold is stored
  // on the device (safety_state.dart).
  redirect: (context, state) =>
      ProviderScope.containerOf(context).read(emergencyHoldProvider) && state.matchedLocation != Routes.emergency
      ? Routes.emergency
      : null,
  routes: [
    GoRoute(path: '/', redirect: (_, _) => Routes.today),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: Routes.today, builder: (_, _) => const TodayScreen(), routes: [_addSheet()]),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.plan,
              builder: (_, _) => const PlanScreen(),
              routes: [
                _addSheet(),
                GoRoute(
                  path: 'length',
                  parentNavigatorKey: _rootKey,
                  pageBuilder: (_, state) => SheetPage(key: state.pageKey, child: const PlanLengthSheet()),
                ),
                GoRoute(
                  path: 'swap/:day/:slot',
                  parentNavigatorKey: _rootKey,
                  pageBuilder: (_, state) => SheetPage(
                    key: state.pageKey,
                    child: SwapSheet(
                      day: int.parse(state.pathParameters['day']!),
                      slot: MealSlot.values.byName(state.pathParameters['slot']!),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: Routes.shop, builder: (_, _) => const ShopScreen(), routes: [_addSheet()]),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: Routes.me, builder: (_, _) => const MeScreen(), routes: [_addSheet()]),
          ],
        ),
      ],
    ),
    _page(Routes.camera, (_) => const CameraScreen()),
    _page(Routes.guess, (_) => const GuessScreen()),
    _page(Routes.portion, (_) => const PortionScreen()),
    _page(Routes.learned, (_) => const LearnedScreen()),
    GoRoute(
      path: '/recipe/:dishId',
      parentNavigatorKey: _rootKey,
      builder: (_, state) => RecipeScreen(dishId: state.pathParameters['dishId']!),
      routes: [
        GoRoute(
          path: 'cook',
          parentNavigatorKey: _rootKey,
          builder: (_, state) => CookScreen(dishId: state.pathParameters['dishId']!),
        ),
      ],
    ),
    _page(Routes.chat, (_) => const ChatScreen()),
    GoRoute(
      path: Routes.emergency,
      parentNavigatorKey: _rootKey,
      builder: (_, _) => const EmergencyScreen(),
      // PopScope stops the system back; this also stops the browser's.
      onExit: (context, _) => !ProviderScope.containerOf(context).read(emergencyHoldProvider),
    ),
    _page(Routes.safe, (_) => const SafeScreen()),
    _page(Routes.household, (_) => const HouseholdScreen()),
  ],
);

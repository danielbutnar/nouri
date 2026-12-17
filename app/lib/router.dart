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
import 'features/chat_me/chat_state.dart';
import 'features/ai/ai_helper_screen.dart';
import 'features/chat_me/emergency_screen.dart';
import 'features/chat_me/household_screen.dart';
import 'features/chat_me/me_screen.dart';
import 'features/chat_me/safe_screen.dart';
import 'features/chat_me/safety_state.dart';
import 'features/conditions/adapts_screen.dart';
import 'features/conditions/approach_preview_screen.dart';
import 'features/conditions/conditions_flags.dart';
import 'features/food_prefs/food_screens.dart';
import 'features/habits/habit_screen.dart';
import 'features/household/join_screen.dart';
import 'features/household/pending_invite.dart';
import 'features/food_prefs/widgets/food_picker.dart';
import 'features/onboarding/answers_screen.dart';
import 'features/onboarding/profile_state.dart';
import 'features/onboarding/setup_flow.dart';
import 'features/onboarding/setup_restore.dart';
import 'features/onboarding/setup_screen.dart';
import 'features/onboarding/steps/about_steps.dart';
import 'features/plan_recipe/cook_screen.dart';
import 'features/plan_recipe/plan_length_sheet.dart';
import 'features/plan_recipe/plan_screen.dart';
import 'features/plan_recipe/recipe_screen.dart';
import 'features/plan_recipe/swap_sheet.dart';
import 'features/reminders/reminders_screen.dart';
import 'features/shop/shop_screen.dart';
import 'features/shop/stores_screen.dart';
import 'features/today_log/add_sheet.dart';
import 'features/today_log/camera_screen.dart';
import 'features/today_log/guess_screen.dart';
import 'features/today_log/learned_screen.dart';
import 'features/today_log/portion_screen.dart';
import 'features/today_log/recall_screen.dart';
import 'features/today_log/today_screen.dart';
import 'features/today_log/water_screen.dart';
import 'shell/app_shell.dart';

abstract final class Routes {
  // Tabs, in tab-bar order.
  static const today = '/today';
  static const plan = '/plan';
  static const shop = '/shop';
  static const me = '/me';
  static const tabs = [today, plan, shop, me];

  /// Me, scrolled to its Account group (sign-in): where "sign in first (Me › Account)" sends the person (review
  /// round 4: Me opened at the top, about two screens above the sign-in rows).
  static const meAccount = '$me?at=account';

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

  /// Joining a household from an invite link (`…/#/join/{code}`, phase 5).
  static String join(String code) => '/join/$code';

  // Me › Stores (also from Shop) and Today › Water.
  static const stores = '/stores';
  static const water = '/water';

  // Me › Reminders.
  static const reminders = '/reminders';

  // Me › AI helper (phase 4).
  static const aiHelper = '/ai';

  /// The current habit's plan builder; [cue] starts it ("feel tired").
  static String habit({String? cue}) => cue == null ? '/habit' : '/habit?cue=${Uri.encodeQueryComponent(cue)}';

  /// "Yesterday, roughly": a short recall of yesterday's meals.
  static const recall = '/recall';

  // Food preferences (Me).
  static const food = '/food';
  static const foodAvoid = '/food/avoid';
  static String foodGroup(String groupId) => '/food/group/$groupId';

  // First-run setup (0002 #5), one route per step; `edit` opens one step
  // from Me › Your answers.
  static String setup(SetupStep step, {bool editing = false}) => '/setup/${step.name}${editing ? '?edit=1' : ''}';
  static String setupTooYoung({bool editing = false}) => '/setup/too-young${editing ? '?edit=1' : ''}';
  static const answers = '/answers';

  // Me › How Nouri adapts to you, and one approach's preview (0015). Only
  // reachable when this build switches on an approach the person reported
  // (conditions_flags.dart); otherwise every address under it leads to Me.
  static const adapts = '/adapts';
  static String adaptsPreview(Condition condition) => '/adapts/${condition.name}';
}

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

GoRoute _addSheet() => GoRoute(
  path: 'add',
  parentNavigatorKey: _rootKey,
  pageBuilder: (context, state) => SheetPage(key: state.pageKey, child: const AddSheet()),
);

GoRoute _page(String path, Widget Function(GoRouterState state) build) =>
    GoRoute(path: path, parentNavigatorKey: _rootKey, builder: (context, state) => build(state));

/// Every pushed page (Reminders, chat, a recipe, Household, ...) shows its
/// own address in the browser, so a reload or a bookmark opens that page
/// again rather than the tab under it. The page's Back then falls back to
/// its tab (`context.canPop() ? context.pop() : context.go(<tab>)`).
/// Reloading inside the photo steps opens that step from the start of the
/// photo: nothing is logged until the person confirms again. The emergency
/// screen stays unskippable: while it holds, every address redirects to it
/// (see [_redirect]) and leaving it is refused ([GoRoute.onExit]).
GoRouter createRouter({String initialLocation = Routes.today, Listenable? refreshListenable}) {
  GoRouter.optionURLReflectsImperativeAPIs = true;
  return _createRouter(initialLocation: initialLocation, refreshListenable: refreshListenable);
}

GoRouter _createRouter({required String initialLocation, Listenable? refreshListenable}) => GoRouter(
  navigatorKey: _rootKey,
  initialLocation: initialLocation,
  refreshListenable: refreshListenable,
  redirect: (context, state) => _redirect(ProviderScope.containerOf(context), state),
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
            GoRoute(
              path: Routes.me,
              builder: (_, state) => MeScreen(focusAccount: state.uri.queryParameters['at'] == 'account'),
              routes: [_addSheet()],
            ),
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
    _page('/join/:code', (state) => JoinScreen(code: state.pathParameters['code']!)),
    _page(Routes.stores, (_) => const StoresScreen()),
    _page(Routes.water, (_) => const WaterScreen()),
    _page(Routes.reminders, (_) => const RemindersScreen()),
    _page(Routes.aiHelper, (_) => const AiHelperScreen()),
    _page('/habit', (state) => HabitScreen(cue: state.uri.queryParameters['cue'])),
    _page(Routes.recall, (_) => const RecallScreen()),
    _page(Routes.food, (_) => const FoodPreferencesScreen()),
    _page(Routes.foodAvoid, (_) => const FoodPreferencesScreen(initialMode: FoodPickerMode.avoid)),
    _page('/food/group/:groupId', (state) => FoodGroupScreen(groupId: state.pathParameters['groupId']!)),
    _page('/setup/too-young', (state) => TooYoungScreen(editing: _editing(state))),
    _page('/setup/:step', (state) {
      final step = SetupStep.values.asNameMap()[state.pathParameters['step']] ?? SetupStep.language;
      return SetupScreen(key: ValueKey(state.uri.toString()), step: step, editing: _editing(state));
    }),
    _page(Routes.answers, (_) => const AnswersScreen()),
    _page(Routes.adapts, (_) => const AdaptsScreen()),
    _page(
      '/adapts/:condition',
      (state) => ApproachPreviewScreen(condition: Condition.values.byName(state.pathParameters['condition']!)),
    ),
  ],
);

bool _editing(GoRouterState state) => state.uri.queryParameters['edit'] == '1';

/// Where an address really leads.
/// - While an emergency holds (0003), every address leads to the emergency
///   screen: a reload or a typed address cannot skip it. The hold is stored
///   on the device (safety_state.dart).
///   Without a hold the emergency address leads to Today: only a red flag
///   ([openEmergency]) starts one.
/// - While a safety pause is on, the plan builder (/habit) leads to Today.
/// - Until setup is finished, every address leads to setup (the food pages
///   it opens stay reachable), so the app never runs on someone else's
///   defaults. Once it is finished, setup opens only to change an answer.
///   A join link opened before then is kept and opened when setup ends.
///   While the birth date is missing, no later step opens (audit FSD-1).
String? _redirect(ProviderContainer container, GoRouterState state) {
  final location = state.matchedLocation;
  if (container.read(emergencyHoldProvider)) return location == Routes.emergency ? null : Routes.emergency;
  final inSetup = location.startsWith('/setup/');
  final step = inSetup ? SetupStep.values.asNameMap()[location.substring('/setup/'.length)] : null;
  // Start and Account exist only in a build with accounts (S5.1): elsewhere they lead to Welcome and You're set.
  if (!container.read(setupAccountsProvider)) {
    if (step == SetupStep.start) return Routes.setup(SetupStep.welcome);
    if (step == SetupStep.account) return Routes.setup(SetupStep.done);
  }
  // Setup is done only on this phone's own "Start using Nouri": a restored profile's completedOn does not count
  // while a setup with an account is under way here (S5.6, design review R1).
  if (!container.read(setupDoneProvider)) {
    // A household join link is kept through setup and opened once it is finished (F3).
    keepInviteFromLocation(container, location);
    if (!inSetup && !location.startsWith('/food')) return setupStartFor(container);
    // No step after the birth date opens without one (audit pre-pass FSD-1): the browser's back button, a typed
    // address or a reload after the under-16 screen lands on the birth date, never on Consent or You're set.
    final birthDate = container.read(profileProvider).birthDate;
    if (step != null && step.index > SetupStep.birthDate.index && birthDate == null) {
      return Routes.setup(SetupStep.birthDate);
    }
    return null;
  }
  if (inSetup && !_editing(state)) return pendingJoinLocation(container) ?? Routes.today;
  // No hold, no emergency: a typed address, a bookmark or the browser's
  // history after "I'm safe now" must not make one up.
  if (location == Routes.emergency) return Routes.today;
  if (location == Routes.adapts || location.startsWith('${Routes.adapts}/')) return _adaptsRedirect(container, state);
  // While a safety pause is on (0003 part 2.1), goals stay paused: the plan
  // builder does not open, so no new goal plan can be set (round 3, finding
  // L). Today's plan card says it is paused.
  if (location == '/habit' && container.read(safetyPauseProvider)) return Routes.today;
  // The AI helper only reads typed chat, so its page opens only where
  // typing exists (review finding 9/18): in the family build it leads to Me.
  if (location == Routes.aiHelper && !container.read(chatTypingProvider)) return Routes.me;
  return null;
}

/// The approach screens open only for an approach this build switches on
/// and the person reported, under consent (0015 decision 6): in the family
/// build every such address leads to Me.
String? _adaptsRedirect(ProviderContainer container, GoRouterState state) {
  final available = container.read(availableConditionsProvider);
  if (available.isEmpty) return Routes.me;
  final name = state.pathParameters['condition'];
  if (name == null) return null;
  final condition = Condition.values.asNameMap()[name];
  return condition != null && available.contains(condition) ? null : Routes.adapts;
}

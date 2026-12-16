# Features: who owns what

Four feature agents build mockup A's screens in parallel on top of the
foundation. Each agent edits **only the files it owns**. Every screen starts
as a placeholder file marked `// PLACEHOLDER. OWNER: <agent>`; replace the
whole file, keep the class name and constructor the router uses.

The design reference is `docs/design/v2/A/A-Warm-editorial.dc.html` (markup
and the `DCLogic` state and copy at the bottom), with screenshots in
`docs/design/v2/A/reference/`. Copy exact values; every colour, size, radius
and shadow already has a token in `lib/design/`.

## today_log

| File | Class | Route |
|---|---|---|
| `today_log/today_screen.dart` | `TodayScreen` | `/today` |
| `today_log/add_sheet.dart` | `AddSheet` | `/today/add` (also `/plan/add`, `/shop/add`, `/me/add`) |
| `today_log/camera_screen.dart` | `CameraScreen` | `/log/camera` |
| `today_log/guess_screen.dart` | `GuessScreen` | `/log/guess` |
| `today_log/portion_screen.dart` | `PortionScreen` | `/log/portion` |
| `today_log/learned_screen.dart` | `LearnedScreen` | `/log/learned` |
| `today_log/water_screen.dart` | `WaterScreen` | `/water` (from Today's water card) |
| `packages/engine/lib/src/hydration.dart` and `test/hydration_test.dart` | | |
| `packages/engine/lib/src/portions.dart` and `test/portions_test.dart` | | |

## plan_recipe

| File | Class | Route |
|---|---|---|
| `plan_recipe/plan_screen.dart` | `PlanScreen` | `/plan` |
| `plan_recipe/plan_length_sheet.dart` | `PlanLengthSheet` | `/plan/length` |
| `plan_recipe/swap_sheet.dart` | `SwapSheet(day:, slot:)` | `/plan/swap/:day/:slot` |
| `plan_recipe/recipe_screen.dart` | `RecipeScreen(dishId:)` | `/recipe/:dishId` |
| `plan_recipe/cook_screen.dart` | `CookScreen(dishId:)` | `/recipe/:dishId/cook` |
| `packages/engine/lib/src/scaling.dart`, `plan.dart` and their tests | | |

## shop

| File | Class | Route |
|---|---|---|
| `shop/shop_screen.dart` | `ShopScreen` | `/shop` |
| `shop/stores_screen.dart` | `StoresScreen`, `StorePickerSheet` | `/stores` (Me › Stores, Shop › Add a store) |
| `packages/engine/lib/src/shopping.dart` and `test/shopping_test.dart` | | |

## chat_me

| File | Class | Route |
|---|---|---|
| `chat_me/chat_screen.dart` | `ChatScreen` | `/chat` |
| `chat_me/emergency_screen.dart` | `EmergencyScreen` | `/emergency` |
| `chat_me/safe_screen.dart` | `SafeScreen` | `/safe` |
| `chat_me/me_screen.dart` | `MeScreen` | `/me` |
| `chat_me/household_screen.dart` | `HouseholdScreen` | `/household` |

## Rules for every agent

- **New files:** add them inside your own folder (`features/<yours>/`,
  including a `widgets/` subfolder for screen parts) and your own test folder
  (`app/test/features/<yours>/`). Feature state goes in
  `features/<yours>/<name>_state.dart` as Riverpod providers.
- **Shared files are owned by nobody else:** `lib/router.dart`,
  `lib/app.dart`, `lib/main.dart`, `lib/shell/`, `lib/design/` (tokens,
  typography, theme, icons, illustrations, widgets), `lib/data/`,
  `lib/common/`, `lib/features/placeholder.dart`, `app/pubspec.yaml`,
  `packages/engine/lib/engine.dart` and `src/models/`, the root
  `pubspec.yaml`, `tool/`, `.github/`, and
  `app/test/goldens/screens_golden_test.dart` plus `app/test/support/`.
  If you need a change there (a new token, a shared widget variant, a model
  field, a dependency), ask the lead instead of editing.
- **Goldens:** your screens' PNGs in `app/test/goldens/` are yours to
  regenerate: `flutter test --update-goldens test/goldens --plain-name today`.
- **Numbers come from the engine** (0005). Screens format them
  (`lib/common/format.dart`) but never compute them.
- **Navigation:** use the `Routes` helpers. Tabs and sheets with
  `context.go(...)`; full-screen pages with `context.push(...)`; Back on a
  page is `context.canPop() ? context.pop() : context.go(<tab>)`.
- **Toasts:** `ref.read(toastProvider.notifier).show(text, bottom: ToastOffset.today)`
  (offsets per screen in `ToastOffset`).
- **Delete the placeholder import** once your screens no longer use
  `features/placeholder.dart`; the lead deletes that file when all four are done.

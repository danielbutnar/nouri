# 04. Design system options for Flutter (late 2026)

For decision [0011](../../docs/decisions/0011-design.md). Written 2026-12-16.

**Scope.** The design-system choices for Nouri's Flutter app as of December 2026:
- Material 3 and the newer Material 3 Expressive.
- Cupertino and adaptive widgets.
- Fully custom design systems.
- Theming tokens, dynamic colour, typography, motion and haptics.
- How each one looks and behaves on an iPhone through Flutter web and an installed web app (PWA). This is Daniel's iPhone path (0010).
- Web performance and bundle size.
- Chart libraries and their licences.

**Output:** three options with trade-offs for a solo developer.

**Already decided, so not re-argued here** (0001, 0002, 0003, 0005, 0009, 0010, 0012):
- Flutter, one codebase.
- iPhone through the web app for now.
- Local-first storage, with Firebase on the Spark (free) plan.
- Numbers on or off, chosen at onboarding.
- A 5-of-7 ring, not streaks.
- One-tap "Not today".
- No-guilt lapse screens.
- The level-3 emergency is a hard-stop screen (112).
- A daily prompt budget: 0012 set at most 1 a day; Daniel's audit answer B (research/decision-audit/README.md §5, 2026-12-16) lets the user choose 0–3 a day (default 1), with 0012's no-nagging rules unchanged. *(Corrected by verifier.)*
- The LLM talks; the rule engine decides.

**Related files:**
- [01](01-screens-flows.md): screens and navigation.
- [02](02-logging-numbers-feedback.md): logging and display rules, for example L7 "food is never coloured good/bad after it is eaten".
- [03](03-accessibility-language.md): accessibility and Romanian typography.

This file does not repeat their evidence. It covers only what the design *system* must do to support them.

**How this file was made (2026-12-16).**
- **Docs and pages opened directly:**
  - docs.flutter.dev pages. Each states "reflects Flutter 3.50" and has its own "last updated" date, given below.
  - pub.dev package pages, as of 2026-12-16.
  - Apple's web-push documentation, through its JSON endpoint.
  - Firebase's pricing-plan page, in its Markdown form.
- **Flutter source code read:** framework and web engine, `master` branch on raw.githubusercontent.com, and the Flutter 3.50.3 SDK.
- **Measured myself:** I installed the **Flutter 3.50.3 stable SDK** (released 2026-12-10) in the container and built two test apps for the web. All bundle sizes below are my measurements.
- **Blocked by this session's network:** flutter.dev (blog), api.flutter.dev, webkit.org (later opened by the verifier), developer.mozilla.org, caniuse.com, syncfusion.com, heise.de, w3.org and the GitHub API. Claims that rely on those come from search-result summaries and are marked **unverified**.

**Grades** (same scale as research/behaviour/README.md):
- **A** = meta-analyses of RCTs.
- **B** = RCTs or strong, consistent studies.
- **C** = observational work, expert opinion, platform documentation, source code, my own measurements, or a Nouri design choice.

Almost everything here is **C** by nature. A design-system choice is an engineering decision, and **no trial compares Material vs Cupertino vs custom design systems on health-app outcomes**. I found none, and none of the earlier Nouri files cite one. So the grade mostly tells you *how directly* I checked a fact:
- **Opened:** I read the page myself.
- **Source:** I read the code.
- **Measured:** I built it and measured it.
- **Unverified:** I saw only a search summary.

---

## Summary

1. **Flutter's design libraries moved out of the SDK this year.**
   - Since Flutter 3.50 (11 Nov 2026), `package:flutter/material.dart` and `cupertino.dart` are **formally deprecated**. They are replaced by the pub.dev packages `material_ui` (now 1.14.0) and `cupertino_ui` (now 1.1.8). Both are BSD-3 and published by flutter.dev.
   - `flutter create` already generates `import 'package:material_ui/material_ui.dart'`.
   - Nouri starts on the packages from day one, so it has nothing to migrate (C, opened + measured).
2. **Material 3 is mature. Material 3 Expressive (M3E) is partial and labelled "under development".** `material_ui` 1.14.0 has:
   - an M3E style variant;
   - M3E buttons and FAB;
   - shape morphing;
   - spring motion tokens;
   - `Typography.material2025`.

   The source says: *"Material 3 Expressive support is under development. Apps or components that opt into this variant may see visual changes as more Expressive features get added."*

   **There is no official Liquid Glass (iOS 26) look in `cupertino_ui`.** The community packages for it wrap **native** iOS views, so they **cannot run in a web build** (C).
3. **On an iPhone, Nouri will look like whatever Nouri draws.** Flutter web paints everything itself on a canvas:
   - No native iOS controls.
   - No San Francisco font (its licence restricts it to Apple platforms, so it cannot be bundled).
   - No WebKit native scrolling. Flutter *simulates* iOS bounce physics: on iPhone Safari it detects iOS, and its scroll code then picks bouncing physics.
   - No haptics: Flutter web maps `HapticFeedback` to `navigator.vibrate`, which iOS Safari does not support (MDN browser-compat-data: `safari_ios` `version_added: false`; checked by verifier).

   So "looks native on iPhone" is out of reach for the web path whatever we pick. That undercuts the main reason for an adaptive Cupertino design (C, source + opened).
4. **Measured cost of the iPhone path.** A minimal Material app plus three fl_chart charts, built with `--wasm`:
   - **iPhone Safari:** about **3.6 MB gzip** on first load. Safari is not on Flutter's default Wasm allow-list, so it gets the JavaScript build plus the full 2.9 MB CanvasKit renderer.
   - **Android Chrome:** about **2.2 MB** (Wasm + Skwasm).
   - **fl_chart added about nothing** to the app code.

   After the first load, a service worker can cache everything (C, measured).
5. **Three web-platform gaps belong in the design decision, not later:**
   - **(a) Offline.** Flutter **no longer generates an offline service worker**. Offline (a 0010 requirement) needs our own, for example with Workbox.
   - **(b) Accessibility.** Web semantics are **off by default**. Call `ensureSemantics()` (see also file 03).
   - **(c) Daily prompt on iPhone.** Web push on iPhone works **only for Home Screen web apps (iOS 16.4+)**, needs a tap to grant permission, and needs a **server to send the push**. Cloud Functions need the Blaze plan (Firebase Functions FAQ: *"Cloud Functions for Firebase requires that your project be on the Blaze pricing plan"*), while 0009 fixed Spark. **Daniel has decided (audit answer B, 2026-12-16): a free Cloudflare Worker sends the web push.** The design must still cover the time before install and permission, when prompts can only be in-app (C, opened). *(Corrected by verifier: was "ambiguous, needs an owner decision".)*
6. **Recommendation: Option A, "Material 3 core, Nouri skin".**
   - `material_ui` widgets with plain M3 (M3E opt-in later, per component).
   - A small Nouri token layer through `ThemeExtension`.
   - One look on every platform.
   - The automatic platform adaptations Flutter gives for free: bounce scroll, iOS back-swipe, `.adaptive` switches.
   - Bundled OFL fonts and a self-hosted engine (no Google CDN calls).
   - fl_chart (MIT) behind a Nouri chart wrapper that adds a text alternative.

   Option B (full adaptive Material + Cupertino) roughly doubles the UI testing for little gain on the web path. Option C (fully custom) is the most distinctive, but costs months a solo developer does not have (C, design choice).

---

## Part A. Findings

### A1. State of Flutter and its design libraries (December 2026)

| # | Finding | Grade, currency | Source |
|---|---|---|---|
| A1.1 | Current stable is **Flutter 3.50.3**, released 2026-12-10. Earlier stable releases: 3.50.0 (2026-11-11), 3.47 (2026-08-12), 3.44 (2026-05-18), 3.41 (2026-02-11). | C, opened (Dec 2026) | [F1], [F2] |
| A1.2 | Material and Cupertino are now standalone packages. *"Starting in Flutter 3.47, developers could opt in to these packages ahead of the formal deprecation of the in-framework design libraries in Flutter 3.50."* Contributions to the in-SDK libraries were frozen from 3.44. The page says the packages can ship on their own schedule *"(planned for weekly releases), without requiring a full Flutter SDK upgrade"* (quote corrected by verifier). There is no removal date for the old libraries. Migration: `dart fix --apply --code=migrate_design_widgets`. There is a temporary `MaterialUiCompatibilityBridge` for dependencies that still import the old library. | C, opened (page updated 2026-12-10) | [F3] |
| A1.3 | `material_ui` 1.14.0: flutter.dev verified publisher, BSD-3-Clause, 5.93 M downloads, published about 2026-12-14. `cupertino_ui` 1.1.8: flutter.dev, BSD-3-Clause, published about 2026-12-08. | C, opened | [P1], [P2] |
| A1.4 | `flutter create` on 3.50.3 already generates `import 'package:material_ui/material_ui.dart'` and adds `material_ui` to `pubspec.yaml`. | C, measured | own build |
| A1.5 | The Flutter team says official Material 3 Expressive and Liquid Glass implementations are "underway". The team blog post was blocked, and the search summary cites it. | C, **unverified** | [S1] |

### A2. Material 3 and Material 3 Expressive in `material_ui`

| # | Finding | Grade, currency | Source |
|---|---|---|---|
| A2.1 | **M3E is opt-in and partial.** `ThemeData` has `enum StyleVariant { material3, material3Expressive }`. The code comment says: *"Material 3 Expressive support is under development. Apps or components that opt into this variant may see visual changes as more Expressive features get added."* | C, source (material_ui 1.14.0) | [P1] source |
| A2.2 | What M3E covers so far, from the changelog:<br>- 1.5.0: IconButton.<br>- 1.8.0: shape catalogue and shape morphing (`RoundedPolygon`, `MaterialShapes`, `MaterialShapeBorder`).<br>- 1.11.0: ElevatedButton, plus `Springs` motion-physics tokens for the standard and expressive schemes.<br>- 1.13.0: Outlined, Filled and Tonal buttons.<br>- 1.14.0: FAB, TextButton, `Typography.material2025` with emphasised styles, and an M3E `LoadingIndicator`.<br>Navigation bars, cards, sheets and lists are not listed yet. | C, opened (changelog to 1.14.0, Dec 2026) | [P1c] |
| A2.3 | **Colour tokens.** `ColorScheme.fromSeed` takes a `dynamicSchemeVariant`. The options are tonalSpot (the default, *"Builds pastel palettes with a low chroma"*), fidelity, monochrome, neutral, vibrant, expressive, content, rainbow and fruitSalad (fruitSalad added by verifier). It also takes a `contrastLevel` for higher-contrast schemes. Every widget reads named roles (primary, surface, error and so on), so one seed colour gives matching light and dark themes. | C, source | [P1] source |
| A2.4 | **Touch targets.** Material uses `kMinInteractiveDimension = 48.0`; Cupertino uses `kMinInteractiveDimensionCupertino = 44.0`. Both are above WCAG 2.2's 24 × 24 CSS px minimum (see 03 A1.3–A1.4). | C, source | SDK 3.50.3; `cupertino_ui` 1.1.8 |
| A2.5 | **Custom tokens.** Material themes can carry app-specific tokens through `ThemeExtension<T>` (present in `material_ui` `theme_data.dart`). This is how Nouri can add its own tokens on top of the Material roles, for example `emergency`, `ringFill` and `neutralDataInk`. | C, source | [P1] source |
| A2.6 | **Community theming helper.** `flex_color_scheme` 9.0.0 (BSD-3, 3.25k likes) is built on `material_ui`/`cupertino_ui` and needs Flutter 3.47 or later. It is useful for generating a complete M3 theme, but it adds a large API to learn. | C, opened | [P3] |
| A2.7 | Third-party M3E packages exist, for example `m3_expressive`, `material_3_expressive` and `material_expressive_ui`. They are unofficial, with mixed maintenance, and they duplicate work that `material_ui` is now absorbing. | C, **unverified** (search summary) | [S1] |

### A3. Cupertino and "adaptive"

| # | Finding | Grade, currency | Source |
|---|---|---|---|
| A3.1 | The Cupertino docs describe widgets with "a similar look and feel to iOS". They say nothing about iOS 26 or Liquid Glass. A search summary links Liquid Glass to Flutter issue #170310; the verifier re-opened the iOS-latest page (updated 2026-05-05) and the Cupertino page (2026-09-29) and **neither mentions the issue or Liquid Glass**, so the link comes from search only. Issue status not checked (GitHub blocked). | C, opened (2026-09-29) + **unverified** issue link and status | [F4], [S2] |
| A3.2 | Community Liquid Glass packages (`cupertino_native_better`, `liquid_glass_native`, `cupertino_native_ui`, `ios_liquid_glass_effect`) mostly wrap **native** SwiftUI/UIKit views. `Liquidum` is a Flutter-drawn imitation that needs Impeller. **None of the native ones can run in a Flutter web build**, because there is no UIKit in a browser. | C, **unverified** (search summary; web limitation inferred) | [S2] |
| A3.3 | What Flutter adapts automatically, whatever design library is used: iOS push and back-swipe transitions; bouncing scroll and momentum stacking on iOS; status-bar tap to scroll to top; platform text-selection behaviour; `.adaptive()` constructors (for example `Switch.adaptive` becomes `CupertinoSwitch` on iOS); `Icons.adaptive`. *"When using the Material package, the typography automatically defaults to the font family appropriate for the platform... iOS uses the San Francisco font."* *"The San Francisco font license limits its usage to software running on iOS, macOS, or tvOS only."* | C, opened (2026-09-29) | [F5] |
| A3.4 | **On the web, Flutter detects iPhone Safari as iOS.** `_platform_web.dart` maps `ui_web.OperatingSystem.iOs → TargetPlatform.iOS`, and `ScrollBehavior.getScrollPhysics` returns bouncing physics for iOS. So iOS-style scrolling and transitions arrive on the iPhone web app without any Cupertino widgets. They are Flutter's simulation, not WebKit's native scroll. | C, source (master, Dec 2026) | [G1], [G2] |
| A3.5 | `flutter_platform_widgets`, the best-known "write once, render Material or Cupertino" wrapper, is **discontinued**: *"No further bug fixes or compatibility updates will be provided."* Version 10.0.1 was published about 11 months ago. An adaptive app would have to write its own wrappers. | C, opened | [P4] |

### A4. Fully custom design systems

| # | Finding | Grade, currency | Source |
|---|---|---|---|
| A4.1 | Flutter can run a design system with no Material at all: `WidgetsApp` plus your own widgets. But the text selection, date pickers, dialogs, localisation delegates and much else would have to be rebuilt or borrowed. Even the main non-Material kits depend on `material_ui`. | C, opened | [P5], [P6] |
| A4.2 | `forui` 0.28.1 (MIT + OFL-1.1 for its fonts and icons, 48.8k downloads) is *"minimalistic Flutter widgets for desktop & touch devices... heavily inspired by shadcn/ui"*. It ships a theme builder and a CLI, and depends on `material_ui` and `cupertino_ui`. It is still pre-1.0, so expect breaking changes. | C, opened | [P5] |
| A4.3 | `shadcn_ui` 0.61.2 (MIT, 106k downloads) is *"shadcn/ui ported in Flutter"*. It is pre-1.0 and depends on `material_ui` ^1.11.1. | C, opened | [P6] |
| A4.4 | Both kits port the visual language of a popular web kit. That collides with the instruction **not to copy an existing look**. Nouri would have to re-skin them anyway, which removes most of the time they save. | C, design choice | — |

### A5. Dynamic colour

| # | Finding | Grade, currency | Source |
|---|---|---|---|
| A5.1 | `dynamic_color` 2.1.0 (material.io, Apache-2.0) lists **Android, Linux, macOS and Windows** as supported. On Android 12+ it uses the wallpaper colour. iOS and web are not listed, so **the iPhone web app gets no dynamic colour**. | C, opened | [P7] |
| A5.2 | Implication: with dynamic colour on, Nouri would look different on Daniel's Android phone and his iPhone. Its meaning-carrying colours (the ring, the emergency screen, chart ink) would also shift with the wallpaper. 02 L9 and 03 require meaning never to rest on colour alone, and the emergency screen must be recognisable at once. Keep dynamic colour off, or limit it to decorative surfaces as an opt-in. | C, design choice | 02 L7, L9; 0003 p2 |
| A5.3 | The web engine reads the browser's `prefers-color-scheme` (light/dark), high-contrast setting and text-scale factor, and passes them to Flutter. | C, source | [G3] |

### A6. Typography and fonts

| # | Finding | Grade, currency | Source |
|---|---|---|---|
| A6.1 | **Default web font is Roboto, downloaded from Google unless bundled.** If the app does not bundle a family called Roboto, the web engine loads `${fontFallbackBaseUrl}roboto/v32/KFOmCnqEu92Fr1Me4GZLCzYlKw.woff2`; `fontFallbackBaseUrl` defaults to `https://fonts.gstatic.com/s/` (docs: *"Base URL for fallback fonts when bundled fonts lack glyphs. Defaults to "https://fonts.gstatic.com/s/""*). The code comment says: *"We chose Roboto to match Android."* When building with `--no-web-resources-cdn`, `flutter_tools` copies `Roboto-Regular.ttf` into `assets/fonts/fallback/` so this download is skipped; other glyph-fallback fonts (for example emoji and non-Latin scripts) still come from `fontFallbackBaseUrl`. *(Verifier: the earlier quote "Google Fonts' variable Roboto font" was not found in the source or the docs and was removed; the comment is in `skwasm/skwasm_impl/font_collection.dart` and the URL also in `canvaskit/fonts.dart`.)* | C, source + opened (2026-11-20) | [G4], [F6] |
| A6.2 | The renderer itself (`canvaskit.wasm`/`skwasm.wasm`) is downloaded from `www.gstatic.com` unless you build with `--no-web-resources-cdn`. In my build with that flag the renderer was local, but `main.dart.js` still contained the `fonts.gstatic.com/s/` default for fallback fonts. So **also set `fontFallbackBaseUrl`** to our own host, and check in a network log that no Google request remains. | C, measured + opened (2026-11-30) | own build; [F7] |
| A6.3 | `google_fonts` 9.0.0 (flutter.dev, BSD-3) fetches over HTTP by default (*"ideal for development"*). Bundled assets take priority (*"Useful for offline-first apps"*). It can be configured to disable HTTP fetching completely. | C, opened | [P8] |
| A6.4 | Romanian glyphs: the Roboto fallback that the 3.50.3 build bundles covers ș ț Ș Ț (comma-below, U+0218–U+021B), ă â î, and the legacy cedilla forms. File 03 checked 11 OFL fonts and recommends Atkinson Hyperlegible Next or Noto Sans. | C, measured (fontTools cmap check) | own build; 03 |
| A6.5 | Variable fonts are supported through `FontVariation`, and OpenType features through `FontFeature`. One variable font file covers all weights. | C, opened (2026-11-23) | [F8] |

### A7. Motion

| # | Finding | Grade, currency | Source |
|---|---|---|---|
| A7.1 | Flutter's animation guidance lists implicit animations (*"the easiest animation to implement"*), explicit animations and the `animations` package (container transform, shared axis, fade through). The page does not mention reduced motion. | C, opened (2026-11-23) | [F9] |
| A7.2 | **Reduced motion works on the web.** The web engine listens to `prefers-reduced-motion` and sets both `reduceMotion` and `disableAnimations` (*"There's no distinction on the web between 'reduceMotion' and 'disableAnimations'"*). `MediaQuery.disableAnimations` then reaches every widget, and `AnimationController` shortens non-repeating animations. **Caveat (verifier, SDK `animation_controller.dart`):** repeating animations default to `AnimationBehavior.preserve` and keep running, so looping indicators (for example the M3E `LoadingIndicator`) must be checked by hand. | C, source | [G3]; SDK `media_query.dart`, `animation_controller.dart` |
| A7.3 | M3E adds `Springs` motion tokens (standard and expressive). | C, opened | [P1c] |
| A7.4 | `flutter_animate` 4.5.2 (BSD-3, 1.44 M downloads) was last published about 2 years ago. Its page does not mention reduced motion. fl_chart 1.3.2 has no `disableAnimations` handling (source grep). Wrapping such widgets is our job. | C, opened + source | [P9], [P10] |

### A8. Haptics

| # | Finding | Grade, currency | Source |
|---|---|---|---|
| A8.1 | On Android and native iOS, `HapticFeedback.lightImpact/mediumImpact/heavyImpact/selectionClick` map to the platform feedback generators. Some calls do nothing on older OS levels, for example below Android API 23 or 30. | C, source | [G5] |
| A8.2 | **On the web, Flutter turns every `HapticFeedback` call into `navigator.vibrate(ms)`**, with 10 ms for light impact, 20 ms for medium and 30 ms for heavy. | C, source | [G6] |
| A8.3 | **iOS Safari does not implement `navigator.vibrate`.** Verifier opened MDN browser-compat-data `api/Navigator.json` (main branch, raw.githubusercontent.com, 2026-12-16): `vibrate` → `safari_ios: {version_added: false}`, `safari: {version_added: false}`. A 2026 MDN issue reportedly disputes this (not opened). A workaround toggles a hidden `<input type="checkbox" switch>`, which makes iOS 18+ Safari play a system haptic. It is non-standard and could stop working. | C, opened (BCD data); the switch trick **unverified** | [S3]; BCD |
| A8.4 | Implication: on the iPhone web app, **haptics are silently missing**. Never use a haptic as the only confirmation, for example of a saved log or of "Not today". Treat it as a bonus on Android and a future native iPhone build. | C, design choice | — |

### A9. iPhone through Flutter web and Home Screen install

| # | Finding | Grade, currency | Source |
|---|---|---|---|
| A9.1 | **Renderers.** Flutter web renders through CanvasKit or Skwasm, using WebGL or WebGPU. Release builds compile to JavaScript (`dart2js`) or to Wasm (`--wasm`). The old HTML renderer is no longer mentioned. | C, opened (2026-10-24) | [F10] |
| A9.2 | **Safari gets the JavaScript build by default.** With Flutter 3.50 the Wasm build needs WasmGC, JS String Builtins and Phase 4 exception handling. Chromium 137+ runs Wasm by default. *"Safari 26.2+ (macOS & iOS 26.2+)"* can run it, but `wasmAllowList.webkit` defaults to `false`, so Safari *"falls back to dart2js + CanvasKit"*. Opting in is one config line (`wasmAllowList: { webkit: true }`). Older Safari falls back automatically. | C, opened (2026-11-30) | [F11], [F12] |
| A9.3 | **Offline is not automatic any more.** *"Flutter no longer generates or manages a caching service worker by default (in newer versions, it writes a self-cleaning stub to remove legacy service workers). If your application requires offline support or advanced caching, you need to configure a service worker yourself using standard web tooling or third-party solutions such as Workbox."* `--web-content-hash` writes a `precache_manifest.json` to feed one. My 3.50.3 build confirmed the stub: the generated `flutter_service_worker.js` unregisters itself. | C, opened (2026-11-30) + measured | [F13]; own build |
| A9.4 | **Install.** The generated `manifest.json` already has `"display": "standalone"`, icons and colours. From iOS 26, Safari's "Add to Home Screen" opens *any* site as a web app by default, with an "Open as Web App" toggle. WebKit, "WebKit Features in Safari 26.0" (Sep 15, 2025): *"By default, every website added to the Home Screen opens as a web app. If the user prefers to add a bookmark for their browser, they can disable "Open as Web App" when adding to Home Screen"*. | C, measured; iOS 26 change opened by verifier (webkit.org, 2025) | own build; [S4] |
| A9.5 | **Web push on iPhone.** Apple: *"Add web push to Home Screen web apps in iOS 16.4 or later."* *"Provide a method for the user to grant permission with a gesture, such as clicking or tapping a button."* *"Safari doesn't support invisible push notifications… If you don't, Safari revokes the push notification permission for your site."* *"You don't need to join the Apple Developer Program to send web push notifications."* The **server** must hold a VAPID key pair and build and encrypt each payload. | C, opened (undated Apple doc, read 2026-12-16) | [A1] |
| A9.6 | Firebase Cloud Messaging's JavaScript SDK supports browsers with the Push API, over HTTPS. | C, opened | [FB2] |
| A9.7 | **Who sends the daily prompt? The Firebase page is ambiguous.**<br>- Its plan table lists *"Access to Cloud Functions (no-cost usage quota, then pay-as-you-go pricing…)"* **only in the Blaze column**.<br>- A box on the same page says *"No matter which Firebase pricing plan your project uses, you get no-cost usage quota for"* a list of products that includes Cloud Functions, and sends readers to the Functions FAQ *"for full details"*.<br>**Resolved by verifier:** the Functions FAQ that box points to says *"Since Cloud Functions for Firebase requires that your project be on the Blaze pricing plan…"* and has a section *"Why do I need a billing account to use Cloud Functions for Firebase?"*. So deploying Functions needs Blaze, i.e. a billing account, which 0009 ruled out. A web app also cannot schedule a local notification for later. So the iPhone daily prompt needs **a sender outside the Spark project**. **Daniel chose a free Cloudflare Worker for this** (research/decision-audit/README.md §5 answer B, 2026-12-16). This is outside the design system, but the notification screens must cover "not installed yet" and "permission not granted" states. | C, opened (Firebase pricing page and Functions FAQ, Dec 2026) | [FB1], [FB3] |
| A9.8 | **Accessibility on the web is off by default.** *"For performance reasons, Flutter's web accessibility is not on by default."* The fix is `SemanticsBinding.instance.ensureSemantics()` at start-up. Flutter 3.50 added real `<input type="range">` sliders and route landmarks. | C, opened (2026-10-23) | [F14]; see 03 |
| A9.9 | **Storage on iPhone.** Home Screen web apps are not strictly *exempt* from the 7-day cap: WebKit (Mar 24, 2020) says they *"are not part of Safari and thus have their own counter of days of use. Their days of use will match actual use of the web application which resets the timer."* WebKit "Updates to Storage Policy" (Aug 10, 2023): from iOS 17, *"When a web app is running standalone (as Home Screen Web App on iOS…), it has the same origin quota and overall quota as when it is opened in a browser app"* (origin quota up to 60% of disk for a browser app); eviction can still happen, and WebKit *"grants a [persist] request based on heuristics like whether the website is opened as a Home Screen Web App."* So local-first data on the iPhone web app needs Firestore sync as its backup (0009) and a `navigator.storage.persist()` request. | C, opened by verifier (webkit.org/blog/10218, /14403) | [S5] |
| A9.10 | Flutter web is not indexable by search engines. The docs suggest a separate HTML landing page. This is irrelevant for a private app; note it for a future publication. | C, opened (2026-11-30) | [F13] |

### A10. Bundle size (measured, Flutter 3.50.3, `flutter build web --wasm --no-web-resources-cdn`)

**Test app 1:** the default `flutter create` counter app (`material_ui`). **Test app 2:** the same app with a line, a bar and a pie chart from fl_chart 1.3.2. Sizes are gzip -9 of the files each browser actually downloads. Brotli on a real host would be somewhat smaller.

| What | Raw | gzip |
|---|---|---|
| `main.dart.js` (app code, JS build), counter app | 2.01 MB | 0.59 MB |
| `main.dart.js`, with 3 fl_chart charts | 1.97 MB | 0.59 MB |
| `main.dart.wasm` (app code, Wasm build), with charts | 1.55 MB | 0.58 MB |
| `canvaskit/canvaskit.wasm` (full CanvasKit, used by Safari) | 7.32 MB | 2.93 MB |
| `canvaskit/chromium/canvaskit.wasm` | 5.46 MB | 2.08 MB |
| `canvaskit/skwasm.wasm` (used with the Wasm build on Chromium) | 3.61 MB | 1.54 MB |
| Bundled fallback `Roboto-Regular.ttf` | 0.17 MB | 0.09 MB |
| Material Icons font after tree-shaking | 1.6 MB → 1.4 KB | — |

**First-load estimate:**
- **iPhone Safari (JS + full CanvasKit):** about **3.6 MB gzip**.
- **Android Chrome (Wasm + Skwasm):** about **2.2 MB gzip**.

Real Nouri will add its own code, bundled fonts (about 0.1–0.3 MB per family) and the knowledge, food and recipe data (0004, 0006, 0008). The data will probably dwarf the UI. After the first visit, a service worker (A9.3) serves everything from cache. The data should load lazily or with deferred loading (`--enable-wasm-deferred-loading`, but it cannot be combined with `--web-content-hash` [F7]).

**Design-system effect on size:** close to nil. Unused widgets are tree-shaken, and the charts example *shrank* `main.dart.js` slightly against the counter template because it dropped the AppBar and FAB. The renderer is a fixed cost whatever design library is used (C, measured).

### A11. Chart libraries (pub.dev, 2026-12-16)

| Library | Version, recency | Licence | Notes | Fit |
|---|---|---|---|---|
| **fl_chart** | 1.3.2, published about 18 days ago; verified publisher flchart.dev | **MIT** | 7.22k likes, 2.43 M downloads. Line, bar, pie, scatter, radar and candlestick charts. All 6 platforms. Already depends on `material_ui`/`cupertino_ui`, with one legacy `flutter/material.dart show Theme` import left. **No chart semantics**: the only semantics code is in the pie renderer, and it *disables* child semantics (*"That's why we disabled semantics for now."*; corrected by verifier). No reduced-motion handling. | **Best fit.** Wrap it in a Nouri chart widget that adds a text summary or table, honours `disableAnimations` and uses Nouri tokens. |
| syncfusion_flutter_charts | 35.2.17, published about 8 days ago | **Commercial** ("licence unknown" on pub.dev). Free Community Licence for under US$1 M revenue, ≤5 developers and ≤10 employees (search summary; syncfusion.com blocked) | 3.64k likes, 311k downloads. Very rich. | Avoid. A proprietary licence with eligibility tests and licence-key registration is a recurring obligation, and a risk if Nouri is ever published or funded. |
| graphic | 2.7.0, about 9 months old; **unverified uploader** | MIT | Grammar-of-graphics approach, 905 likes. | Possible but less maintained. Supply-chain risk from the unverified publisher. |
| community_charts_flutter | 1.0.4, about 2 years old | Apache-2.0 | A fork of google/charts; *"external contributions unfortunately cannot be taken at this time."* | Stale. Avoid. |
| cristalyse | 2.1.0, published about 12 days ago | MIT | Grammar of graphics, 3.37k downloads, 69 likes. | Young; watch it. |
| Own `CustomPainter` | — | — | Nouri's charts are few and simple: the 5-of-7 ring, a weight trend line for numbers-on users only, a fill bar with no "remaining" (02 N3), and calendars. | Realistic for the **ring and fill bar**. Use fl_chart for the trend line. |

Sources: [P10]–[P14]; [S6] for Syncfusion terms.

---

## Part B. Three options

All three share the same base:
- `material_ui`-era Flutter 3.50+.
- Bundled fonts.
- A self-hosted engine.
- A custom service worker.
- `ensureSemantics()` on the web.
- A Nouri token layer.
- Safety screens with fixed tokens.

They differ in **which widget set draws the UI and how much it changes per platform**.

### Option A. Material 3 core with a Nouri skin (one look everywhere)

- **What it means:**
  - `material_ui` widgets with plain M3 now; M3E opt-in per component later, once it is stable.
  - One seed colour through `ColorScheme.fromSeed`, likely the `neutral` or `tonalSpot` variant, plus `contrastLevel` for a high-contrast mode.
  - Nouri-specific tokens through `ThemeExtension`: ring, data ink, emergency, calm surfaces.
  - A bundled OFL font.
  - Flutter's free automatic adaptations: iOS bounce scroll and back-swipe on iPhone (even on the web), `.adaptive` switches and dialogs.
  - Bottom navigation bar on phones, navigation rail on wide screens, as in 01 Option A.
  - Dynamic colour off.
- **For:**
  - The most complete, best-documented widget set: pickers, sheets, search, text fields, localisation (Romanian `GlobalMaterialLocalizations`).
  - The fastest path for one developer, and for Claude building and testing in CI.
  - The theme is fully token-driven, so the Nouri identity sits in one file.
  - Works the same on Android, desktop and the iPhone web app, which is what 0010 tests.
  - `flutter create` already defaults to it.
- **Against:**
  - Looks "Android-ish" on iPhone unless the skin is deliberate: shapes, typography, elevation, colour.
  - M3E is still moving (A2.1).
  - Some Material defaults clash with Nouri rules and must be overridden: the red `error` role for food, badge counts, snackbar urgency.
- **Cost for a solo developer:** low. Theming takes about 1–2 weeks for tokens and a component sampler.
- **iPhone web:** fine. Same rendering as everywhere; no native look is expected or possible.

### Option B. Adaptive: Material on Android and desktop, Cupertino on iPhone

- **What it means:** Each key control picks Material or Cupertino by platform: nav bar vs tab bar, switches, dialogs, pickers, buttons. Typography differs too. There is no maintained wrapper library any more (A3.5), so Nouri writes its own adaptive widgets.
- **For:**
  - Closest to "feels like iOS" on a future native iPhone build.
  - Apple-style action sheets and pickers.
- **Against:**
  - On the iPhone *web* path there is no San Francisco font, no Liquid Glass, no native scroll and no haptics (A3.1–A3.4, A6.1, A8.3), so the Cupertino look is a 2018-era imitation.
  - Two widget sets to theme, screenshot and test for every screen. That roughly doubles the golden-image tests in 0010's "screenshots of every screen".
  - Cupertino has fewer widgets: no full date-range picker, search anchors or chips. Gaps fall back to Material anyway.
  - Behaviour can diverge between platforms, for example in dialog button order. That is risky for safety copy that must read the same everywhere (0003).
- **Cost:** medium to high, and ongoing.
- **iPhone web:** the weakest pay-off of the three.

### Option C. Fully custom Nouri design system

- **What it means:**
  - Nouri's own widgets on `WidgetsApp`, or on a kit such as forui or shadcn_ui re-skinned to Nouri.
  - Its own tokens (colour, type, spacing, radius, motion), its own components, and its own motion and haptic rules.
- **For:**
  - The most distinctive and calm identity.
  - Full control over every state that matters to Nouri: no red, no counters, gentle lapse screens, and no Material defaults to fight.
  - Platform-neutral by design, so it looks equally "right" on iPhone web and on Android.
- **Against:**
  - Months of work: text fields, selection, focus, keyboard, semantics, pickers, localisation and RTL-proofing are where custom kits fail.
  - Accessibility has to be re-earned widget by widget (see 03).
  - The kits are pre-1.0, still depend on `material_ui`, and copy a well-known web look that must not be copied (A4.4).
- **Cost:** high. It delays the engine and safety work that matters more.
- **iPhone web:** good look, same platform gaps as the others.

### Trade-off table

| Criterion | A. Material + Nouri skin | B. Adaptive M + C | C. Custom |
|---|---|---|---|
| Build time to first usable screens | Short | Medium | Long |
| Ongoing upkeep (solo) | Low; weekly `material_ui` releases to track | High: two libraries | Medium-high: we own everything |
| Look on iPhone web | Neutral, depends on the skin | Imitation iOS, no SF or Liquid Glass | Distinctive |
| Accessibility out of the box | Strongest (Material semantics, 48 dp targets) | Mixed | Must be built |
| Fits Nouri's "no red, no counts" rules | Needs overrides | Needs overrides ×2 | Native fit |
| Testing load (0010 screenshots) | 1× | about 2× | 1× |
| Risk from M3E / Liquid Glass churn | Low if M3E is adopted late | Medium | None |
| Bundle size | Same (renderer dominates) | Same | Same |
| Path to a future native iPhone app | Good; can add `.adaptive` touches later | Best | Good |

---

## Part C. Recommendations

| # | Recommendation | Grade | Basis |
|---|---|---|---|
| R1 | **Choose Option A.** Use `material_ui` with plain M3 and a Nouri token layer. Re-evaluate M3E component by component once `StyleVariant.material3Expressive` loses its "under development" note. | C | A1, A2, Part B |
| R2 | **Start on `material_ui`/`cupertino_ui` packages, never `package:flutter/material.dart`.** Add a CI lint that fails on the legacy imports. Avoid dependencies that still need `MaterialUiCompatibilityBridge`. | C | A1.2–A1.4 |
| R3 | **Token set, in one Dart file plus a `ThemeExtension`:**<br>- colour roles from one seed, with light, dark and high-contrast variants;<br>- `ringFill`/`ringTrack` for the 5-of-7 ring;<br>- `dataInk` (one neutral hue for all intake and weight data);<br>- `emergencySurface`/`onEmergency`;<br>- a type scale;<br>- a spacing scale (4-pt);<br>- radii;<br>- motion durations and curves, with a reduced-motion variant;<br>- elevation.<br>No screen hard-codes a colour or size. | C | A2.3, A2.5 |
| R4 | **Override Material defaults that break Nouri rules:**<br>- never map logged food, days or totals to `colorScheme.error` or any red (02 L7);<br>- no badge counts on the nav bar;<br>- no snackbar "undo" countdown on lapse screens;<br>- the fill bar extends in the same colour above the range (02 N3).<br>Check each rule with golden tests in both numbers-on and numbers-off modes. | C | 02 L7, N3; 0012 |
| R5 | **The emergency hard-stop screen (0003 p2) uses fixed, non-themeable tokens.** It ignores dynamic colour, dark-mode tweaks and M3E variants. It has high contrast, a 112 action at least 48 dp tall, and no animation. | C | A5.2; 0003 p2 |
| R6 | **Dynamic colour off by default.** It is unavailable on the iPhone web app anyway, and it would make meaning-carrying colours drift. If it is ever offered, apply it only to decorative surfaces. | C | A5.1–A5.2 |
| R7 | **Bundle the fonts; make no runtime font or engine calls to Google:**<br>- use one OFL family that covers ș ț (03 suggests Atkinson Hyperlegible Next or Noto Sans) and register it so the Roboto fallback is not fetched;<br>- build with `--no-web-resources-cdn`;<br>- set `fontFallbackBaseUrl` to our own host **and mirror the fallback font files there** (at least the emoji font), or emoji and glyphs missing from the bundled family render as empty boxes (verifier addition, from A6.1);<br>- verify with a CI network log that the web build makes no request to `*.gstatic.com`.<br>This is a privacy hygiene step: no personal data goes there, but a CDN request still reveals the user's IP and usage times. | C | A6.1–A6.4 |
| R8 | **Motion: implicit animations only, short (≤300 ms), and every one honours `MediaQuery.disableAnimations`.** Do this through a Nouri `motion` token whose durations go to zero when reduced. No celebratory confetti and no variable rewards (0012). | C | A7.1–A7.2; 0012 |
| R9 | **Haptics are optional extras.** Use one helper (`NouriHaptics.confirm()`) that calls `HapticFeedback` on Android and native builds and does nothing on the web. Never use the iOS switch hack. Every action keeps a visual or text confirmation. | C | A8 |
| R10 | **Web build profile:**<br>- validate this profile first in the Flutter-web spike on Daniel's iPhone, which his audit answer A (2026-12-16) makes a gate before screens are built;<br>- `flutter build web --wasm --no-web-resources-cdn --web-content-hash`;<br>- set `wasmAllowList: { webkit: true }` only after testing on Daniel's iPhone (iOS 26.2+);<br>- inline the bootstrap script, plus a light HTML loading shell;<br>- a custom Workbox service worker fed by `precache_manifest.json`;<br>- `SemanticsBinding.instance.ensureSemantics()` on start;<br>- request persistent storage. | C | A9.2, A9.3, A9.8, A9.9, A10 |
| R11 | **Charts: fl_chart (MIT) for trend lines; own `CustomPainter` for the ring and fill bar.** Every chart sits in a `NouriChart` wrapper that provides a `Semantics` label with a plain-language summary, an optional table view, reduced-motion handling and Nouri tokens. Do not use Syncfusion (licence terms). | C | A11 |
| R12 | **Notifications on iPhone: sender decided (Cloudflare Worker, audit answer B), screens still need three states.** Web push works only after Home Screen install and a tap to grant permission, and Spark cannot send it (A9.5–A9.7). Design: (1) not installed: an install hint and an **in-app** gentle card on opening; (2) installed, permission not asked: a permission request only after a user tap, with a plain reason; (3) granted: push within the user's 0–3/day budget (default 1, 0012 rules). Keep push payloads generic, with no health data in the text, because the Worker and the push service see them. *(Updated by verifier: was "needs an owner decision".)* | C | A9.5–A9.7; 0009; 0012; audit §5 B |
| R13 | **Do not copy any existing app's look.** Avoid recognisable kit aesthetics (A4.4). Make a one-page Nouri "component sampler" screen early: every token and component in light, dark, high-contrast, RO and EN, numbers on and off. It becomes the golden-test baseline for 0010. | C | task constraint; 0010 |

---

## Part D. Unverified (could not open; re-check before 0011 is accepted)

1. **The Flutter team blog post** on decoupling and the official M3E and Liquid Glass plans (flutter.dev blocked; search summary only) [S1].
2. **Flutter issue #170310 (Liquid Glass)**: whether it is still open (GitHub API blocked) [S2].
3. **Community Liquid Glass and M3E packages**: features and maintenance (search summaries) [S1], [S2].
4. **`navigator.vibrate` on iOS Safari**: now opened in MDN browser-compat-data (unsupported); still unverified: the MDN issue that disputes it, and the switch-haptic trick and its minimum iOS version [S3].
5. ~~iOS 26 "Open as Web App" default~~: **opened by verifier** (webkit.org Safari 26.0 post, Sep 2025) [S4].
6. ~~Storage policy for Home Screen web apps~~: **opened by verifier** (webkit.org 2020 and 2023 posts); not "exempt" but an own use counter, see A9.9 [S5].
7. **Syncfusion Community Licence terms**: US$1 M, 5 developers, 10 employees (syncfusion.com blocked) [S6].
8. **Google's own research claims for M3E** (user-preference studies): not found; not used here.
9. **iOS Dynamic Type → Flutter web text scale.** The web engine reads the browser font size [G3], but whether iOS Safari's text-size setting changes it was not tested.
10. **Real bundle size of Nouri** with its data files, and **real cold-start time on Daniel's iPhone**: not measured (no device).
11. ~~Whether Cloud Functions can be deployed on Spark~~: **resolved by verifier**, they need Blaze (Functions FAQ, A9.7). Still open: Cloudflare Workers free-plan cron triggers and VAPID push from a Worker (not opened here; see research/decision-audit/behaviour.md).

---

## References

Flutter documentation (docs.flutter.dev, each page "reflects Flutter 3.50"; opened 2026-12-16):
- [F1] Flutter SDK release index, `storage.googleapis.com/flutter_infra_release/releases/releases_linux.json` (3.50.3 on 2026-12-10).
- [F2] "What's new", https://docs.flutter.dev/release/whats-new
- [F3] "Material and Cupertino decoupling" (breaking change), https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui (updated 2026-12-10)
- [F4] Cupertino design, https://docs.flutter.dev/ui/design/cupertino (2026-09-29); iOS latest, https://docs.flutter.dev/platform-integration/ios/ios-latest (2026-05-05)
- [F5] Automatic platform adaptations, https://docs.flutter.dev/ui/adaptive-responsive/platform-adaptations (2026-09-29)
- [F6] Web app initialisation (`fontFallbackBaseUrl`, `wasmAllowList`, `canvasKitVariant`), https://docs.flutter.dev/platform-integration/web/initialization (2026-11-20)
- [F7] Build and release a web app (cold start, `--no-web-resources-cdn`), https://docs.flutter.dev/deployment/web (2026-11-30)
- [F8] Typography, https://docs.flutter.dev/ui/design/text/typography (2026-11-23)
- [F9] Animations, https://docs.flutter.dev/ui/animations (2026-11-23)
- [F10] Web renderers, https://docs.flutter.dev/platform-integration/web/renderers (2026-10-24)
- [F11] WebAssembly support, https://docs.flutter.dev/platform-integration/web/wasm (2026-11-30)
- [F12] Building a web app, https://docs.flutter.dev/platform-integration/web/building (2026-11-20); Web performance, https://docs.flutter.dev/perf/web-performance (2026-11-23)
- [F13] Web FAQ (service worker, SEO), https://docs.flutter.dev/platform-integration/web/faq (2026-11-30)
- [F14] Web accessibility, https://docs.flutter.dev/ui/accessibility/web-accessibility (2026-10-23)
- Also opened: Adaptive and responsive design, https://docs.flutter.dev/ui/adaptive-responsive (2026-05-05); Material design page, https://docs.flutter.dev/ui/design/material (2026-09-29; no M3 details).

Flutter source code (read 2026-12-16):
- [G1] `packages/flutter/lib/src/foundation/_platform_web.dart` (master): https://raw.githubusercontent.com/flutter/flutter/master/packages/flutter/lib/src/foundation/_platform_web.dart
- [G2] `packages/flutter/lib/src/widgets/scroll_configuration.dart` (master), `getScrollPhysics`
- [G3] `engine/src/flutter/lib/web_ui/lib/src/engine/platform_dispatcher.dart` (master): reduced motion, high contrast, text scale
- [G4] `engine/src/flutter/lib/web_ui/lib/src/engine/skwasm/skwasm_impl/font_collection.dart` and `canvaskit/fonts.dart`: Roboto fallback; `engine/configuration.dart`: `fontFallbackBaseUrl` default; `packages/flutter_tools/lib/src/build_system/targets/web.dart` `_bundleLocalRobotoFallback` (path corrected by verifier; checked in SDK 3.50.3)
- [G5] `packages/flutter/lib/src/services/haptic_feedback.dart` (master)
- [G6] `platform_dispatcher.dart`, `case 'HapticFeedback.vibrate'` → `vibrate(_getHapticFeedbackDuration(type))`
- Also read: SDK 3.50.3 `material/constants.dart` and `widgets/media_query.dart`; package sources in `~/.pub-cache` for material_ui 1.14.0 (`theme_data.dart` StyleVariant, `color_scheme.dart` DynamicSchemeVariant), cupertino_ui 1.1.8 (`constants.dart`) and fl_chart 1.3.2.

pub.dev (opened 2026-12-16; "published" ages as shown that day):
- [P1] material_ui 1.14.0, https://pub.dev/packages/material_ui ; [P1c] changelog, https://pub.dev/packages/material_ui/changelog
- [P2] cupertino_ui 1.1.8, https://pub.dev/packages/cupertino_ui
- [P3] flex_color_scheme 9.0.0, https://pub.dev/packages/flex_color_scheme
- [P4] flutter_platform_widgets 10.0.1 (discontinued), https://pub.dev/packages/flutter_platform_widgets
- [P5] forui 0.28.1, https://pub.dev/packages/forui
- [P6] shadcn_ui 0.61.2, https://pub.dev/packages/shadcn_ui
- [P7] dynamic_color 2.1.0, https://pub.dev/packages/dynamic_color
- [P8] google_fonts 9.0.0, https://pub.dev/packages/google_fonts
- [P9] flutter_animate 4.5.2, https://pub.dev/packages/flutter_animate
- [P10] fl_chart 1.3.2, https://pub.dev/packages/fl_chart
- [P11] syncfusion_flutter_charts 35.2.17, https://pub.dev/packages/syncfusion_flutter_charts
- [P12] graphic 2.7.0, https://pub.dev/packages/graphic
- [P13] community_charts_flutter 1.0.4, https://pub.dev/packages/community_charts_flutter
- [P14] cristalyse 2.1.0, https://pub.dev/packages/cristalyse

Apple and Firebase (opened 2026-12-16):
- [A1] Apple Developer, "Sending web push notifications in web apps and browsers", https://developer.apple.com/documentation/usernotifications/sending-web-push-notifications-in-web-apps-and-browsers (read through the documentation JSON endpoint; undated)
- [FB1] Firebase, "Firebase pricing plans", https://firebase.google.com/docs/projects/billing/firebase-pricing-plans
- [FB2] Firebase, "Set up a JavaScript Firebase Cloud Messaging client app", https://firebase.google.com/docs/cloud-messaging/js/client
- [FB3] Firebase, "Cloud Functions FAQ and troubleshooting", https://firebase.google.com/docs/functions/faq-and-troubleshooting (Markdown form; opened by verifier 2026-12-16)
- [BCD] MDN browser-compat-data, `api/Navigator.json`, https://raw.githubusercontent.com/mdn/browser-compat-data/main/api/Navigator.json (opened by verifier 2026-12-16)
- [WK] WebKit blog: "Full Third-Party Cookie Blocking and More" (2020-03-24), https://webkit.org/blog/10218/ ; "Updates to Storage Policy" (2023-08-10), https://webkit.org/blog/14403/ ; "WebKit Features in Safari 26.0" (2025-09-15), https://webkit.org/blog/17333/ (opened by verifier 2026-12-16)

Search summaries only (**unverified**, 2026-12-16):
- [S1] Search "Flutter Material 3 Expressive support material_ui package 2026" → flutter.dev/blog/decoupling-material-cupertino; pub.dev m3_expressive, material_3_expressive, material_expressive_ui.
- [S2] Search "Flutter Liquid Glass cupertino_ui iOS 26" → github.com/flutter/flutter/issues/170310 (via docs); pub.dev cupertino_native_better, liquid_glass_native, cupertino_native_ui, liquidum, ios_liquid_glass_effect.
- [S3] Search "Safari iOS navigator.vibrate…" → caniuse.com/mdn-api_navigator_vibrate; github.com/mdn/browser-compat-data/issues/29166; bugs.webkit.org/show_bug.cgi?id=285120; swmansion.com blog on web haptics.
- [S4] Search "iOS 26 Safari Add to Home Screen open as web app" → heise.de/-10749652; idownloadblog.com/?p=1042117; webkit.org/blog/17333/webkit-features-in-safari-26-0/.
- [S5] Search "WebKit storage policy home screen web app…" → webkit.org/?p=14403 ("Updates to Storage Policy"); developer.mozilla.org Storage quotas and eviction criteria; bugs.webkit.org 209501.
- [S6] Search "Syncfusion community license eligibility…" → syncfusion.com/products/communitylicense; syncfusion.com/nuget/license.

Own measurements: Flutter 3.50.3 stable (framework 493b58a7f9, Dart 3.14.3), `flutter create` + `flutter build web --wasm --no-web-resources-cdn`, sizes by `stat` and `gzip -9`, glyph coverage by fontTools. These are throwaway builds in the session scratchpad, not committed.

---

## Verification (adversarial check, 2026-12-16)

Verifier re-opened the sources directly in this session: docs.flutter.dev pages (7, each "reflects Flutter 3.50", dates match), the Flutter release index, pub.dev pages (10 packages), the Flutter 3.50.3 SDK and `~/.pub-cache` sources (material_ui 1.14.0, cupertino_ui 1.1.8, fl_chart 1.3.2), the existing size-probe build, Apple's web-push JSON, Firebase's pricing page and Functions FAQ (Markdown), MDN browser-compat-data on GitHub raw, and three webkit.org posts (webkit.org was reachable this time). Checked against decisions 0002, 0003, 0009, 0010, 0012 and Daniel's audit answers (research/decision-audit/README.md §5).

**Checked and correct**
- Release dates (3.41.0 2026-02-11 … 3.50.3 2026-12-10) from releases_linux.json; SDK in scratchpad is 3.50.3, framework 493b58a7f9, Dart 3.14.3.
- Decoupling page quotes (3.47 opt-in, 3.50 deprecation, 3.44 freeze, `migrate_design_widgets`, `MaterialUiCompatibilityBridge`).
- material_ui: `StyleVariant` enum and the "under development" quote (theme_data.dart l.207); changelog entries for 1.5.0, 1.8.0, 1.11.0, 1.13.0, 1.14.0 exactly as listed; `ThemeExtension`, `contrastLevel`, `LoadingIndicator`, `Typography.material2025`.
- `kMinInteractiveDimension = 48.0`, `kMinInteractiveDimensionCupertino = 44.0`.
- `_platform_web.dart` iOs → `TargetPlatform.iOS`; `getScrollPhysics` → bouncing on iOS.
- Web engine: reduced-motion quote and both flags set; `HapticFeedback.vibrate` → `vibrate(10/20/30 ms)`; `fontFallbackBaseUrl` default `https://fonts.gstatic.com/s/`; "We chose Roboto to match Android".
- Wasm page: Safari 26.2+, `wasmAllowList.webkit: false`, fallback to dart2js + CanvasKit, WasmGC/JS String Builtins/exnref. FAQ service-worker quote verbatim. Web-accessibility quote and 3.50 slider/landmark note. Platform-adaptations quotes (Roboto/SF, SF licence).
- `--enable-wasm-deferred-loading` incompatible with `--web-content-hash` (deployment page).
- pub.dev versions, licences, ages, likes and downloads for all 10 packages; `flutter_platform_widgets` discontinued quote; dynamic_color platforms (Android, Linux, macOS, Windows); google_fonts quotes; forui "heavily inspired by shadcn/ui"; Syncfusion "commercial package" disclaimer.
- fl_chart depends on material_ui ^1.11.0 / cupertino_ui ^1.1.6, has the one legacy `flutter/material.dart show Theme` import, MIT licence, no `disableAnimations`.
- Bundle sizes: re-measured from the existing build (main.dart.js 1.97 MB/0.59 MB gz; .wasm 1.55/0.58; canvaskit 7.32/2.93; chromium 5.46/2.08; skwasm 3.61/1.54); generated service worker is the self-unregistering stub; Roboto fallback covers U+0218–021B, cedilla forms and ă â î (fontTools).
- Apple web-push quotes (4/4 verbatim); Firebase plan table and "no-cost usage quota" box.
- Grades: everything C, honestly labelled; the scale matches research/behaviour/README.md. No claim is over-graded.
- Recommendations follow from the findings and do not contradict 0002 (bilingual, 16+, baseline), 0003 (R5 keeps the 112 hard-stop fixed and non-themeable; nothing weakens red flags) or 0012 (no streak visuals, no variable rewards/confetti, no red on food, no badge counts, lapse screens without countdowns).

**Fixed**
1. A1.2: a paraphrase was shown as a quote ("planned for weekly releases, so they can ship…"); replaced with the page's real words.
2. A2.3: `fruitSalad` variant was missing; tonalSpot quote completed.
3. A3.1: the claim that Flutter's iOS docs point to issue #170310 is not on the iOS-latest or Cupertino pages; now marked as search-only.
4. A6.1: the quote "Google Fonts' variable Roboto font" exists in neither source nor docs (the code loads a fixed `roboto/v32/…woff2`); removed. Added that `--no-web-resources-cdn` bundles Roboto locally (flutter_tools `_bundleLocalRobotoFallback`), so only glyph-fallback fonts still use gstatic. [G4] path corrected (`primitives/` does not hold it).
5. R7: added that `fontFallbackBaseUrl` on our host needs mirrored fallback fonts (emoji), or glyphs go missing.
6. A7.2: "AnimationController respects it" was too broad; repeating animations default to `AnimationBehavior.preserve`.
7. A11 fl_chart: "one Semantics use in the pie renderer" was wrong; the pie renderer *disables* semantics, so no chart is accessible out of the box (strengthens R11).
8. A8.3 / Summary 3: `navigator.vibrate` unsupported on iOS Safari now opened in MDN BCD (was unverified).
9. A9.4: iOS 26 "Open as Web App" default now quoted from webkit.org (was unverified).
10. A9.9: Home Screen web apps are not "exempt" from the 7-day cap; they keep their own days-of-use counter. Quota and persist heuristics now quoted from webkit.org.
11. A9.7 / Summary 5(c) / Part D 11: "Functions need Blaze" was marked ambiguous; the Functions FAQ states it. 
12. **Stale against owner decisions:** Summary 5(c), the "already decided" list and R12 said the iPhone push sender "needs an owner decision" and the budget was "≤1 a day". Daniel answered on 2026-12-16 (audit §5 B): a free Cloudflare Worker sends web push, and users choose 0–3 prompts a day (default 1). R12 rewritten as three install/permission states. R10 now names the iPhone spike gate (audit §5 A).

**Still unverified**
- Flutter team blog on decoupling, M3E and Liquid Glass plans [S1]; issue #170310 link and status [S2]; community Liquid Glass/M3E packages [S1, S2].
- The MDN issue disputing iOS vibrate support, and the `<input switch>` haptic trick [S3].
- Syncfusion Community Licence thresholds (syncfusion.com blocked) [S6]; the "avoid" verdict rests on the pub.dev "commercial package" disclaimer, which was opened.
- Cloudflare Workers free cron triggers and VAPID sending from a Worker.
- iOS text-size → Flutter web text scale; real Nouri bundle size and cold start on Daniel's iPhone (needs the device spike).
- Bundle first-load totals (3.6 MB / 2.2 MB) are sums of measured files plus small loader files; not a network trace.

**Verdict: sound-after-fixes.** The core findings (decoupled `material_ui`, partial M3E, web canvas limits on iPhone, no default service worker, semantics off by default, fl_chart licence) are accurate and well sourced, and Option A follows from them. Errors were two misquotes, one unsupported attribution, three overstatements and a notifications section that predated Daniel's 2026-12-16 answers; none changes the recommendation.

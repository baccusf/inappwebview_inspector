# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.0.0] - 2026-12-22

### ✨ Interactive HTML Element Inspector & Lightweight Live DOM Editing

- **Interactive Element Picker (`Elements` Tab + Pick Mode)**:
  - Added a 5th DevTools tab (`InAppWebViewInspectorTab.elements`) and a quick target icon in the floating header (`InAppWebViewInspectorHeaderWidget`) to launch interactive DOM inspection (`InAppWebViewInspector.startElementPicker()`).
  - Entering Pick Mode collapses the floating overlay into a compact, non-blocking top banner (`InAppWebViewInspectorPickBanner`) so users can touch and drag directly across the WebView for live Chrome DevTools-style Box Model highlighting (Margin / Border / Padding / Content + floating `tag#id.class W × H` tooltip), then release to select while safely suppressing underlying clicks/navigation.
  - Supports CSP-safe inline-styled overlay injection (zero `<style>` tags), recursive **Open Shadow DOM** hit-testing (`shadowRoot.elementsFromPoint`), persistent scroll/resize-tracked highlights, parent/sibling/child DOM navigation, filterable Computed Styles, Attributes, `outerHTML` preview, one-tap CSS Selector / XPath copy, and **`window.$0` / `$1` Console integration**.
- **Lightweight Live DOM Editing (Mobile-Friendly)**:
  - **Hide / Show Toggle**: Non-destructively toggles `display: none` while restoring the element's original inline `display` value.
  - **Delete + 1-Level Undo**: Removes the selected element (`deleteSelectedElement`), selects its parent node, and provides an instant **Undo** button (`undoElementDelete`) to reinsert the node at its original parent/sibling position.
  - **Duplicate**: Clones the selected element (`cloneNode(true)`) right after itself and selects the clone.
  - **Inline Editing**: Edit `textContent`, add/edit/remove attributes, add/edit/remove inline CSS styles (tap any computed style row), and insert child HTML snippets (`<div>`, `<p>`, `<button>`, or custom HTML).
  - Localized all Element Inspector and DOM mutation labels across all 8 language presets.

### 🏗️ Architecture & Runtime Configuration Improvements

- **Reactive Runtime Config Updates (`copyWith`, `updateConfig`, `setTheme`, `setLocalizations`, `configStream`)**:
  - Added `InAppWebViewInspectorConfig.copyWith(...)` and reactive `configStream` / `updateConfig(...)` on `InAppWebViewInspectorInterface` plus static helpers `InAppWebViewInspector.updateConfig(...)`, `setTheme(...)`, and `setLocalizations(...)`.
  - `InAppWebViewInspectorWidget`, `InAppWebViewInspectorPanel`, and `InAppWebViewInspectorFloatingButton` now reactively update theme, localizations, and overlay wrapper without losing registered WebViews, console/network logs, or the selected DOM element.
- **Future-Proof `InAppWebViewInspectorBase`**:
  - Added and exported `InAppWebViewInspectorBase` with safe default no-op implementations for custom mocks and subclasses so future interface additions won't break downstream test doubles.
- **Modularized Core & Shared UI Components**:
  - Split `InAppWebViewInspectorImpl` into focused domain `part` files (`inappwebview_inspector_impl_network.dart`, `inappwebview_inspector_impl_element.dart`).
  - Extracted `InAppWebViewInspectorBoxModelWidget` and shared compact UI primitives (`inappwebview_inspector_shared_widgets.dart`).
  - Added `Element Inspector Lab` to the example app (`example/lib/demos/advanced_demos_page.dart`) and simplified runtime theme/language switching in `example/lib/main.dart`.

### ⚠️ Migration Notes (Breaking Changes for Custom Extensions)

- **Standard callers (`InAppWebViewInspector.*`, `InAppWebViewInspectorWidget`, `InAppWebViewInspectorPanel`, `InAppWebViewInspectorFloatingButton`)**: **100% source-compatible** with `1.x` — no code changes required.
- **Custom `implements InAppWebViewInspectorInterface` implementations**: New methods were added for Element Inspection, DOM mutations, and runtime config updates (`configStream`, `updateConfig`, `startElementPicker`, etc.). Switch to `extends InAppWebViewInspectorBase` to inherit safe defaults automatically.
- **Exhaustive `switch (InAppWebViewInspectorTab)` statements**: Added the new `InAppWebViewInspectorTab.elements` enum value.

---

## [1.2.0] - 2026-12-22

### ✨ New Features & Parity with `wkwebview_inspector` v1.0.0

- **Native `CookieManager` Support (`HttpOnly` & `Secure` Cookies)**:
  - Upgraded `InAppWebViewInspectorStorageService` to combine `flutter_inappwebview`'s native `CookieManager` (`getCookies`, `setCookie`, `deleteCookie`, `deleteCookies`) with `document.cookie` fallback so `HttpOnly` and `Secure` cookies are visible and deletable on Android and iOS.
  - Extended `InAppWebViewInspectorStorageEntry` with optional `domain`, `path`, `isHttpOnly`, and `isSecure` metadata (100% backward-compatible).
  - Rendered `HttpOnly` and `Secure` badges in `InAppWebViewInspectorStorageTab` and added badge/domain search matching.
- **0ms Pre-Creation Network Capture & Per-WebView Network Option**:
  - Added `InAppWebViewInspectorNetworkService.createInitialUserScript()` and `InAppWebViewInspector.createNetworkUserScript()` for passing to `InAppWebView(initialUserScripts: ...)` to buffer initial page-load `fetch`/`XHR` requests from 0ms.
  - Added optional `enableNetworkMonitoring` parameter on `registerWebView(...)` and `controller.registerInspector(...)` to override global auto-start per WebView.
- **System Theme, Platform Locale, BottomSheet Helper & Console `INFO` Chip**:
  - Added `InAppWebViewInspectorTheme.fromBrightness(Brightness)` and `InAppWebViewInspectorTheme.of(BuildContext)`.
  - Added `InAppWebViewInspectorLocalizations.fromLocale(Locale)`, `fromPlatformLocale()`, `fromContext(BuildContext)`, and `supportedPresets`.
  - Added `InAppWebViewInspectorPanel.showBottomSheet(context, ...)` and `InAppWebViewInspector.showBottomSheet(context, ...)` one-line modal sheet helpers.
  - Added an `INFO` (`ConsoleMessageLevel.TIP`) level filter chip to `InAppWebViewInspectorConsoleOutput`.

### 🐛 Example App Fixes & DevTools Demo Enhancements

- Guarded all `example/lib/main.dart` demo actions with `InAppWebViewInspector.isInitialized` checks to prevent `StateError` crashes in Profile/Release builds.
- Fixed theme/language switching in `example/lib/main.dart` to preserve per-WebView live network monitoring and re-mount the floating trigger button cleanly.
- Added `<uses-permission android:name="android.permission.INTERNET"/>` to `example/android/app/src/main/AndroidManifest.xml` for Android Release builds.
- Upgraded the demo app with Multi-WebView switching (`2nd WebView`), Dark/Light/System theme cycle, 8-language runtime selector, real `fetch`/`XHR` trigger, `>10KB` lazy JSON sample, 500-log batch stress test, and localized `example/README*.md` guides.
- Added unit and widget tests in `test/v1_2_0_features_test.dart`.

---

## [1.1.2] - 2026-12-21

### 🐛 Bug Fixes

- **iOS Swift Package Manager (`Package.swift`) Compatibility**:
  - Added the required `FlutterFramework` local package and target dependency to `ios/inappwebview_inspector/Package.swift` for Flutter 3.38+ Swift Package Manager host apps.

---

## [1.1.1] - 2026-12-21

### 🐛 Bug Fixes & Platform Support

- **Restored Multi-Platform pub.dev Support (Android, iOS, macOS, Windows, Web)**:
  - Removed the external `pointer_interceptor` dependency (which declared only `iOS` and `Web` in `flutter.plugin.platforms`, causing `pana` / pub.dev to mark Android, macOS, and Windows as unsupported).
  - Replaced it with a built-in, platform-aware `InAppWebViewInspectorPointerBarrier`:
    - **iOS**: Added a lightweight native Swift `UiKitView` pointer barrier (`InAppWebViewInspectorPlugin`, CocoaPods + Swift Package Manager ready) so floating inspector overlays still block touch and scroll bleed-through to underlying `WKWebView` instances.
    - **Web**: Implemented a zero-dependency `HtmlElementView` (`div`) pointer barrier via `dart:js_interop` conditional import.
    - **Android / macOS / Windows**: Registered Dart-only no-op plugin registrants (`dartPluginClass`, `native_build: false`) with zero native build overhead.
  - Added optional `overlayWrapper` (`InAppWebViewInspectorOverlayWrapper`) on `InAppWebViewInspectorConfig`, `InAppWebViewInspector.initialize*`, `InAppWebViewInspectorWidget`, and `InAppWebViewInspectorFloatingButton` for custom host-app overlay wrapping.
  - Added unit/widget tests verifying iOS `UiKitView` barrier, Android no-op behavior, and custom `overlayWrapper` propagation.

---

## [1.1.0] - 2026-12-21

### ⚡ Scroll Performance Improvements

- **Header-Only Window Drag (`InAppWebViewInspectorWidget`)**:
  - Restricted `onPanStart`/`onPanUpdate`/`onPanEnd` window drag gestures strictly to `InAppWebViewInspectorHeaderWidget`, eliminating GestureArena contention with `ListView` vertical scrolling inside the panel.
- **Cached JSON Parsing & Lazy Large Payloads (`InAppWebViewInspectorJsonTreeView`, `InAppWebViewInspectorConsoleOutput`, `InAppWebViewInspectorNetworkTab`, `InAppWebViewInspectorStorageTab`)**:
  - Added weak object-keyed (`Expando`) JSON parse caching (`tryParseJsonPayloadForObject`) for both positive and negative parse results so `ListView.itemBuilder` never repeats synchronous `jsonDecode` calls while scrolling.
  - Lowered default list expansion depth (`initialExpandedDepth: 0` in console/storage rows) and deferred auto-parsing of large (>10 KB) JSON payloads behind an on-demand `Parse JSON` action.
  - Memoized filtered log lists and error/bookmark/slow counters in Console and Network tabs so `build()` no longer scans full lists on every frame.
- **Reduced PlatformView Compositing & Touch Bleed-Through**:
  - Wrapped floating inspector overlay shells (`InAppWebViewInspectorWidget`, `InAppWebViewInspectorMinimalView`, `InAppWebViewInspectorFloatingButton`) with `PointerInterceptor` (`pointer_interceptor`) and applied `AlwaysScrollableScrollPhysics` + opaque pointer barrier on the panel body so scrolling inside the inspector never bleeds through to an underlying iOS `WKWebView` (`UiKitView`) or Web `HtmlElementView`.
  - Wrapped `InAppWebViewInspectorPanel` (inside `InAppWebViewInspectorWidget`) and tab `ListView.separated` widgets in `RepaintBoundary`, and enabled `addAutomaticKeepAlives: false`.
- **Batch Console Log APIs**:
  - Added `addConsoleLogs(webViewId, messages)` and `addCustomConsoleLogs(messages)` on `InAppWebViewInspectorInterface`, `InAppWebViewInspectorImpl`, and `InAppWebViewInspector` so burst log ingestion performs a single list update and single stream emission.

### ✨ Network Monitoring Stop & Runtime Auto-Start

- **Stop & Resume Network Monitoring & Document-Start Capture**:
  - Upgraded `InAppWebViewInspectorNetworkService.installHook` to register an `AT_DOCUMENT_START` `UserScript` with an early `flutterInAppWebViewPlatformReady` buffer so `fetch`/`XHR` requests fired during page load are captured reliably on reloads and navigations.
  - Added `InAppWebViewInspectorNetworkService.uninstallHook(controller)` to disable capture (`__inappwebviewInspectorNetEnabled = false`), restore original `window.fetch` / `XMLHttpRequest.prototype` methods, remove the document-start `UserScript` group, and remove the JavaScript handler.
  - Added `disableNetworkMonitoringForWebView(webViewId)` and static `InAppWebViewInspector.disableNetworkMonitoring(webViewId)`.
  - Added a one-tap **Stop** control to `InAppWebViewInspectorNetworkTab` while preserving previously captured logs and allowing instant resume via **Start Monitoring**.
- **Runtime Network Auto-Start Toggle**:
  - Added `isNetworkAutoStartEnabled`, `setNetworkAutoStart(bool)`, and `isNetworkAutoStartEnabledStream` (initialized from `config.enableNetworkMonitoring`) so users can toggle automatic hook installation for new WebViews and navigations from the Network tab UI or API.
- **8-Language Localizations, Example iOS 15+ Update & Tests**:
  - Localized `stopMonitoring`, `autoStartLabel`, `autoStartTooltip`, and `parseLargeJsonLabel` across all 8 language presets (backward-compatible constructor defaults).
  - Updated `example/ios` to iOS 15.0 deployment target + UIScene lifecycle and preserved network logs & auto-start across theme switches in `example/lib/main.dart`.
  - Added unit and widget tests in `test/scroll_perf_and_network_controls_test.dart`.

---

## [1.0.1] - 2026-12-21

### 🐛 Bug Fixes

- **Fixed `No MaterialLocalizations found.` in Flutter 3.50+ `package:material_ui` (and `CupertinoApp` / `WidgetsApp`) Host Apps**:
  - Added `ensureInspectorLocalizations(context, child)` helper in `inappwebview_inspector_localization_wrapper.dart` to supply missing SDK `MaterialLocalizations` and `CupertinoLocalizations` delegates via `Localizations.override` (supporting any host locale including non-English locales such as `ko` / `ja`) or standalone `Localizations` when no ancestor `Localizations` widget exists.
  - Applied the wrapper across `InAppWebViewInspectorWidget`, `InAppWebViewInspectorPanel` (along with an SDK `Material` ancestor for standalone embedding), `InAppWebViewInspectorFloatingButton`, and root `OverlayEntry` injection in `InAppWebViewInspectorOverlayManager`.
  - Preserves `flutter: >=3.27.0` compatibility while supporting both legacy `package:flutter/material.dart` apps and Flutter 3.50+ `package:material_ui/material_ui.dart` apps.
  - Added widget tests in `test/material_localizations_compat_test.dart` covering `WidgetsApp` (including non-English locale), bare `Directionality` + `Overlay` + `MediaQuery`, standalone panel, and floating button.

---

## [1.0.0] - 2026-12-21

### ✨ Major Features — Modern Flutter WebView DevTools Suite

- **DevTools Theme System & Redesigned Chrome (#36)**:
  - Added `InAppWebViewInspectorTheme` with built-in `.dark` (default slate DevTools palette) and `.light` presets plus `.copyWith(...)` customization.
  - Redesigned the inspector header, compact single-row WebView selector, `>` JavaScript prompt input, history popup, and minimal pill with live error count badge.
- **Rich Console UX & Collapsible JSON Tree Viewer (#37)**:
  - Added level filter chips (`All`, `LOG`, `WARN`, `ERR`, `DBG`, `★ Saved`), real-time keyword search bar, per-log bookmarking, and one-tap/long-press clipboard copy with feedback pill.
  - Added `InAppWebViewInspectorJsonTreeView` with syntax coloring, expand/collapse nodes, `Tree` / `Raw` toggle, and `path: value` copy on tap.
- **Embeddable `InAppWebViewInspectorPanel` (#38)**:
  - Extracted the full multi-tab DevTools UI into `InAppWebViewInspectorPanel` so it can be embedded directly inside bottom sheets, dedicated debug pages, or third-party toolkits such as `flutter_inspector_kit`'s `customTab`.
  - Refactored `InAppWebViewInspectorWidget` into a lightweight draggable/resizable overlay shell wrapping `InAppWebViewInspectorPanel`.
- **Storage & Cookies DevTools Tab (#40)**:
  - Added `InAppWebViewInspectorStorageTab` and `InAppWebViewInspectorStorageService` to inspect, search, copy, add, edit, delete, and clear `localStorage`, `sessionStorage`, and `document.cookie` entries via safe JSON-encoded JavaScript evaluation, with automatic inline `InAppWebViewInspectorJsonTreeView` preview for JSON values.
- **Navigation & Page Info DevTools Tab (#41)**:
  - Added a 4-tab DevTools bar (`Console`, `Network`, `Storage`, `Info`) with live error badges inside `InAppWebViewInspectorPanel`.
  - Added `InAppWebViewInspectorInfoTab` and `InAppWebViewInspectorPageInfoService` with Back/Forward/Reload navigation, editable URL bar (`Go` with automatic `https://` normalization), and live page/environment cards (`Title`, `URL`, `Ready State`, `Viewport/DPR`, `DOM Nodes`, `Load Time`, `User Agent`).
- **Zero-Wrapper Entry Triggers (#43)**:
  - Added `InAppWebViewInspectorGestureTrigger` (hidden multi-tap trigger, default 5 taps within 2s) attachable to any small widget without wrapping `InAppWebView`.
  - Added `InAppWebViewInspectorFloatingButton` and `InAppWebViewInspector.showFloatingButton()` / `hideFloatingButton()` for a draggable, edge-snapping overlay button with combined console + network error badge.
- **Opt-in WebView Network Monitor (#44)**:
  - Added `InAppWebViewInspectorNetworkLog` (including POSIX `toCurlCommand()`), `InAppWebViewInspectorNetworkService` (idempotent `window.__inappwebviewInspectorNetHooked` `fetch`/`XHR` interceptor), and `InAppWebViewInspectorNetworkTab`.
  - Strictly **opt-in** (`enableNetworkMonitoring: false` by default) via config or the in-panel **Start Monitoring** button, with method/error/slow/search filters, `SLOW` badge, error summary banner, JSON Tree payload inspection, and one-click **Copy cURL**.
- **Complete 8-Language Localization, Example App & 63+ Tests**:
  - Updated all 8 language presets (`en`, `ko`, `ja`, `es`, `fr`, `de`, `zh`, `pt`), `example/lib/main.dart`, and 3-language documentation (`README.md`, `README_ko.md`, `README_ja.md`).

### ⚠️ Breaking / Migration Notes

- **Custom `InAppWebViewInspectorInterface` Implementers**: Added `networkLogs`, `networkLogsStream`, `addNetworkLog`, `clearNetworkLogs`, `isNetworkMonitoringEnabledFor`, and `enableNetworkMonitoringForWebView` to `InAppWebViewInspectorInterface`. Standard users of `InAppWebViewInspector` require no breaking changes.

---

## [0.4.0] - 2026-12-20

### ✨ New Features

- **Zero-Wrapper `InAppWebViewController` Extension & Static Tear-offs (#14)**:
  - Added weak-reference (`Expando<String>`) controller-to-WebView-ID tracking on `InAppWebViewInspector` so developers can integrate WebViews without wrapping `InAppWebView` or repeating `webViewId` strings across callbacks.
  - Added reusable static tear-off handlers that automatically route events across single or multiple WebViews:
    - `InAppWebViewInspector.handleLoadStop`
    - `InAppWebViewInspector.handleUpdateVisitedHistory` (SPA navigation support)
    - `InAppWebViewInspector.handleConsoleMessage`
  - Added `InAppWebViewControllerInspectorExtension` with:
    - `controller.registerInspector({String? id, String url = ''})` (auto-generates `webview_1`, `webview_2`, ... when `id` is omitted)
    - `controller.updateInspectorUrl(Object? url)`
    - `controller.logInspectorConsole(ConsoleMessage)`
    - `controller.setInspectorVisibility(bool)`
    - `controller.unregisterInspector()`
    - `controller.inspectorWebViewId`
  - Updated `example/lib/main.dart`, `README.md`, `README_ko.md`, and `README_ja.md` with zero-wrapper integration examples and expanded unit tests to 43 tests.

---

## [0.3.0] - 2026-12-20

### ✨ Major Improvements & Features

- **Android Built-in Kotlin (AGP 9.0+) Support (#22)**:
  - Migrated `example/android` to Built-in Kotlin with AGP `9.0.1`, Gradle `9.1.0`, Java/JVM 17, and top-level `kotlin { compilerOptions }`.
  - Updated `example` dependency to `flutter_inappwebview: ^6.2.0-beta.3` for AGP 9 ProGuard compatibility (root package remains compatible with `^6.1.5`).
  - Aligned minimum SDK constraints to **Flutter `>=3.27.0`** and **Dart `^3.6.0`** to match `Color.withValues` usage.
- **Complete 8-Language Localization & BCP-47 Support (#28)**:
  - Localized all previously hardcoded UI strings (header title, button tooltips, URL states, usage count formatting, relative timestamps, and Korean `consoleOutput`) across all 8 presets while keeping custom `InAppWebViewInspectorLocalizations(...)` constructors backward compatible.
  - Added BCP-47 hyphen/underscore tag parsing (`ko-KR`, `zh-Hans-CN`, `pt-BR`, etc.) to `getByLanguageCode()`.
- **Modular Widget Architecture & Interface Streams (#29)**:
  - Exposed reactive streams (`consoleLogsStream`, `activeWebViewIdStream`, `isInspectorVisibleStream`, `isInspectorEnabledStream`, `webViewsStream`) and `config` directly on `InAppWebViewInspectorInterface`, eliminating concrete `InAppWebViewInspectorImpl` downcasting.
  - Decomposed `InAppWebViewInspectorWidget` into focused sub-widgets (`WebViewSelector`, `ConsoleInput`, `ConsoleOutput`, `HistoryPopup`, `MinimalView`), cached error presence in minimal mode, and improved default console badge color contrast.
- **CI, Lints & Package Hygiene (#31, #32, #33)**:
  - Upgraded `flutter_lints` to `^6.0.0`, strengthened `analysis_options.yaml`, and added `pub.dev` `topics` and `.pubignore`.
  - Added GitHub Actions CI workflow (`.github/workflows/ci.yml`) for formatting, static analysis, unit/widget tests, and `pub publish --dry-run` validation.
  - Ensured zero-warning static analysis on Flutter 3.47–3.50+ while maintaining Flutter `>=3.27.0` compatibility.

### 🐛 Critical Bug Fixes

- **Prevented Duplicate Inspector Views & Orphan Overlays (#19)**:
  - Suppressed auto-injection (and removed existing auto overlays) when a manually placed `InAppWebViewInspectorWidget` is mounted.
  - Fixed `_startContextSearch()` timer race condition by cancelling overlapping timers and guarding `_createOverlay()` against duplicate insertion.
  - Added `rootOverlay: true`, `context.mounted` checks, `OverlayEntry.dispose()`, idempotent `dispose()`, `Factory.initialize()` cleanup, `toggleInspectorEnabled()` overlay hiding, and `!isClosed` stream guards.
- **Repaired JavaScript Execution Engine (#20)**:
  - Fixed broken Unicode smart quote normalization (`\u201C`, `\u201D`, `\u2018`, `\u2019`).
  - Fixed UTF-8 corruption (Korean/Japanese/emoji) in Base64 script decoding using `TextDecoder('utf-8')`.
  - Enabled multi-statement scripts, object literals, top-level `return` snippets, and `WeakSet`-based circular object serialization.
- **Fixed UI Crashes & Infinite Rebuild Loop (#21)**:
  - Eliminated infinite post-frame rebuild loop in `maximized` mode.
  - Fixed `clamp()` `ArgumentError` crash on viewports narrower than 350px.
- **Release-Mode Safety, Config Wiring & Log Ordering (#24, #25, #26)**:
  - Made all `InAppWebViewInspector` static convenience methods safe no-ops when uninitialized and enforced explicit `InAppWebViewController` / `ConsoleMessage` parameter types.
  - Wired previously ignored `enableAutoResultLogging`, `enableScriptHistory`, `maxScriptHistoryCount`, and active config inheritance for manually placed widgets.
  - Fixed console execution log ordering so user input (`>`) always precedes output (`>>`).
  - Expanded unit/widget test suite from 6 to 37 tests and fixed `example/test/widget_test.dart`.

### ⚠️ Breaking / Migration Notes

- **Minimum SDK**: Updated from `Flutter >=3.24.0 / Dart ^3.5.0` to `Flutter >=3.27.0 / Dart ^3.6.0` (matching existing `Color.withValues` API usage).
- **Custom `InAppWebViewInspectorInterface` Implementers**: Must implement `config` and the 5 reactive stream getters now declared on the interface.

---

## [0.2.1] - 2025-09-15

### 🔧 Maintenance
- **Documentation**: Updated release date in CHANGELOG for accurate version history
- **Version Management**: Minor version bump for documentation corrections

---

## [0.2.0] - 2025-09-15

### ✨ Major New Features

#### 🚀 **Zero Setup Auto UI Injection** *(Game Changer)*
- **Automatic UI Injection**: Inspector UI now auto-injects as overlay when `show()` or `toggle()` is called
- **Smart Context Discovery**: Automatic BuildContext discovery via WidgetsBinding and NavigatorKey fallback
- **NavigatorKey Integration**: Optional NavigatorKey support for optimal performance (`navigatorKey: InAppWebViewInspector.navigatorKey`)
- **Hot Reload Compatible**: Robust overlay system that works seamlessly with Flutter's hot reload
- **Developer-Controlled**: Auto-injection is enabled via debug mode initialization

#### 🏗️ **New Architecture Components**
- `InAppWebViewInspectorOverlayManager`: Manages automatic UI injection and overlay lifecycle
- Enhanced `InAppWebViewInspectorFactory`: Improved service management with auto-injection support
- Smart context discovery system with multiple fallback strategies

### 🔄 **Breaking Changes (Backward Compatible)**

#### 📦 **Simplified Integration**
- **No Manual Widget Placement Required**: Stack widgets with manual `InAppWebViewInspectorWidget` placement no longer needed
- **Streamlined Setup**: Just add NavigatorKey to MaterialApp and call `toggle()` - UI appears automatically
- **Backward Compatibility**: Old manual placement method still works but is deprecated

### ⚡ **Performance Improvements**
- **Faster Context Discovery**: NavigatorKey provides instant context access
- **Reduced Widget Tree**: No manual Stack widgets needed
- **Optimized Overlay Management**: Enhanced overlay lifecycle management

### 📋 **Migration Guide (v0.1.x → v0.2.0)**

#### **Step 1: Update Dependency**
```yaml
dependencies:
  inappwebview_inspector: ^0.2.1  # Updated
```

#### **Step 2: Add NavigatorKey (Recommended)**
```dart
MaterialApp(
  navigatorKey: InAppWebViewInspector.navigatorKey, // Add this line
  home: YourHomePage(),
)
```

#### **Step 3: Simplify UI (Optional)**
Remove manual Stack placement - Inspector auto-injects as overlay:
```dart
// Before (v0.1.x): Manual Stack required
Scaffold(
  body: Stack(
    children: [
      YourContent(),
      const InAppWebViewInspectorWidget(), // Manual placement
    ],
  ),
)

// After (v0.2.0): Auto-injection (recommended)
Scaffold(
  body: YourContent(), // No Stack needed!
)
InAppWebViewInspector.toggle(); // UI auto-injects
```

### 🐛 **Bug Fixes**
- Fixed overlay context discovery issues
- Improved error handling for missing context scenarios
- Better fallback mechanisms for different app architectures
- Enhanced hot reload stability

### 📚 **Documentation Updates**
- Comprehensive migration guide in all README files (English, Korean, Japanese)
- Updated code examples showcasing auto-injection
- Enhanced troubleshooting sections
- Clear before/after migration examples

---

## [0.1.2] - 2025-08-08

### 🔧 Improvements
- **pub.dev Package Score**: Improved package metadata and formatting
  - Fixed package description length (199+ → 142 characters for better SEO)
  - Fixed GitHub issue tracker URL typo (baccusff → baccusf)
  - Applied Dart formatting to all source files for consistent code style
- **Documentation**: Added solution for git-sourced flutter_inappwebview dependency conflicts
  - Added dependency_overrides examples in all README files (English, Korean, Japanese)
  - Resolved common user integration issues with clear step-by-step instructions

### 🐛 Bug Fixes
- **Package Validation**: All pub.dev validation checks now pass
- **Static Analysis**: Applied consistent Dart formatting across all files

## [0.1.1] - 2025-08-08

### 🔧 Improvements
- **Enhanced Compatibility**: Updated SDK version requirements to match flutter_inappwebview ^6.1.5
  - Dart SDK: ^3.0.6 → ^3.5.0
  - Flutter: >=3.0.0 → >=3.24.0
- **Updated Dependencies**: Kept flutter_lints at ^5.0.0 for broader SDK compatibility
- **Documentation**: 
  - Updated README files and fixed repository URLs
  - Removed outdated build error note about isInspectable vs debuggingEnabled
- **Licensing**: Added proper MIT License file

## [0.1.0] - 2025-08-08

### 🎉 Initial Release
- **Developed with Claude AI**: This library was created using **Vibe coding** methodology in collaboration with Claude AI, showcasing AI-assisted development capabilities.

### ✨ Features Added
- **Real-time Console Monitoring**: Live monitoring of JavaScript console messages (`log`, `warn`, `error`, `debug`) with color-coded display and timestamps
- **Enhanced JavaScript Execution**: Interactive console with intelligent DOM object handling
  - Smart serialization for `document.querySelector()` and `document.querySelectorAll()`
  - Automatic conversion of DOM objects to readable format
  - Enhanced error handling with helpful suggestions
- **Intelligent Script History System**: 
  - 15+ pre-loaded commonly used JavaScript snippets
  - Frequency-based sorting with usage tracking
  - Memory-based storage for fast performance
- **Multi-WebView Support**: Handle multiple WebViews with easy switching and individual monitoring
- **Comprehensive Internationalization**: Support for 8 languages (English, Korean, Japanese, Spanish, French, German, Chinese Simplified, Portuguese)
- **Advanced UI Interface**: 
  - Draggable overlay with SafeArea constraints
  - Resizable interface (compact/maximized modes)
  - Stack-based popup system for stability
  - Clean design without unnecessary labels

### 🛠️ Technical Improvements
- **Script Utilities**: `InAppWebViewInspectorScriptUtils` for safe DOM object serialization
- **Enhanced Error Handling**: Comprehensive error messages with suggestions for common DOM operations
- **Memory-based History**: Fast, lightweight script history management without file I/O
- **Clean Console Output**: Removed `User Input:` and `Script Result:` labels for streamlined debugging

### 🌐 Platform Support
- **Android**: ✅ Full support with all features
- **iOS**: ✅ Full support with all features

### 📚 Documentation
- **Multi-language README**: Complete documentation in English, Korean, and Japanese
- **Comprehensive Examples**: Complete integration examples and advanced usage scenarios
- **Developer Guide**: Detailed CLAUDE.md for development guidance

### 🔧 Configuration Options
- **Development Mode**: Enhanced features with full script history and debugging capabilities
- **Production Mode**: Minimal impact mode with reduced features
- **Custom Configuration**: Flexible configuration with callbacks and feature toggles

### ⚠️ Important Notes
- Widget must be placed inside Scaffold body Stack (not MaterialApp.builder)
- Requires `flutter_inappwebview: ^6.0.0`
- Flutter >= 3.0.0 and Dart >= 3.0.6 required

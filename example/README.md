# InAppWebView Inspector Example

Interactive Flutter demo app showcasing all features of `inappwebview_inspector`.

## Demonstrated Features

- **4-Tab DevTools Overlay & BottomSheet**: Console, Network, Storage & Cookies (with native `HttpOnly` / `Secure` cookie badges), and Navigation & Page Info.
- **Entry Triggers**: Toolbar toggle button, 5-tap title gesture trigger (`InAppWebViewInspectorGestureTrigger`), draggable edge-snapping floating button, and `InAppWebViewInspectorPanel.showBottomSheet`.
- **Start-Time & Opt-In Network Monitor**: Pre-armed `InAppWebViewInspector.createNetworkUserScript()`, live `fetch`/`XHR` trigger FAB, Stop/Resume, runtime Auto-start, and cURL export.
- **Multi-WebView Switcher**: Toggle `2nd WebView` to test switching active WebViews inside the inspector dropdown.
- **Themes & 8 Languages**: Cycle Dark / Light / System themes (`InAppWebViewInspectorTheme.of(context)`) and switch between all 8 built-in languages + System Auto (`fromPlatformLocale()`).
- **Performance & JSON Tree Lab**: Seed structured JSON, large (>10 KB) lazy-parsed JSON, sample storage/cookies, and a 500-log batch stress test.

## Running

```bash
cd example
flutter pub get
flutter run
```

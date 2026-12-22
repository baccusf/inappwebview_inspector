import 'dart:collection';
import 'dart:convert';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:inappwebview_inspector/inappwebview_inspector.dart';

/// Interactive JavaScript execution sandbox demonstrating script history,
/// smart DOM serialization, and error diagnostics.
class ScriptExecutionDemoPage extends StatefulWidget {
  const ScriptExecutionDemoPage({super.key});

  @override
  State<ScriptExecutionDemoPage> createState() =>
      _ScriptExecutionDemoPageState();
}

class _ScriptExecutionDemoPageState extends State<ScriptExecutionDemoPage> {
  static const String _webViewId = 'script_demo_webview';
  InAppWebViewController? _controller;

  static const List<({String label, String script})> _snippets = [
    (label: 'document.title', script: 'document.title'),
    (
      label: 'Update DOM',
      script:
          'document.getElementById("output").innerText = "Updated at " + new Date().toLocaleTimeString(); "DOM updated"',
    ),
    (label: 'querySelector("h1")', script: 'document.querySelector("h1")'),
    (label: 'querySelectorAll("p")', script: 'document.querySelectorAll("p")'),
    (label: 'body.classList', script: 'document.body.classList'),
    (
      label: 'Viewport Info',
      script:
          'JSON.stringify({ width: window.innerWidth, height: window.innerHeight, dpr: window.devicePixelRatio })',
    ),
  ];

  @override
  void dispose() {
    _controller?.unregisterInspector();
    super.dispose();
  }

  void _execute(String script) {
    if (!InAppWebViewInspector.isInitialized) return;
    InAppWebViewInspector.instance.executeScript(script);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('JavaScript Execution'),
        actions: [
          TextButton(
            onPressed: InAppWebViewInspector.toggle,
            child: const Text('Inspector'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _snippets
                  .map(
                    (item) => ActionChip(
                      avatar: const Icon(Icons.play_arrow, size: 16),
                      label: Text(item.label),
                      onPressed: () => _execute(item.script),
                    ),
                  )
                  .toList(),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: InAppWebView(
              initialData: InAppWebViewInitialData(
                data: '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Script Execution Demo</title>
</head>
<body class="demo-body ready" style="font-family: -apple-system, sans-serif; padding: 20px;">
  <h1>Script Execution Demo</h1>
  <p>Run quick snippets above or type custom JavaScript inside the Inspector console.</p>
  <div id="output" style="background: #f1f5f9; padding: 16px; border-radius: 8px;">
    Script output will appear here...
  </div>
</body>
</html>
''',
                baseUrl: WebUri('https://script-demo.local/'),
              ),
              onWebViewCreated: (controller) {
                _controller = controller;
                controller.registerInspector(
                  id: _webViewId,
                  url: 'https://script-demo.local/',
                );
              },
              onConsoleMessage: InAppWebViewInspector.handleConsoleMessage,
              initialSettings: InAppWebViewSettings(
                isInspectable: true,
                javaScriptEnabled: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Network (`fetch`/`XHR`) & Storage (`localStorage`, `sessionStorage`,
/// native `CookieManager` `HttpOnly`/`Secure` cookies) interactive lab.
class NetworkStorageLabPage extends StatefulWidget {
  const NetworkStorageLabPage({super.key});

  @override
  State<NetworkStorageLabPage> createState() => _NetworkStorageLabPageState();
}

class _NetworkStorageLabPageState extends State<NetworkStorageLabPage> {
  static const String _webViewId = 'network_storage_lab';
  static const String _demoUrl = 'https://flutter.dev/';

  InAppWebViewController? _controller;
  String _status = 'Ready — open Network or Storage tab to inspect live data.';

  @override
  void dispose() {
    _controller?.unregisterInspector();
    super.dispose();
  }

  Future<void> _fireLiveRequests() async {
    if (!InAppWebViewInspector.isInitialized) return;
    await InAppWebViewInspector.enableNetworkMonitoring(_webViewId);
    await InAppWebViewInspector.instance.executeScript('''
      (async () => {
        try { await fetch('/robots.txt', { method: 'GET' }); } catch (_) {}
        try {
          const xhr = new XMLHttpRequest();
          xhr.open('GET', '/?_inspector_xhr=' + Date.now());
          xhr.send();
        } catch (_) {}
        return 'Fired live fetch & XHR requests';
      })();
    ''');
    if (mounted) {
      setState(() => _status = 'Fired live fetch & XHR requests.');
    }
  }

  void _addSampleNetworkLogs() {
    if (!InAppWebViewInspector.isInitialized) return;
    final now = DateTime.now();
    InAppWebViewInspector.instance.addNetworkLog(
      InAppWebViewInspectorNetworkLog(
        id: 'lab_net_err_${now.microsecondsSinceEpoch}',
        webViewId: _webViewId,
        method: 'POST',
        url: 'https://api.example.com/v1/checkout',
        statusCode: 500,
        statusText: 'Internal Server Error',
        durationMs: 3420,
        requestHeaders: const {'Content-Type': 'application/json'},
        requestBody: '{"cartId":"c-99","amount":4900}',
        responseBody: '{"error":"Payment gateway timeout"}',
        timestamp: now.subtract(const Duration(seconds: 1)),
      ),
    );
    InAppWebViewInspector.instance.addNetworkLog(
      InAppWebViewInspectorNetworkLog(
        id: 'lab_net_ok_${now.microsecondsSinceEpoch}',
        webViewId: _webViewId,
        method: 'GET',
        url: 'https://api.example.com/v1/profile?expand=roles',
        statusCode: 200,
        statusText: 'OK',
        durationMs: 142,
        requestHeaders: const {'Accept': 'application/json'},
        responseHeaders: const {'content-type': 'application/json'},
        responseBody: '{"user":{"id":42,"name":"Ada"},"plan":"pro"}',
        timestamp: now,
      ),
    );
    setState(() => _status = 'Added 200 OK & 500 SLOW sample network logs.');
  }

  Future<void> _seedStorageAndCookies() async {
    final controller = _controller;
    if (controller == null) return;
    await controller.evaluateJavascript(source: '''
      localStorage.setItem("demo_theme", "dark");
      localStorage.setItem("demo_user", JSON.stringify({ id: 7, name: "Ada", roles: ["admin", "qa"] }));
      sessionStorage.setItem("session_step", "checkout");
      document.cookie = "inspector_js_cookie=enabled; path=/";
    ''');
    try {
      await CookieManager.instance().setCookie(
        url: WebUri(_demoUrl),
        name: 'inspector_httponly_session',
        value: 'jwt_demo_token_9f8a',
        isHttpOnly: true,
        isSecure: true,
        webViewController: controller,
      );
    } catch (_) {
      // Safe no-op on platforms where CookieManager.setCookie is unsupported.
    }
    if (mounted) {
      setState(
        () => _status =
            'Seeded localStorage, sessionStorage, JS cookie & HttpOnly/Secure cookie.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Network & Storage Lab'),
        actions: [
          IconButton(
            icon: const Icon(Icons.view_agenda_outlined),
            tooltip: 'Open Network Sheet',
            onPressed: () => InAppWebViewInspector.showBottomSheet(
              context,
              initialTab: InAppWebViewInspectorTab.network,
            ),
          ),
          TextButton(
            onPressed: InAppWebViewInspector.toggle,
            child: const Text('Inspector'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: _fireLiveRequests,
                      icon: const Icon(Icons.http, size: 18),
                      label: const Text('Fire Fetch/XHR'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: _addSampleNetworkLogs,
                      icon: const Icon(Icons.add_chart, size: 18),
                      label: const Text('Sample 200/500'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: _seedStorageAndCookies,
                      icon: const Icon(Icons.storage, size: 18),
                      label: const Text('Seed Storage & HttpOnly'),
                    ),
                    OutlinedButton(
                      onPressed: () => InAppWebViewInspector.showBottomSheet(
                        context,
                        initialTab: InAppWebViewInspectorTab.storage,
                      ),
                      child: const Text('Storage Sheet'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _status,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: InAppWebView(
              initialUrlRequest: URLRequest(url: WebUri(_demoUrl)),
              initialUserScripts: UnmodifiableListView<UserScript>([
                InAppWebViewInspector.createNetworkUserScript(),
              ]),
              onWebViewCreated: (controller) {
                _controller = controller;
                controller.registerInspector(
                  id: _webViewId,
                  url: _demoUrl,
                  enableNetworkMonitoring: true,
                );
              },
              onLoadStop: InAppWebViewInspector.handleLoadStop,
              onUpdateVisitedHistory:
                  InAppWebViewInspector.handleUpdateVisitedHistory,
              onConsoleMessage: InAppWebViewInspector.handleConsoleMessage,
              initialSettings: InAppWebViewSettings(
                isInspectable: true,
                javaScriptEnabled: true,
                domStorageEnabled: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Interactive configuration demo for Dark / Light / System themes, 8 languages
/// + System Auto (`fromPlatformLocale()`), 5-tap trigger, Floating button, and
/// BottomSheet presentation.
class ThemeLanguageTriggersPage extends StatefulWidget {
  final String selectedThemeMode;
  final String selectedLanguageCode;
  final void Function(String themeMode, String languageCode) onApplyConfig;

  const ThemeLanguageTriggersPage({
    super.key,
    required this.selectedThemeMode,
    required this.selectedLanguageCode,
    required this.onApplyConfig,
  });

  @override
  State<ThemeLanguageTriggersPage> createState() =>
      _ThemeLanguageTriggersPageState();
}

class _ThemeLanguageTriggersPageState extends State<ThemeLanguageTriggersPage> {
  static const Map<String, String> _languages = {
    'auto': 'System Auto',
    'en': 'English',
    'ko': '한국어',
    'ja': '日本語',
    'es': 'Español',
    'fr': 'Français',
    'de': 'Deutsch',
    'zh': '简体中文',
    'pt': 'Português',
  };

  late String _themeMode;
  late String _languageCode;
  bool _floatingVisible = InAppWebViewInspector.isFloatingButtonVisible;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.selectedThemeMode;
    _languageCode = widget.selectedLanguageCode;
  }

  void _apply() {
    widget.onApplyConfig(_themeMode, _languageCode);
    setState(() {
      _floatingVisible = InAppWebViewInspector.isFloatingButtonVisible;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Theme, Language & Triggers'),
        actions: [
          TextButton(
            onPressed: InAppWebViewInspector.toggle,
            child: const Text('Inspector'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Theme Preset', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment<String>(
                value: 'dark',
                label: Text('Dark'),
                icon: Icon(Icons.dark_mode, size: 16),
              ),
              ButtonSegment<String>(
                value: 'light',
                label: Text('Light'),
                icon: Icon(Icons.light_mode, size: 16),
              ),
              ButtonSegment<String>(
                value: 'system',
                label: Text('System'),
                icon: Icon(Icons.brightness_auto, size: 16),
              ),
            ],
            selected: <String>{_themeMode},
            onSelectionChanged: (selection) {
              setState(() => _themeMode = selection.first);
              _apply();
            },
          ),
          const SizedBox(height: 20),
          Text(
            'Localization (8 Languages + Auto)',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _languages.entries.map((entry) {
              return ChoiceChip(
                label: Text(entry.value),
                selected: _languageCode == entry.key,
                onSelected: (_) {
                  setState(() => _languageCode = entry.key);
                  _apply();
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Text('Entry Triggers', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          InAppWebViewInspectorGestureTrigger(
            tapCount: 5,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.touch_app,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Tap this card 5 times rapidly within 2 seconds to toggle the Inspector overlay.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Draggable Floating Button'),
            subtitle: const Text(
              'Edge-snapping button with live Console + Network error badge',
            ),
            value: _floatingVisible,
            onChanged: (enabled) {
              if (!InAppWebViewInspector.isInitialized) return;
              if (enabled) {
                InAppWebViewInspector.showFloatingButton();
              } else {
                InAppWebViewInspector.hideFloatingButton();
              }
              setState(() => _floatingVisible = enabled);
            },
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => InAppWebViewInspector.showBottomSheet(context),
            icon: const Icon(Icons.view_agenda_outlined),
            label: const Text('Present Embedded BottomSheet'),
          ),
        ],
      ),
    );
  }
}

/// Demonstrates collapsible JSON Tree, deferred `Parse JSON` for payloads over
/// 10 KB, circular reference handling, and DOM error suggestions.
class ErrorJsonTreeDemoPage extends StatefulWidget {
  const ErrorJsonTreeDemoPage({super.key});

  @override
  State<ErrorJsonTreeDemoPage> createState() => _ErrorJsonTreeDemoPageState();
}

class _ErrorJsonTreeDemoPageState extends State<ErrorJsonTreeDemoPage> {
  static const String _webViewId = 'error_json_demo';
  InAppWebViewController? _controller;

  @override
  void dispose() {
    _controller?.unregisterInspector();
    super.dispose();
  }

  void _emitStructuredJson() {
    if (!InAppWebViewInspector.isInitialized) return;
    InAppWebViewInspector.addCustomConsoleLogs([
      InAppWebViewInspectorConsoleMessage(
        webViewId: _webViewId,
        level: ConsoleMessageLevel.LOG,
        message:
            '>> {"user":{"id":42,"name":"Ada","roles":["admin","dev"]},"flags":{"beta":true,"canary":false},"nullField":null,"latencyMs":128}',
        timestamp: DateTime.now(),
      ),
    ]);
  }

  void _emitLargeJson() {
    if (!InAppWebViewInspector.isInitialized) return;
    final payload = jsonEncode({
      'type': 'large_payload_demo',
      'note': 'Over 10KB payload — tap Parse JSON to expand on demand',
      'items': List.generate(
        180,
        (i) => {
          'id': i,
          'title': 'DevTools Item #$i',
          'status': i % 5 == 0 ? 'warn' : 'ok',
          'tags': ['flutter', 'webview', 'devtools'],
        },
      ),
    });
    InAppWebViewInspector.addCustomConsoleLogs([
      InAppWebViewInspectorConsoleMessage(
        webViewId: _webViewId,
        level: ConsoleMessageLevel.LOG,
        message: '>> $payload',
        timestamp: DateTime.now(),
      ),
    ]);
  }

  void _triggerSyntaxError() {
    if (!InAppWebViewInspector.isInitialized) return;
    InAppWebViewInspector.instance.executeScript('const broken = {{{;');
  }

  void _triggerDomTypeHint() {
    if (!InAppWebViewInspector.isInitialized) return;
    InAppWebViewInspector.instance
        .executeScript('document.querySelectorAll("div")');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Error & JSON Tree'),
        actions: [
          TextButton(
            onPressed: InAppWebViewInspector.toggle,
            child: const Text('Inspector'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: _emitStructuredJson,
                  child: const Text('Nested JSON Tree'),
                ),
                FilledButton.tonal(
                  onPressed: _emitLargeJson,
                  child: const Text('>10KB Lazy JSON'),
                ),
                FilledButton.tonal(
                  onPressed: _triggerSyntaxError,
                  child: const Text('JS Syntax Error'),
                ),
                FilledButton.tonal(
                  onPressed: _triggerDomTypeHint,
                  child: const Text('DOM NodeList Hint'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: InAppWebView(
              initialData: InAppWebViewInitialData(
                data: '''
<!DOCTYPE html>
<html>
<head><meta name="viewport" content="width=device-width, initial-scale=1.0"></head>
<body style="font-family: -apple-system, sans-serif; padding: 20px;">
  <div><h3>Error &amp; JSON Tree Sandbox</h3></div>
  <div><p>Open the Inspector to explore collapsible JSON trees, lazy &gt;10KB parsing, and error diagnostics.</p></div>
</body>
</html>
''',
                baseUrl: WebUri('https://json-demo.local/'),
              ),
              onWebViewCreated: (controller) {
                _controller = controller;
                controller.registerInspector(
                  id: _webViewId,
                  url: 'https://json-demo.local/',
                );
              },
              onConsoleMessage: InAppWebViewInspector.handleConsoleMessage,
              initialSettings: InAppWebViewSettings(
                isInspectable: true,
                javaScriptEnabled: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Benchmarks 500-log batch ingestion (`addCustomConsoleLogs`) and smooth
/// overlay scrolling over a live WebView.
class PerformanceTestingDemoPage extends StatefulWidget {
  const PerformanceTestingDemoPage({super.key});

  @override
  State<PerformanceTestingDemoPage> createState() =>
      _PerformanceTestingDemoPageState();
}

class _PerformanceTestingDemoPageState
    extends State<PerformanceTestingDemoPage> {
  static const String _webViewId = 'perf_demo_webview';
  InAppWebViewController? _controller;
  String _lastResult =
      'Tap a button to ingest batch logs and test smooth scrolling over the live WebView.';

  @override
  void dispose() {
    _controller?.unregisterInspector();
    super.dispose();
  }

  void _ingestBatch(int count) {
    if (!InAppWebViewInspector.isInitialized) return;
    final sw = Stopwatch()..start();
    final now = DateTime.now();
    final batch = List.generate(count, (index) {
      final level = switch (index % 5) {
        0 => ConsoleMessageLevel.ERROR,
        1 => ConsoleMessageLevel.WARNING,
        2 => ConsoleMessageLevel.DEBUG,
        3 => ConsoleMessageLevel.TIP,
        _ => ConsoleMessageLevel.LOG,
      };
      return InAppWebViewInspectorConsoleMessage(
        webViewId: _webViewId,
        level: level,
        message:
            'Stress log #${index + 1} — {"index":${index + 1},"ok":${level != ConsoleMessageLevel.ERROR}}',
        timestamp: now.subtract(Duration(milliseconds: count - index)),
      );
    });
    InAppWebViewInspector.addCustomConsoleLogs(batch);
    sw.stop();
    setState(
      () => _lastResult =
          'Ingested $count logs in ${sw.elapsedMilliseconds} ms (single batch emission).',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Performance Testing'),
        actions: [
          TextButton(
            onPressed: InAppWebViewInspector.toggle,
            child: const Text('Inspector'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _ingestBatch(100),
                      icon: const Icon(Icons.speed, size: 16),
                      label: const Text('+100 Batch'),
                    ),
                    FilledButton.icon(
                      onPressed: () => _ingestBatch(500),
                      icon: const Icon(Icons.bolt, size: 16),
                      label: const Text('+500 Batch'),
                    ),
                    OutlinedButton(
                      onPressed: () {
                        if (InAppWebViewInspector.isInitialized) {
                          InAppWebViewInspector.instance.clearConsoleLogs();
                        }
                        setState(() => _lastResult = 'Cleared console logs.');
                      },
                      child: const Text('Clear'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(_lastResult, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: InAppWebView(
              initialUrlRequest: URLRequest(url: WebUri('https://flutter.dev')),
              onWebViewCreated: (controller) {
                _controller = controller;
                controller.registerInspector(
                  id: _webViewId,
                  url: 'https://flutter.dev',
                );
              },
              onLoadStop: InAppWebViewInspector.handleLoadStop,
              onConsoleMessage: InAppWebViewInspector.handleConsoleMessage,
              initialSettings: InAppWebViewSettings(
                isInspectable: true,
                javaScriptEnabled: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Interactive HTML Element Inspector playground featuring nested cards,
/// distinct margin/padding boxes, links, buttons, and an Open Shadow DOM host.
class ElementInspectorLabPage extends StatefulWidget {
  const ElementInspectorLabPage({super.key});

  @override
  State<ElementInspectorLabPage> createState() =>
      _ElementInspectorLabPageState();
}

class _ElementInspectorLabPageState extends State<ElementInspectorLabPage> {
  static const String _webViewId = 'element_inspector_lab';
  InAppWebViewController? _controller;

  @override
  void dispose() {
    _controller?.unregisterInspector();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Element Inspector Lab'),
        actions: [
          IconButton(
            icon: const Icon(Icons.ads_click),
            tooltip: 'Pick HTML Element',
            onPressed: () {
              InAppWebViewInspector.show();
              InAppWebViewInspector.startElementPicker(webViewId: _webViewId);
            },
          ),
          TextButton(
            onPressed: InAppWebViewInspector.toggle,
            child: const Text('Inspector'),
          ),
        ],
      ),
      body: InAppWebView(
        initialData: InAppWebViewInitialData(
          data: '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Element Inspector Lab</title>
  <style>
    body { font-family: -apple-system, sans-serif; margin: 0; padding: 16px; background: #f8fafc; color: #0f172a; }
    .hero-card { background: #ffffff; border: 2px solid #cbd5e1; border-radius: 14px; padding: 18px; margin: 12px 0; box-shadow: 0 4px 12px rgba(15,23,42,0.08); }
    .badge { display: inline-block; background: #dbeafe; color: #1d4ed8; font-size: 12px; font-weight: 700; padding: 4px 10px; border-radius: 999px; margin-bottom: 8px; }
    .action-row { display: flex; gap: 10px; margin-top: 14px; }
    .btn { padding: 10px 16px; border-radius: 8px; border: none; font-weight: 600; font-size: 14px; }
    .btn-primary { background: #2563eb; color: #ffffff; }
    .btn-ghost { background: #e2e8f0; color: #1e293b; }
    .box-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; margin-top: 14px; }
    .metric-box { background: #fff; border: 1px solid #e2e8f0; border-radius: 10px; padding: 14px; }
    a.demo-link { display: inline-block; margin-top: 12px; color: #2563eb; font-weight: 600; }
  </style>
</head>
<body>
  <section id="hero" class="hero-card" data-testid="hero-section">
    <span class="badge">BOX MODEL &amp; SELECTOR TEST</span>
    <h2 id="hero-title" style="margin: 4px 0 8px 0;">Tap Target Icon to Pick Elements</h2>
    <p class="subtitle" style="margin: 0; color: #475569; line-height: 1.45;">
      Touch &amp; drag across any card, button, link, or Shadow DOM widget below, then release to inspect Box Model, Computed Styles, Attributes, and <code>\$0</code>.
    </p>
    <div class="action-row">
      <button id="buy-btn" class="btn btn-primary" data-action="checkout" onclick="alert('Should NOT fire during pick mode!')">Primary Button</button>
      <button id="cancel-btn" class="btn btn-ghost" aria-label="Secondary action">Secondary</button>
    </div>
    <a class="demo-link" href="https://flutter.dev">Link (blocked while picking) →</a>
  </section>

  <div class="box-grid">
    <div class="metric-box" data-metric="latency">
      <div style="font-size: 12px; color: #64748b;">Latency</div>
      <div style="font-size: 22px; font-weight: 700; color: #16a34a;">42 ms</div>
    </div>
    <div class="metric-box" data-metric="status">
      <div style="font-size: 12px; color: #64748b;">Status</div>
      <div style="font-size: 22px; font-weight: 700; color: #2563eb;">Healthy</div>
    </div>
  </div>

  <div id="shadow-host" style="margin-top: 16px;"></div>
  <script>
    const host = document.getElementById('shadow-host');
    const shadow = host.attachShadow({ mode: 'open' });
    shadow.innerHTML = '<div id="shadow-card" style="background:#1e293b;color:#f8fafc;padding:16px;border-radius:12px;border:1px solid #334155;"><strong id="shadow-title">Open Shadow DOM Card</strong><p style="margin:6px 0 0 0;font-size:13px;color:#94a3b8;">Element Picker recursively inspects inside open shadow roots.</p></div>';
  </script>
</body>
</html>
''',
          baseUrl: WebUri('https://elements-demo.local/'),
        ),
        onWebViewCreated: (controller) {
          _controller = controller;
          controller.registerInspector(
            id: _webViewId,
            url: 'https://elements-demo.local/',
          );
        },
        onConsoleMessage: InAppWebViewInspector.handleConsoleMessage,
        initialSettings: InAppWebViewSettings(
          isInspectable: true,
          javaScriptEnabled: true,
        ),
      ),
    );
  }
}

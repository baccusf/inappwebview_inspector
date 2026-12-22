// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:inappwebview_inspector/inappwebview_inspector.dart';

/// Dedicated console logging playground for generating `log`, `info`, `warn`,
/// `error`, `debug`, JSON, and bulk console messages in real time.
class ConsoleLoggingDemoPage extends StatefulWidget {
  const ConsoleLoggingDemoPage({super.key});

  @override
  State<ConsoleLoggingDemoPage> createState() => _ConsoleLoggingDemoPageState();
}

class _ConsoleLoggingDemoPageState extends State<ConsoleLoggingDemoPage> {
  static const String _webViewId = 'console_demo_webview';
  InAppWebViewController? _controller;

  static const List<({String title, Color color, String script})> _logActions =
      [
    (
      title: 'console.log',
      color: Color(0xFF22C55E),
      script:
          'console.log("Standard log at " + new Date().toLocaleTimeString());',
    ),
    (
      title: 'console.info (INFO)',
      color: Color(0xFF64748B),
      script: 'console.info("Informational message captured by inspector");',
    ),
    (
      title: 'console.warn',
      color: Color(0xFFF59E0B),
      script: 'console.warn("Warning: deprecated API usage detected");',
    ),
    (
      title: 'console.error',
      color: Color(0xFFEF4444),
      script: 'console.error("Error: failed to fetch user profile (500)");',
    ),
    (
      title: 'console.debug',
      color: Color(0xFF38BDF8),
      script: 'console.debug("Debug state: { step: 2, retryCount: 1 }");',
    ),
    (
      title: 'Structured JSON Log',
      color: Color(0xFF3B82F6),
      script:
          'console.log(JSON.stringify({ user: { id: 42, name: "Ada" }, roles: ["admin", "qa"], active: true }));',
    ),
  ];

  @override
  void dispose() {
    _controller?.unregisterInspector();
    super.dispose();
  }

  void _runScript(String script) {
    _controller?.evaluateJavascript(source: script);
  }

  void _emitFlutterInfoAndBulk() {
    if (!InAppWebViewInspector.isInitialized) return;
    final now = DateTime.now();
    InAppWebViewInspector.addCustomConsoleLogs([
      InAppWebViewInspectorConsoleMessage(
        webViewId: _webViewId,
        level: ConsoleMessageLevel.TIP,
        message: 'Flutter TIP / INFO diagnostic message',
        timestamp: now.subtract(const Duration(milliseconds: 600)),
      ),
      InAppWebViewInspectorConsoleMessage(
        webViewId: _webViewId,
        level: ConsoleMessageLevel.WARNING,
        message: 'Batch warning sample',
        timestamp: now.subtract(const Duration(milliseconds: 400)),
      ),
      InAppWebViewInspectorConsoleMessage(
        webViewId: _webViewId,
        level: ConsoleMessageLevel.ERROR,
        message: 'Batch error sample',
        timestamp: now.subtract(const Duration(milliseconds: 200)),
      ),
      InAppWebViewInspectorConsoleMessage(
        webViewId: _webViewId,
        level: ConsoleMessageLevel.LOG,
        message:
            '>> {"batch":true,"count":4,"tags":["console","filter","json"]}',
        timestamp: now,
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Console Logging'),
        actions: [
          TextButton(
            onPressed: InAppWebViewInspector.toggle,
            child: const Text('Inspector'),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Tap buttons below to emit console messages into the active WebView and inspect level filters (All, LOG, WARN, ERR, DBG, INFO, ★ Saved).',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _logActions.map((action) {
                    return FilledButton.tonal(
                      style: FilledButton.styleFrom(
                        foregroundColor: action.color,
                      ),
                      onPressed: () => _runScript(action.script),
                      child: Text(action.title),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _emitFlutterInfoAndBulk,
                        icon: const Icon(Icons.layers, size: 16),
                        label: const Text('Bulk + INFO'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          if (InAppWebViewInspector.isInitialized) {
                            InAppWebViewInspector.instance.clearConsoleLogs();
                          }
                        },
                        icon: const Icon(Icons.delete_outline, size: 16),
                        label: const Text('Clear Logs'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            flex: 2,
            child: InAppWebView(
              initialData: InAppWebViewInitialData(
                data: '''
<!DOCTYPE html>
<html>
<head><meta name="viewport" content="width=device-width, initial-scale=1.0"></head>
<body style="font-family: -apple-system, sans-serif; padding: 16px; color: #334155;">
  <h3 style="margin-top: 0;">Console Logging Sandbox</h3>
  <p>Open the Inspector to watch live console events as you tap the controls above.</p>
</body>
</html>
''',
                baseUrl: WebUri('https://console-demo.local/'),
              ),
              onWebViewCreated: (controller) {
                _controller = controller;
                controller.registerInspector(
                  id: _webViewId,
                  url: 'https://console-demo.local/',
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

import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:inappwebview_inspector/inappwebview_inspector.dart';

void main() {
  // Simple initialization - show() will always auto-inject UI
  if (kDebugMode) {
    InAppWebViewInspector.initializeDevelopment(
      enableScriptHistory: true,
      maxScriptHistoryCount: 25, // Allow more scripts in history
      localizations: InAppWebViewInspectorLocalizations
          .english, // Change this to test other languages
    );
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WebView Inspector Demo - Zero Setup Auto UI Injection',
      // Optional: Add navigatorKey for optimal performance
      navigatorKey: InAppWebViewInspector.navigatorKey,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const WebViewExample(),
    );
  }
}

class WebViewExample extends StatefulWidget {
  const WebViewExample({super.key});

  @override
  State<WebViewExample> createState() => _WebViewExampleState();
}

class _WebViewExampleState extends State<WebViewExample> {
  InAppWebViewController? _webViewController;
  String _currentUrl = 'https://flutter.dev';
  bool _useLightTheme = false;
  bool _isFloatingButtonShown = false;

  // WebView identifier used throughout the class
  final String _webViewId = 'primary_webview';

  final List<String> _testUrls = [
    'https://flutter.dev',
    'https://pub.dev',
    'https://github.com',
    'https://stackoverflow.com',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const InAppWebViewInspectorGestureTrigger(
          tapCount: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('WebView Inspector Demo'),
              Text(
                'Tap 5x here or use toolbar buttons',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isFloatingButtonShown
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
            ),
            onPressed: _toggleFloatingButton,
            tooltip: 'Toggle Draggable Floating Trigger Button',
          ),
          IconButton(
            icon: Icon(_useLightTheme ? Icons.dark_mode : Icons.light_mode),
            onPressed: _toggleInspectorTheme,
            tooltip: 'Switch Inspector Theme (Dark / Light)',
          ),
          IconButton(
            icon: const Icon(Icons.view_agenda_outlined),
            onPressed: _openEmbeddedPanelSheet,
            tooltip: 'Open Embedded Inspector Panel (BottomSheet)',
          ),
          IconButton(
            icon: const Icon(Icons.bug_report),
            onPressed: InAppWebViewInspector.toggle,
            tooltip: 'Toggle Floating Inspector Overlay',
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: _showInfoDialog,
            tooltip: 'About This Demo',
          ),
        ],
      ),
      body: Column(
        children: [
          // URL selector
          Container(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                const Text('URL: '),
                Expanded(
                  child: DropdownButton<String>(
                    value: _currentUrl,
                    isExpanded: true,
                    items: _testUrls.map((url) {
                      return DropdownMenuItem(
                        value: url,
                        child: Text(url),
                      );
                    }).toList(),
                    onChanged: (String? newUrl) {
                      if (newUrl != null) {
                        setState(() {
                          _currentUrl = newUrl;
                        });
                        _webViewController?.loadUrl(
                          urlRequest: URLRequest(url: WebUri(newUrl)),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // WebView - Inspector UI will be auto-injected when show() is called
          Expanded(
            child: InAppWebView(
              initialUrlRequest: URLRequest(url: WebUri(_currentUrl)),
              onWebViewCreated: (controller) {
                _webViewController = controller;

                // Register this WebView via controller extension (remembers ID automatically)
                controller.registerInspector(
                  id: _webViewId,
                  url: _currentUrl,
                );
              },
              onLoadStop: (controller, url) {
                // Update URL in inspector without repeating WebView ID
                controller.updateInspectorUrl(url);

                if (url != null) {
                  final urlString = url.toString();

                  // Only update _currentUrl if it's in our predefined list
                  // to avoid DropdownButton assertion errors
                  final matchingUrl = _testUrls.firstWhere(
                    (testUrl) => urlString.startsWith(testUrl),
                    orElse: () => _currentUrl, // Keep current if no match
                  );

                  if (matchingUrl != _currentUrl) {
                    setState(() {
                      _currentUrl = matchingUrl;
                    });
                  }
                }
              },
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
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            onPressed: _executeTestScript,
            tooltip:
                'Execute Random Test Script\n(Try multiple times to see script history!)',
            heroTag: 'execute',
            child: const Icon(Icons.play_arrow),
          ),
          const SizedBox(height: 10),
          FloatingActionButton.small(
            onPressed: _seedSampleStorage,
            tooltip: 'Seed Sample Storage & Cookies',
            heroTag: 'storage',
            child: const Icon(Icons.storage),
          ),
          const SizedBox(height: 10),
          FloatingActionButton.small(
            onPressed: _addTestLogs,
            tooltip: 'Add Test Console Logs',
            heroTag: 'logs',
            child: const Icon(Icons.message),
          ),
        ],
      ),
    );
  }

  void _executeTestScript() {
    // Create a variety of test scripts to demonstrate the memory-based script history
    // and new enhanced error handling
    final testScripts = [
      '''
        // Test script 1: Basic console logging
        console.log("🚀 WebView Inspector Demo");
        console.warn("⚠️ Warning: This is a test");
        console.error("❌ Error: This is also a test");
        "Basic logging test completed";
      ''',
      '''
        // Test script 2: DOM manipulation
        const title = document.title;
        console.log("📄 Current page title:", title);
        document.body.style.backgroundColor = "lightblue";
        "DOM manipulation completed";
      ''',
      '''
        // Test script 3: Browser information
        const info = {
          userAgent: navigator.userAgent,
          viewport: window.innerWidth + "x" + window.innerHeight,
          url: window.location.href,
          cookies: document.cookie || "No cookies"
        };
        console.log("🌐 Browser info:", info);
        JSON.stringify(info, null, 2);
      ''',
      '''
        // Test script 4: Performance testing
        const start = performance.now();
        for(let i = 0; i < 10000; i++) { /* Simple loop */ }
        const end = performance.now();
        const duration = end - start;
        console.log("⏱️ Performance test:", duration + "ms");
        "Performance test: " + duration.toFixed(2) + "ms";
      ''',
      '''
        // Test script 5: Local storage
        localStorage.setItem("inspector-test", "Hello from Inspector!");
        const stored = localStorage.getItem("inspector-test");
        console.log("💾 Local storage test:", stored);
        stored || "Local storage not available";
      ''',
      // NEW: Test scripts to demonstrate improved error handling
      '''
        // Test script 6: DOM element selection (improved handling)
        document.querySelector("h1");
      ''',
      '''
        // Test script 7: NodeList handling (improved handling)
        document.querySelectorAll("p");
      ''',
      '''
        // Test script 8: Class list handling (improved handling)
        document.body.classList;
      ''',
      '''
        // Test script 9: Style object handling (improved handling)
        document.body.style;
      ''',
      '''
        // Test script 10: Function handling (improved handling)
        document.querySelector;
      '''
    ];

    // Execute a random test script
    final randomIndex = DateTime.now().millisecond % testScripts.length;
    InAppWebViewInspector.instance.executeScript(testScripts[randomIndex]);
  }

  void _toggleFloatingButton() {
    setState(() {
      _isFloatingButtonShown = !_isFloatingButtonShown;
    });
    if (_isFloatingButtonShown) {
      InAppWebViewInspector.showFloatingButton(
        theme: _useLightTheme
            ? InAppWebViewInspectorTheme.light
            : InAppWebViewInspectorTheme.dark,
      );
    } else {
      InAppWebViewInspector.hideFloatingButton();
    }
  }

  void _toggleInspectorTheme() {
    setState(() {
      _useLightTheme = !_useLightTheme;
    });
    final wasVisible = InAppWebViewInspector.isVisible;
    final existingLogs = InAppWebViewInspector.isInitialized
        ? InAppWebViewInspector.instance.consoleLogs
        : const <InAppWebViewInspectorConsoleMessage>[];
    final existingNetworkLogs = InAppWebViewInspector.isInitialized
        ? InAppWebViewInspector.instance.networkLogs
        : const <InAppWebViewInspectorNetworkLog>[];
    final wasAutoStart = InAppWebViewInspector.isNetworkAutoStartEnabled;

    InAppWebViewInspector.initializeDevelopment(
      enableScriptHistory: true,
      maxScriptHistoryCount: 25,
      enableNetworkMonitoring: wasAutoStart,
      localizations: InAppWebViewInspectorLocalizations.english,
      theme: _useLightTheme
          ? InAppWebViewInspectorTheme.light
          : InAppWebViewInspectorTheme.dark,
    );
    if (_webViewController != null) {
      _webViewController!.registerInspector(
        id: _webViewId,
        url: _currentUrl,
      );
    }
    if (existingLogs.isNotEmpty) {
      InAppWebViewInspector.addCustomConsoleLogs(
        existingLogs.reversed.toList(),
      );
    }
    for (final netLog in existingNetworkLogs.reversed) {
      InAppWebViewInspector.instance.addNetworkLog(netLog);
    }
    if (wasVisible) {
      InAppWebViewInspector.show();
    }
  }

  void _openEmbeddedPanelSheet() {
    final theme = _useLightTheme
        ? InAppWebViewInspectorTheme.light
        : InAppWebViewInspectorTheme.dark;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.65,
        child: Column(
          children: [
            const SizedBox(height: 8),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: theme.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: InAppWebViewInspectorPanel(theme: theme),
            ),
          ],
        ),
      ),
    );
  }

  void _seedSampleStorage() {
    InAppWebViewInspector.instance.executeScript('''
      localStorage.setItem("demo_theme", "dark");
      localStorage.setItem("demo_user", JSON.stringify({ id: 7, name: "Ada", roles: ["admin", "qa"] }));
      sessionStorage.setItem("session_step", "checkout");
      document.cookie = "inspector_demo=enabled; path=/";
      "Seeded sample localStorage, sessionStorage, and cookie entries";
    ''');
  }

  void _addTestLogs() {
    // Add sample logs including structured JSON to showcase JSON Tree Viewer
    final testMessages = [
      InAppWebViewInspectorConsoleMessage(
        webViewId: _webViewId,
        level: ConsoleMessageLevel.LOG,
        message: 'Test log message from Flutter',
        source: 'Flutter',
        line: 1,
        timestamp: DateTime.now(),
      ),
      InAppWebViewInspectorConsoleMessage(
        webViewId: _webViewId,
        level: ConsoleMessageLevel.LOG,
        message:
            '>> {"user":{"id":42,"name":"Ada","roles":["admin","dev"]},"active":true,"latencyMs":128}',
        source: null,
        line: null,
        timestamp: DateTime.now().subtract(const Duration(milliseconds: 500)),
      ),
      InAppWebViewInspectorConsoleMessage(
        webViewId: _webViewId,
        level: ConsoleMessageLevel.WARNING,
        message: 'Test warning message from Flutter',
        source: 'Flutter',
        line: 2,
        timestamp: DateTime.now().subtract(const Duration(seconds: 1)),
      ),
      InAppWebViewInspectorConsoleMessage(
        webViewId: _webViewId,
        level: ConsoleMessageLevel.ERROR,
        message: 'Test error message from Flutter',
        source: 'Flutter',
        line: 3,
        timestamp: DateTime.now().subtract(const Duration(seconds: 2)),
      ),
    ];

    for (final message in testMessages) {
      InAppWebViewInspector.instance.addCustomConsoleLog(message);
    }

    // Add sample network logs to showcase Network tab (filters, SLOW badge, JSON Tree, cURL)
    final now = DateTime.now();
    InAppWebViewInspector.instance.addNetworkLog(
      InAppWebViewInspectorNetworkLog(
        id: 'demo_net_1_${now.microsecondsSinceEpoch}',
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
    InAppWebViewInspector.instance.addNetworkLog(
      InAppWebViewInspectorNetworkLog(
        id: 'demo_net_2_${now.microsecondsSinceEpoch}',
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
  }

  void _showInfoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🔍 WebView Inspector Demo'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '🎉 Zero Setup Auto UI Injection:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(height: 8),
              Text('• show() always auto-injects UI - no configuration needed'),
              Text('• Zero setup required - just call toggle()'),
              Text('• Automatic context discovery via WidgetsBinding'),
              Text('• Works in debug mode when inspector is initialized'),
              Text('• No manual Widget placement in your UI code'),
              Text('• Optional NavigatorKey for optimal performance'),
              SizedBox(height: 16),
              Text(
                '🚀 How to Use:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(height: 8),
              Text('1. Initialize inspector in main()'),
              Text(
                  '2. Open via bug icon, 5-tap title gesture, floating button, or BottomSheet'),
              Text(
                  '3. Switch between Console, Network, Storage, and Info DevTools tabs'),
              Text(
                  '4. Opt-in to live fetch/XHR capture in Network tab & copy as cURL'),
              Text(
                  '5. Use the FABs to seed logs, storage/cookies, and test scripts'),
              SizedBox(height: 16),
              Text(
                '⚙️ Implementation Details:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(height: 8),
              Text('• Simplified API - show() always attempts injection'),
              Text('• Auto Context Discovery via WidgetsBinding'),
              Text('• NavigatorKey fallback for optimal performance'),
              Text('• OverlayEntry-based UI injection system'),
              Text('• User controls initialization in debug mode'),
              Text('• Smart retry mechanism with developer guidance'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    // Unregister the WebView using controller extension
    _webViewController?.unregisterInspector();
    super.dispose();
  }
}

import 'dart:async';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inappwebview_inspector/inappwebview_inspector.dart';

/// Custom interface implementation verifying widget works without impl downcasting.
class _CustomInspector implements InAppWebViewInspectorInterface {
  final InAppWebViewInspectorConfig _config;
  final List<InAppWebViewInspectorConsoleMessage> _logs = [];
  final List<InAppWebViewInspectorNetworkLog> _networkLogs = [];
  final Map<String, InAppWebViewInspectorInstance> _webViews = {};
  final StreamController<List<InAppWebViewInspectorConsoleMessage>> _logsCtrl =
      StreamController.broadcast();
  final StreamController<List<InAppWebViewInspectorNetworkLog>>
      _networkLogsCtrl = StreamController.broadcast();
  final StreamController<bool> _networkAutoStartCtrl =
      StreamController.broadcast();
  bool _networkAutoStart = false;
  final StreamController<String> _activeCtrl = StreamController.broadcast();
  final StreamController<bool> _visibleCtrl = StreamController.broadcast();
  final StreamController<bool> _enabledCtrl = StreamController.broadcast();
  final StreamController<Map<String, InAppWebViewInspectorInstance>>
      _webViewsCtrl = StreamController.broadcast();

  bool _visible = true;
  bool _enabled = true;
  String _activeId = '';

  _CustomInspector(this._config);

  @override
  InAppWebViewInspectorConfig get config => _config;

  @override
  Stream<List<InAppWebViewInspectorConsoleMessage>> get consoleLogsStream =>
      _logsCtrl.stream;

  @override
  Stream<List<InAppWebViewInspectorNetworkLog>> get networkLogsStream =>
      _networkLogsCtrl.stream;

  @override
  Stream<bool> get isNetworkAutoStartEnabledStream =>
      _networkAutoStartCtrl.stream;

  @override
  Stream<String> get activeWebViewIdStream => _activeCtrl.stream;

  @override
  Stream<bool> get isInspectorVisibleStream => _visibleCtrl.stream;

  @override
  Stream<bool> get isInspectorEnabledStream => _enabledCtrl.stream;

  @override
  Stream<Map<String, InAppWebViewInspectorInstance>> get webViewsStream =>
      _webViewsCtrl.stream;

  @override
  List<InAppWebViewInspectorConsoleMessage> get consoleLogs =>
      List.unmodifiable(_logs);

  @override
  List<InAppWebViewInspectorNetworkLog> get networkLogs =>
      List.unmodifiable(_networkLogs);

  @override
  String get activeWebViewId => _activeId;

  @override
  Map<String, InAppWebViewInspectorInstance> get webViews =>
      Map.unmodifiable(_webViews);

  @override
  bool get isInspectorVisible => _visible;

  @override
  bool get isInspectorEnabled => _enabled;

  @override
  void addCustomConsoleLog(InAppWebViewInspectorConsoleMessage message) {
    _logs.insert(0, message);
    _logsCtrl.add(List.unmodifiable(_logs));
  }

  @override
  void addConsoleLog(String webViewId, ConsoleMessage message) {
    addCustomConsoleLog(
      InAppWebViewInspectorConsoleMessage(
        webViewId: webViewId,
        level: message.messageLevel,
        message: message.message,
        timestamp: DateTime.now(),
      ),
    );
  }

  @override
  void addConsoleLogs(String webViewId, List<ConsoleMessage> messages) {
    for (final msg in messages) {
      addConsoleLog(webViewId, msg);
    }
  }

  @override
  void addCustomConsoleLogs(
    List<InAppWebViewInspectorConsoleMessage> messages,
  ) {
    for (final msg in messages) {
      addCustomConsoleLog(msg);
    }
  }

  @override
  void clearConsoleLogs() {
    _logs.clear();
    _logsCtrl.add(const []);
  }

  @override
  void addNetworkLog(InAppWebViewInspectorNetworkLog log) {
    _networkLogs.insert(0, log);
    _networkLogsCtrl.add(List.unmodifiable(_networkLogs));
  }

  @override
  void clearNetworkLogs() {
    _networkLogs.clear();
    _networkLogsCtrl.add(const []);
  }

  @override
  bool isNetworkMonitoringEnabledFor(String webViewId) => false;

  @override
  Future<bool> enableNetworkMonitoringForWebView(String webViewId) async =>
      false;

  @override
  Future<bool> disableNetworkMonitoringForWebView(String webViewId) async =>
      false;

  @override
  bool get isNetworkAutoStartEnabled => _networkAutoStart;

  @override
  void setNetworkAutoStart(bool enabled) {
    _networkAutoStart = enabled;
    _networkAutoStartCtrl.add(enabled);
  }

  @override
  void registerWebView(
    String id,
    InAppWebViewController controller,
    String url, {
    bool? enableNetworkMonitoring,
  }) {}

  @override
  void unregisterWebView(String id) {}

  @override
  void setActiveWebView(String id) {
    _activeId = id;
    _activeCtrl.add(_activeId);
  }

  @override
  void setWebViewVisibility(String id, bool isVisible) {}

  @override
  void updateWebViewUrl(String id, String url) {}

  @override
  Future<void> executeScript(String script) async {}

  @override
  void showInspector() {
    _visible = true;
    _visibleCtrl.add(true);
  }

  @override
  void hideInspector() {
    _visible = false;
    _visibleCtrl.add(false);
  }

  @override
  void toggleInspectorVisibility() {
    if (_visible) {
      hideInspector();
    } else {
      showInspector();
    }
  }

  @override
  void enableInspector() {
    _enabled = true;
    _enabledCtrl.add(true);
  }

  @override
  void disableInspector() {
    _enabled = false;
    _visible = false;
    _enabledCtrl.add(false);
    _visibleCtrl.add(false);
  }

  @override
  void toggleInspectorEnabled() {
    if (_enabled) {
      disableInspector();
    } else {
      enableInspector();
    }
  }

  @override
  void dispose() {
    _logsCtrl.close();
    _activeCtrl.close();
    _visibleCtrl.close();
    _enabledCtrl.close();
    _webViewsCtrl.close();
  }
}

void main() {
  tearDown(() {
    InAppWebViewInspector.dispose();
    InAppWebViewInspectorOverlayManager.reset();
  });

  group('InAppWebViewInspectorLocalizations', () {
    test('getByLanguageCode handles BCP-47 hyphen and underscore tags', () {
      expect(
        InAppWebViewInspectorLocalizations.getByLanguageCode('ko-KR'),
        InAppWebViewInspectorLocalizations.korean,
      );
      expect(
        InAppWebViewInspectorLocalizations.getByLanguageCode('ko_KR'),
        InAppWebViewInspectorLocalizations.korean,
      );
      expect(
        InAppWebViewInspectorLocalizations.getByLanguageCode('zh-Hans-CN'),
        InAppWebViewInspectorLocalizations.chineseSimplified,
      );
      expect(
        InAppWebViewInspectorLocalizations.getByLanguageCode('pt-BR'),
        InAppWebViewInspectorLocalizations.portuguese,
      );
      expect(
        InAppWebViewInspectorLocalizations.getByLanguageCode('ja-JP'),
        InAppWebViewInspectorLocalizations.japanese,
      );
      expect(
        InAppWebViewInspectorLocalizations.getByLanguageCode('unknown'),
        InAppWebViewInspectorLocalizations.english,
      );
    });

    test('Korean preset localizes consoleOutput and relative time labels', () {
      const ko = InAppWebViewInspectorLocalizations.korean;
      final now = DateTime(2026, 12, 20, 12, 0, 0);

      expect(ko.consoleOutput, '콘솔 출력');
      expect(ko.formatUsageCount(5), '5회');
      expect(
        ko.formatTimeAgo(now.subtract(const Duration(seconds: 20)), now: now),
        '방금 전',
      );
      expect(
        ko.formatTimeAgo(now.subtract(const Duration(minutes: 10)), now: now),
        '10분 전',
      );
      expect(
        ko.formatTimeAgo(now.subtract(const Duration(hours: 3)), now: now),
        '3시간 전',
      );
      expect(
        ko.formatTimeAgo(now.subtract(const Duration(days: 2)), now: now),
        '2일 전',
      );
    });

    test(
      'English preset formats usage count and relative time without Korean',
      () {
        const en = InAppWebViewInspectorLocalizations.english;
        final now = DateTime(2026, 12, 20, 12, 0, 0);

        expect(en.formatUsageCount(3), '3x');
        expect(
          en.formatTimeAgo(now.subtract(const Duration(seconds: 10)), now: now),
          'Just now',
        );
        expect(
          en.formatTimeAgo(now.subtract(const Duration(minutes: 5)), now: now),
          '5m ago',
        );
        expect(
          en.formatTimeAgo(now.subtract(const Duration(hours: 2)), now: now),
          '2h ago',
        );
        expect(
          en.formatTimeAgo(now.subtract(const Duration(days: 4)), now: now),
          '4d ago',
        );
      },
    );

    test(
      'custom localization constructor preserves backward compatibility',
      () {
        const custom = InAppWebViewInspectorLocalizations(
          activeWebView: 'WebView:',
          javascriptPlaceholder: 'JS...',
          execute: 'Run',
          history: 'Recent',
          consoleOutput: 'Logs',
          noHistory: 'Empty',
          noWebViewAvailable: 'None',
        );

        expect(custom.title, 'WebView Inspector');
        expect(custom.minimizeTooltip, 'Minimize');
        expect(custom.formatUsageCount(2), '2x');
      },
    );
  });

  group('Localized UI and interface abstraction', () {
    testWidgets('English UI renders zero hardcoded Korean strings', (
      tester,
    ) async {
      InAppWebViewInspector.initializeDevelopment(
        localizations: InAppWebViewInspectorLocalizations.english,
      );
      InAppWebViewInspector.instance.showInspector();

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [SizedBox.expand(), InAppWebViewInspectorWidget()],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('WebView Inspector'), findsOneWidget);
      expect(find.text('No WebView available'), findsOneWidget);
      expect(find.byTooltip('Minimize'), findsOneWidget);
      expect(find.byTooltip('Maximize'), findsOneWidget);
      expect(find.byTooltip('Hide Inspector'), findsOneWidget);

      // Open history popup and check localized usage count / time
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();

      expect(find.text('History'), findsOneWidget);
      expect(find.text('15x'), findsOneWidget);
      expect(find.text('방금 전'), findsNothing);
      expect(find.textContaining('회'), findsNothing);
    });

    testWidgets(
      'widget works reactively with custom InAppWebViewInspectorInterface',
      (tester) async {
        final custom = _CustomInspector(
          const InAppWebViewInspectorConfig(
            localizations: InAppWebViewInspectorLocalizations.japanese,
          ),
        );
        addTearDown(custom.dispose);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  const SizedBox.expand(),
                  InAppWebViewInspectorWidget(inspector: custom),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Japanese localized UI from custom interface's config
        expect(find.text('アクティブWebView:'), findsOneWidget);
        expect(find.text('実行'), findsOneWidget);

        // Push a reactive log through the custom interface's stream
        custom.addCustomConsoleLog(
          InAppWebViewInspectorConsoleMessage(
            webViewId: 'custom_wv',
            level: ConsoleMessageLevel.LOG,
            message: 'hello from custom interface',
            timestamp: DateTime.now(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('hello from custom interface'), findsOneWidget);
      },
    );
  });
}

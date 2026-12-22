import 'dart:async';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inappwebview_inspector/inappwebview_inspector.dart';

/// Custom subclass extending [InAppWebViewInspectorBase], verifying that
/// widgets work cleanly without impl downcasting or stubbing every method.
class _CustomInspector extends InAppWebViewInspectorBase {
  InAppWebViewInspectorConfig _config;
  final List<InAppWebViewInspectorConsoleMessage> _logs = [];
  final StreamController<List<InAppWebViewInspectorConsoleMessage>> _logsCtrl =
      StreamController.broadcast();
  final StreamController<InAppWebViewInspectorConfig> _configCtrl =
      StreamController.broadcast();
  final StreamController<bool> _visibleCtrl = StreamController.broadcast();

  bool _visible = true;

  _CustomInspector(this._config);

  @override
  InAppWebViewInspectorConfig get config => _config;

  @override
  void updateConfig(InAppWebViewInspectorConfig config) {
    _config = config;
    _configCtrl.add(_config);
  }

  @override
  Stream<InAppWebViewInspectorConfig> get configStream => _configCtrl.stream;

  @override
  Stream<List<InAppWebViewInspectorConsoleMessage>> get consoleLogsStream =>
      _logsCtrl.stream;

  @override
  Stream<bool> get isInspectorVisibleStream => _visibleCtrl.stream;

  @override
  List<InAppWebViewInspectorConsoleMessage> get consoleLogs =>
      List.unmodifiable(_logs);

  @override
  bool get isInspectorVisible => _visible;

  @override
  void addCustomConsoleLog(InAppWebViewInspectorConsoleMessage message) {
    _logs.insert(0, message);
    _logsCtrl.add(List.unmodifiable(_logs));
  }

  @override
  void clearConsoleLogs() {
    _logs.clear();
    _logsCtrl.add(const []);
  }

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
  void dispose() {
    _logsCtrl.close();
    _configCtrl.close();
    _visibleCtrl.close();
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

        // Reactive configStream update on custom subclass
        custom.updateConfig(
          custom.config.copyWith(
            localizations: InAppWebViewInspectorLocalizations.korean,
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text(InAppWebViewInspectorLocalizations.korean.activeWebView),
          findsOneWidget,
        );
        expect(find.text('실행'), findsOneWidget);
      },
    );
  });

  group('Runtime config updates & InAppWebViewInspectorBase', () {
    test('InAppWebViewInspectorConfig.copyWith updates selected fields', () {
      Widget wrapper(BuildContext context, Widget child) => child;
      final base = InAppWebViewInspectorConfig(
        maxConsoleLogCount: 100,
        maxNetworkLogCount: 50,
        theme: InAppWebViewInspectorTheme.dark,
        localizations: InAppWebViewInspectorLocalizations.english,
        overlayWrapper: wrapper,
      );

      final updated = base.copyWith(
        maxConsoleLogCount: 250,
        theme: InAppWebViewInspectorTheme.light,
        localizations: InAppWebViewInspectorLocalizations.korean,
      );

      expect(updated.maxConsoleLogCount, 250);
      expect(updated.maxNetworkLogCount, 50);
      expect(updated.theme, InAppWebViewInspectorTheme.light);
      expect(updated.localizations, InAppWebViewInspectorLocalizations.korean);
      expect(updated.overlayWrapper, same(wrapper));
    });

    test(
        'updateConfig trims logs when limits decrease and preserves newer logs',
        () {
      InAppWebViewInspector.initializeDevelopment(maxConsoleLogCount: 10);
      final inspector = InAppWebViewInspector.instance;

      for (var i = 0; i < 6; i++) {
        inspector.addCustomConsoleLog(
          InAppWebViewInspectorConsoleMessage(
            webViewId: 'wv',
            level: ConsoleMessageLevel.LOG,
            message: 'log-$i',
            timestamp: DateTime.now(),
          ),
        );
      }
      expect(inspector.consoleLogs.length, 6);

      InAppWebViewInspector.updateConfig(
        inspector.config.copyWith(maxConsoleLogCount: 3),
      );

      expect(inspector.config.maxConsoleLogCount, 3);
      expect(inspector.consoleLogs.length, 3);
      expect(inspector.consoleLogs.first.message, 'log-5');
    });

    testWidgets(
      'setTheme and setLocalizations update Widget, Panel, and FloatingButton reactively without losing logs',
      (tester) async {
        InAppWebViewInspector.initializeDevelopment(
          theme: InAppWebViewInspectorTheme.dark,
          localizations: InAppWebViewInspectorLocalizations.english,
        );
        InAppWebViewInspector.instance.showInspector();
        InAppWebViewInspector.instance.addCustomConsoleLog(
          InAppWebViewInspectorConsoleMessage(
            webViewId: 'wv',
            level: ConsoleMessageLevel.LOG,
            message: 'preserved-log-entry',
            timestamp: DateTime.now(),
          ),
        );

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  SizedBox.expand(),
                  InAppWebViewInspectorWidget(),
                  InAppWebViewInspectorFloatingButton(),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Execute'), findsOneWidget);
        expect(find.text('preserved-log-entry'), findsOneWidget);

        // Switch localization and theme at runtime
        InAppWebViewInspector.setLocalizations(
          InAppWebViewInspectorLocalizations.korean,
        );
        InAppWebViewInspector.setTheme(InAppWebViewInspectorTheme.light);
        await tester.pumpAndSettle();

        expect(find.text('실행'), findsOneWidget);
        expect(find.text('preserved-log-entry'), findsOneWidget);
        expect(
          InAppWebViewInspector.instance.config.theme,
          InAppWebViewInspectorTheme.light,
        );

        // Verify FloatingButton picked up the light theme accent color
        final bugIcon = tester.widget<Icon>(find.byIcon(Icons.bug_report));
        expect(bugIcon.color, InAppWebViewInspectorTheme.light.accent);
      },
    );

    test('InAppWebViewInspectorBase provides safe default no-op behavior',
        () async {
      final base = _MinimalBaseInspector();
      expect(base.config, InAppWebViewInspectorConfig.defaultConfig);
      expect(base.consoleLogs, isEmpty);
      expect(base.networkLogs, isEmpty);
      expect(base.webViews, isEmpty);
      expect(base.activeWebViewId, isEmpty);
      expect(base.isInspectorVisible, isFalse);
      expect(base.isInspectorEnabled, isFalse);
      expect(base.isElementPickerActive, isFalse);
      expect(base.selectedElement, isNull);
      expect(await base.startElementPicker(), isFalse);
      expect(await base.stopElementPicker(), isFalse);
      expect(await base.clearElementHighlight(), isFalse);
      expect(await base.deleteSelectedElement(), isNull);
      expect(await base.undoElementDelete(), isNull);
      expect(await base.duplicateSelectedElement(), isNull);
      expect(await base.setSelectedElementText('hi'), isNull);
      expect(await base.setSelectedElementAttribute('id', 'a'), isNull);
      expect(await base.removeSelectedElementAttribute('id'), isNull);
      expect(await base.setSelectedElementStyle('color', 'red'), isNull);
      expect(await base.insertChildHtmlIntoSelectedElement('<p/>'), isNull);
      base.dispose();
    });
  });
}

class _MinimalBaseInspector extends InAppWebViewInspectorBase {}

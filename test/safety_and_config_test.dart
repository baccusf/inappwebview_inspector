// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inappwebview_inspector/inappwebview_inspector.dart';

/// Minimal fake controller for unit/widget testing without a native WebView.
class _FakeInAppWebViewController implements InAppWebViewController {
  final Future<dynamic> Function(String source)? onEvaluate;
  final List<String> evaluatedSources = [];

  _FakeInAppWebViewController({this.onEvaluate});

  @override
  Future<dynamic> evaluateJavascript({
    required String source,
    ContentWorld? contentWorld,
  }) async {
    evaluatedSources.add(source);
    if (onEvaluate != null) {
      return onEvaluate!(source);
    }
    return 'ok';
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  tearDown(() {
    InAppWebViewInspector.dispose();
    InAppWebViewInspectorOverlayManager.reset();
  });

  group('Uninitialized / Release-mode safety', () {
    test('all static convenience methods safely no-op when uninitialized', () {
      InAppWebViewInspector.dispose();
      expect(InAppWebViewInspector.isInitialized, isFalse);

      final fakeController = _FakeInAppWebViewController();
      final consoleMessage = ConsoleMessage(
        message: 'hello',
        messageLevel: ConsoleMessageLevel.LOG,
      );

      expect(() {
        InAppWebViewInspector.registerWebView(
          'main',
          fakeController,
          'https://flutter.dev',
        );
        InAppWebViewInspector.updateWebViewUrl('main', 'https://dart.dev');
        InAppWebViewInspector.setWebViewVisibility('main', true);
        InAppWebViewInspector.addConsoleLog('main', consoleMessage);
        InAppWebViewInspector.enable();
        InAppWebViewInspector.show();
        InAppWebViewInspector.toggle();
        InAppWebViewInspector.hide();
        InAppWebViewInspector.disable();
        InAppWebViewInspector.unregisterWebView('main');
      }, returnsNormally);

      expect(InAppWebViewInspector.isVisible, isFalse);
      expect(InAppWebViewInspector.isEnabled, isFalse);
    });
  });

  group('Config wiring and core behavior', () {
    test('enableAutoResultLogging=false suppresses automatic >> result logs',
        () async {
      final executedScripts = <String>[];
      InAppWebViewInspector.initializeWithConfig(
        InAppWebViewInspectorConfig(
          enableAutoResultLogging: false,
          onScriptExecuted: (script, webViewId) {
            executedScripts.add('$webViewId:$script');
          },
        ),
      );

      final controller = _FakeInAppWebViewController(
        onEvaluate: (_) async => 'result_value',
      );
      InAppWebViewInspector.registerWebView(
          'main', controller, 'https://flutter.dev');

      await InAppWebViewInspector.instance.executeScript('document.title');

      expect(controller.evaluatedSources.length, 1);
      expect(executedScripts, ['main:document.title']);
      expect(InAppWebViewInspector.instance.consoleLogs, isEmpty);
    });

    test('enableAutoResultLogging=true logs >> result', () async {
      InAppWebViewInspector.initializeWithConfig(
        const InAppWebViewInspectorConfig(enableAutoResultLogging: true),
      );

      final controller = _FakeInAppWebViewController(
        onEvaluate: (_) async => 'Flutter',
      );
      InAppWebViewInspector.registerWebView(
          'main', controller, 'https://flutter.dev');

      await InAppWebViewInspector.instance.executeScript('document.title');

      final logs = InAppWebViewInspector.instance.consoleLogs;
      expect(logs.length, 1);
      expect(logs.first.message, '>> Flutter');
    });

    test(
        'EXECUTION_ERROR result logs ERROR and triggers onError even when auto result logging is false',
        () async {
      final errors = <String>[];
      InAppWebViewInspector.initializeWithConfig(
        InAppWebViewInspectorConfig(
          enableAutoResultLogging: false,
          onError: (error, webViewId) {
            errors.add('$webViewId:$error');
          },
        ),
      );

      final controller = _FakeInAppWebViewController(
        onEvaluate: (_) async => {
          'type': 'EXECUTION_ERROR',
          'error': 'ReferenceError: foo is not defined',
        },
      );
      InAppWebViewInspector.registerWebView(
          'main', controller, 'https://flutter.dev');

      await InAppWebViewInspector.instance.executeScript('foo');

      expect(errors, ['main:ReferenceError: foo is not defined']);
      final logs = InAppWebViewInspector.instance.consoleLogs;
      expect(logs.length, 1);
      expect(logs.first.level, ConsoleMessageLevel.ERROR);
      expect(
          logs.first.message, contains('ReferenceError: foo is not defined'));
    });

    test('maxConsoleLogCount enforces log cap and triggers onConsoleLog', () {
      final received = <String>[];
      InAppWebViewInspector.initializeWithConfig(
        InAppWebViewInspectorConfig(
          maxConsoleLogCount: 3,
          onConsoleLog: (log) => received.add(log.message),
        ),
      );

      for (int i = 1; i <= 5; i++) {
        InAppWebViewInspector.addConsoleLog(
          'main',
          ConsoleMessage(
            message: 'msg $i',
            messageLevel: ConsoleMessageLevel.LOG,
          ),
        );
      }

      final logs = InAppWebViewInspector.instance.consoleLogs;
      expect(logs.length, 3);
      expect(logs.map((l) => l.message).toList(), ['msg 5', 'msg 4', 'msg 3']);
      expect(received.length, 5);
    });

    test('InAppWebViewInspectorExtension helpers work accurately', () async {
      InAppWebViewInspector.initializeDevelopment();
      final inspector = InAppWebViewInspector.instance;
      final c1 = _FakeInAppWebViewController(onEvaluate: (_) async => 'ok');
      final c2 = _FakeInAppWebViewController(onEvaluate: (_) async => 'ok2');

      inspector.registerWebView('wv1', c1, 'https://flutter.dev');
      inspector.registerWebView('wv2', c2, 'https://dart.dev');

      expect(inspector.hasWebView('wv1'), isTrue);
      expect(inspector.getWebView('wv2')?.url, 'https://dart.dev');
      expect(inspector.activeWebView?.id, 'wv1');

      InAppWebViewInspector.addConsoleLog(
        'wv1',
        ConsoleMessage(message: 'a', messageLevel: ConsoleMessageLevel.LOG),
      );
      InAppWebViewInspector.addConsoleLog(
        'wv2',
        ConsoleMessage(message: 'b', messageLevel: ConsoleMessageLevel.LOG),
      );

      expect(inspector.getConsoleLogsForWebView('wv2').length, 1);
      expect(inspector.getRecentConsoleLogs(1).first.message, 'b');

      final success = await inspector.tryExecuteScript('1 + 1');
      expect(success, isTrue);
    });

    test('InAppWebViewInspectorScriptHistoryManager respects maxHistoryCount',
        () {
      final expanded =
          InAppWebViewInspectorScriptHistoryManager(maxHistoryCount: 20);
      expect(expanded.history.length, 15);
      for (int i = 0; i < 10; i++) {
        expanded.addScript('customScript$i()');
      }
      expect(expanded.history.length, 20);

      final compact =
          InAppWebViewInspectorScriptHistoryManager(maxHistoryCount: 5);
      expect(compact.history.length, 5);
      compact.addScript('anotherScript()');
      expect(compact.history.length, 5);
    });
  });

  group('Widget config inheritance, history toggle, and log ordering', () {
    testWidgets(
        'manual widget inherits initialized config localizations automatically',
        (tester) async {
      InAppWebViewInspector.initializeDevelopment(
        localizations: InAppWebViewInspectorLocalizations.korean,
      );
      InAppWebViewInspector.instance.showInspector();

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                SizedBox.expand(),
                InAppWebViewInspectorWidget(),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('활성화된 웹뷰:'), findsOneWidget);
      expect(find.text('실행'), findsOneWidget);
    });

    testWidgets(
        'enableScriptHistory=false prevents history popup from opening on focus',
        (tester) async {
      InAppWebViewInspector.initializeDevelopment(
        enableScriptHistory: false,
      );
      InAppWebViewInspector.instance.showInspector();

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                SizedBox.expand(),
                InAppWebViewInspectorWidget(),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();

      // History popup header should NOT appear when enableScriptHistory is false
      expect(find.text(InAppWebViewInspectorLocalizations.english.history),
          findsNothing);
    });

    testWidgets('executing script logs user input (>) before result (>>)',
        (tester) async {
      InAppWebViewInspector.initializeDevelopment();
      final controller = _FakeInAppWebViewController(
        onEvaluate: (_) async => '42',
      );
      InAppWebViewInspector.registerWebView(
          'main', controller, 'https://flutter.dev');
      InAppWebViewInspector.instance.showInspector();

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                SizedBox.expand(),
                InAppWebViewInspectorWidget(),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '21 * 2');
      await tester.tap(find.text('Execute'));
      await tester.pumpAndSettle();

      // Console logs are stored newest-first (index 0 = result, index 1 = input)
      final logs = InAppWebViewInspector.instance.consoleLogs;
      expect(logs.length, 2);
      expect(logs[0].message, '>> 42');
      expect(logs[1].message, '> 21 * 2');
    });
  });
}

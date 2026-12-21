// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inappwebview_inspector/inappwebview_inspector.dart';

class _FakeNetworkController implements InAppWebViewController {
  final Map<String, JavaScriptHandlerCallback> handlers = {};
  final List<String> evaluatedScripts = [];

  @override
  void addJavaScriptHandler({
    required String handlerName,
    required JavaScriptHandlerCallback callback,
  }) {
    handlers[handlerName] = callback;
  }

  @override
  Future<dynamic> evaluateJavascript({
    required String source,
    ContentWorld? contentWorld,
  }) async {
    evaluatedScripts.add(source);
    return 'hooked';
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  tearDown(() {
    InAppWebViewInspector.dispose();
    InAppWebViewInspectorOverlayManager.reset();
  });

  group('InAppWebViewInspectorGestureTrigger', () {
    testWidgets('triggers after tapCount rapid taps within window',
        (tester) async {
      var triggeredCount = 0;
      var fakeClock = DateTime(2026, 1, 1, 12, 0, 0);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InAppWebViewInspectorGestureTrigger(
              tapCount: 5,
              window: const Duration(seconds: 2),
              now: () => fakeClock,
              onTriggered: () => triggeredCount++,
              child: const Text('App Version 1.0.0'),
            ),
          ),
        ),
      );

      for (var i = 0; i < 4; i++) {
        await tester.tap(find.text('App Version 1.0.0'));
        fakeClock = fakeClock.add(const Duration(milliseconds: 200));
      }
      expect(triggeredCount, 0);

      await tester.tap(find.text('App Version 1.0.0'));
      expect(triggeredCount, 1);

      // Taps spaced outside the window should NOT trigger
      for (var i = 0; i < 5; i++) {
        fakeClock = fakeClock.add(const Duration(seconds: 3));
        await tester.tap(find.text('App Version 1.0.0'));
      }
      expect(triggeredCount, 1);
    });

    testWidgets('does not trigger when enabled is false', (tester) async {
      var triggeredCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InAppWebViewInspectorGestureTrigger(
              tapCount: 2,
              enabled: false,
              onTriggered: () => triggeredCount++,
              child: const Text('Disabled Trigger'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Disabled Trigger'));
      await tester.tap(find.text('Disabled Trigger'));
      expect(triggeredCount, 0);
    });
  });

  group('InAppWebViewInspectorFloatingButton & Overlay API', () {
    test('showFloatingButton safely no-ops when inspector is uninitialized',
        () {
      InAppWebViewInspector.showFloatingButton();
      expect(InAppWebViewInspector.isFloatingButtonVisible, isFalse);
      InAppWebViewInspector.hideFloatingButton();
    });

    testWidgets(
        'showFloatingButton inserts deduplicated button with live error badge',
        (tester) async {
      InAppWebViewInspector.initializeDevelopment();

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: InAppWebViewInspector.navigatorKey,
          home: const Scaffold(body: Center(child: Text('Home'))),
        ),
      );
      await tester.pumpAndSettle();

      var taps = 0;
      InAppWebViewInspector.showFloatingButton(onPressed: () => taps++);
      InAppWebViewInspector.showFloatingButton(onPressed: () => taps++);
      await tester.pumpAndSettle();

      expect(InAppWebViewInspector.isFloatingButtonVisible, isTrue);
      expect(find.byType(InAppWebViewInspectorFloatingButton), findsOneWidget);

      // Add 1 console error + 1 network error -> badge should display '2'
      InAppWebViewInspector.instance.addCustomConsoleLog(
        InAppWebViewInspectorConsoleMessage(
          webViewId: 'main',
          level: ConsoleMessageLevel.ERROR,
          message: 'boom',
          timestamp: DateTime.now(),
        ),
      );
      InAppWebViewInspector.instance.addNetworkLog(
        InAppWebViewInspectorNetworkLog(
          id: 'err_1',
          webViewId: 'main',
          method: 'POST',
          url: 'https://api.example.com/fail',
          statusCode: 500,
          durationMs: 90,
          timestamp: DateTime.now(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('2'), findsOneWidget);

      await tester.tap(find.byType(InAppWebViewInspectorFloatingButton));
      await tester.pumpAndSettle();
      expect(taps, 1);

      InAppWebViewInspector.hideFloatingButton();
      await tester.pumpAndSettle();
      expect(InAppWebViewInspector.isFloatingButtonVisible, isFalse);
      expect(find.byType(InAppWebViewInspectorFloatingButton), findsNothing);
    });
  });

  group('InAppWebViewInspectorNetworkLog & Opt-in Hook', () {
    test('toCurlCommand escapes quotes and formats GET & POST accurately', () {
      final getLog = InAppWebViewInspectorNetworkLog(
        id: '1',
        webViewId: 'main',
        method: 'GET',
        url: 'https://api.example.com/users?page=1',
        statusCode: 200,
        durationMs: 120,
        requestHeaders: const {'Accept': 'application/json'},
        timestamp: DateTime.now(),
      );

      expect(
        getLog.toCurlCommand(),
        "curl 'https://api.example.com/users?page=1' -H 'Accept: application/json'",
      );
      expect(getLog.isSuccess, isTrue);
      expect(getLog.isError, isFalse);
      expect(getLog.isSlow(const Duration(seconds: 3)), isFalse);

      final postLog = InAppWebViewInspectorNetworkLog(
        id: '2',
        webViewId: 'main',
        method: 'POST',
        url: 'https://api.example.com/items',
        statusCode: 500,
        durationMs: 3500,
        requestHeaders: const {'Content-Type': 'application/json'},
        requestBody: '{"note":"it\'s ok"}',
        timestamp: DateTime.now(),
      );

      expect(postLog.isError, isTrue);
      expect(postLog.isSlow(const Duration(seconds: 3)), isTrue);
      expect(
        postLog.toCurlCommand(),
        contains("-X POST 'https://api.example.com/items'"),
      );
      expect(
        postLog.toCurlCommand(),
        contains(r"""--data-raw '{"note":"it'\''s ok"}'"""),
      );
    });

    test('network monitoring is strictly opt-in (disabled by default)', () {
      InAppWebViewInspector.initializeDevelopment();
      final controller = _FakeNetworkController();

      controller.registerInspector(id: 'main', url: 'https://flutter.dev');

      expect(
        InAppWebViewInspector.instance.isNetworkMonitoringEnabledFor('main'),
        isFalse,
      );
      expect(controller.handlers, isEmpty);
      expect(controller.evaluatedScripts, isEmpty);
    });

    test(
        'enabling network monitoring installs idempotent JS hook and captures payloads',
        () async {
      final received = <InAppWebViewInspectorNetworkLog>[];
      InAppWebViewInspector.initializeDevelopment(
        enableNetworkMonitoring: true,
        maxNetworkLogCount: 2,
        onNetworkLog: received.add,
      );
      final controller = _FakeNetworkController();

      controller.registerInspector(id: 'main', url: 'https://flutter.dev');
      await Future<void>.delayed(Duration.zero);

      expect(
        controller.handlers
            .containsKey(InAppWebViewInspectorNetworkService.jsHandlerName),
        isTrue,
      );
      expect(controller.evaluatedScripts.length, 1);
      expect(
        controller.evaluatedScripts.first,
        contains('__inappwebviewInspectorNetHooked'),
      );

      final callback = controller
          .handlers[InAppWebViewInspectorNetworkService.jsHandlerName]!;
      callback([
        {
          'id': 'req_1',
          'type': 'fetch',
          'method': 'post',
          'url': 'https://api.example.com/login',
          'status': 200,
          'durationMs': 85,
          'responseBody': '{"ok":true}',
        }
      ]);
      callback([
        {
          'id': 'req_2',
          'type': 'xhr',
          'method': 'get',
          'url': 'https://api.example.com/slow',
          'status': 503,
          'durationMs': 4100,
        }
      ]);
      callback([
        {
          'id': 'req_3',
          'type': 'fetch',
          'method': 'delete',
          'url': 'https://api.example.com/session',
          'status': 204,
          'durationMs': 40,
        }
      ]);

      expect(received.length, 3);
      // Capped to maxNetworkLogCount = 2, newest first
      expect(InAppWebViewInspector.instance.networkLogs.length, 2);
      expect(InAppWebViewInspector.instance.networkLogs.first.id, 'req_3');
      expect(InAppWebViewInspector.instance.networkLogs.last.id, 'req_2');

      // Re-hooks on URL update (new navigation)
      controller.updateInspectorUrl(WebUri('https://flutter.dev/docs'));
      await Future<void>.delayed(Duration.zero);
      expect(controller.evaluatedScripts.length, 2);
    });
  });

  group('InAppWebViewInspectorNetworkTab Widget & Localization Tests', () {
    test('all 8 language presets include Phase 3 Network strings', () {
      const presets = [
        InAppWebViewInspectorLocalizations.english,
        InAppWebViewInspectorLocalizations.korean,
        InAppWebViewInspectorLocalizations.japanese,
        InAppWebViewInspectorLocalizations.spanish,
        InAppWebViewInspectorLocalizations.french,
        InAppWebViewInspectorLocalizations.german,
        InAppWebViewInspectorLocalizations.chineseSimplified,
        InAppWebViewInspectorLocalizations.portuguese,
      ];

      for (final loc in presets) {
        expect(loc.tabNetwork, isNotEmpty);
        expect(loc.startMonitoring, isNotEmpty);
        expect(loc.copyCurlTooltip, isNotEmpty);
        expect(loc.networkMonitoringDisabledTitle, isNotEmpty);
      }
    });

    testWidgets(
        'Network tab shows opt-in prompt, enables on click, filters logs, and expands JSON Tree',
        (tester) async {
      InAppWebViewInspector.initializeDevelopment(
        slowRequestThreshold: const Duration(seconds: 2),
      );
      final controller = _FakeNetworkController();
      controller.registerInspector(id: 'main', url: 'https://flutter.dev');

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 390,
              height: 540,
              child: InAppWebViewInspectorPanel(
                initialTab: InAppWebViewInspectorTab.network,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Opt-in prompt displayed by default
      expect(find.text('Network monitoring is off'), findsOneWidget);
      expect(find.text('Start Monitoring'), findsOneWidget);

      // Tap Start Monitoring to opt in
      await tester.tap(find.text('Start Monitoring'));
      await tester.pumpAndSettle();

      expect(find.text('Live'), findsOneWidget);
      expect(controller.evaluatedScripts.length, 1);

      // Push two requests (one fast 200 GET with JSON body, one slow 500 POST)
      InAppWebViewInspector.instance.addNetworkLog(
        InAppWebViewInspectorNetworkLog(
          id: 'n1',
          webViewId: 'main',
          method: 'GET',
          url: 'https://api.example.com/profile',
          statusCode: 200,
          durationMs: 110,
          responseBody: '{"name":"Ada","active":true}',
          timestamp: DateTime.now(),
        ),
      );
      InAppWebViewInspector.instance.addNetworkLog(
        InAppWebViewInspectorNetworkLog(
          id: 'n2',
          webViewId: 'main',
          method: 'POST',
          url: 'https://api.example.com/checkout',
          statusCode: 500,
          durationMs: 2500,
          error: null,
          timestamp: DateTime.now(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1 failed'), findsOneWidget);
      expect(find.text('api.example.com/profile'), findsOneWidget);
      expect(find.text('api.example.com/checkout'), findsOneWidget);
      expect(find.text('SLOW'), findsOneWidget);

      // Expand GET row and verify JSON Tree Viewer + Copy cURL button
      await tester.tap(find.text('api.example.com/profile'));
      await tester.pumpAndSettle();
      expect(find.byType(InAppWebViewInspectorJsonTreeView), findsOneWidget);
      expect(find.text('Copy cURL'), findsOneWidget);

      // Filter by error banner -> only failing POST request remains
      await tester.tap(find.text('1 failed'));
      await tester.pumpAndSettle();
      expect(find.text('api.example.com/checkout'), findsOneWidget);
      expect(find.text('api.example.com/profile'), findsNothing);
    });
  });
}

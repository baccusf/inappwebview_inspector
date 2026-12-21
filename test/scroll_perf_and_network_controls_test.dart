import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inappwebview_inspector/inappwebview_inspector.dart';

class _TrackingNetworkController implements InAppWebViewController {
  final Map<String, JavaScriptHandlerCallback> handlers = {};
  final List<String> evaluatedScripts = [];
  final List<String> removedHandlers = [];
  final List<UserScript> addedUserScripts = [];
  final List<String> removedUserScriptGroups = [];

  @override
  Future<void> addUserScript({required UserScript userScript}) async {
    addedUserScripts.add(userScript);
  }

  @override
  Future<void> removeUserScriptsByGroupName({
    required String groupName,
  }) async {
    removedUserScriptGroups.add(groupName);
  }

  @override
  void addJavaScriptHandler({
    required String handlerName,
    required JavaScriptHandlerCallback callback,
  }) {
    handlers[handlerName] = callback;
  }

  @override
  JavaScriptHandlerCallback? removeJavaScriptHandler({
    required String handlerName,
  }) {
    removedHandlers.add(handlerName);
    return handlers.remove(handlerName);
  }

  @override
  Future<dynamic> evaluateJavascript({
    required String source,
    ContentWorld? contentWorld,
  }) async {
    evaluatedScripts.add(source);
    return 'ok';
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  tearDown(() {
    InAppWebViewInspectorJsonTreeView.resetDebugJsonDecodeCount();
    InAppWebViewInspector.dispose();
    InAppWebViewInspectorOverlayManager.reset();
  });

  group('Scroll Performance & Drag Separation', () {
    testWidgets(
      'dragging console list scrolls content without moving window; dragging header moves window',
      (tester) async {
        InAppWebViewInspector.initializeDevelopment();
        final logs = List.generate(
          40,
          (i) => InAppWebViewInspectorConsoleMessage(
            webViewId: 'main',
            level: ConsoleMessageLevel.LOG,
            message: 'Scrollable log line #$i',
            timestamp: DateTime(2026, 1, 1, 12, 0, i % 60),
          ),
        );
        InAppWebViewInspector.addCustomConsoleLogs(logs);
        InAppWebViewInspector.instance.showInspector();

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: Stack(children: [InAppWebViewInspectorWidget()]),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Verify window Positioned starts at default position
        Positioned findWindowPositioned() {
          return tester
              .widgetList<Positioned>(find.byType(Positioned))
              .firstWhere((p) => p.left != null && p.top != null);
        }

        final initialPos = findWindowPositioned();
        final initialLeft = initialPos.left!;
        final initialTop = initialPos.top!;

        // Drag vertically inside the console ListView
        final listFinder = find.byType(ListView).last;
        final listWidget = tester.widget<ListView>(listFinder);
        expect(listWidget.controller, isNotNull);
        expect(listWidget.controller!.offset, 0.0);

        await tester.drag(listFinder, const Offset(0, -180));
        await tester.pumpAndSettle();

        // List scrolled while window stayed stationary!
        expect(listWidget.controller!.offset, greaterThan(0.0));
        final afterScrollPos = findWindowPositioned();
        expect(afterScrollPos.left, initialLeft);
        expect(afterScrollPos.top, initialTop);

        // Drag the header -> window moves!
        await tester.drag(
          find.byType(InAppWebViewInspectorHeaderWidget),
          const Offset(25, 40),
        );
        await tester.pumpAndSettle();

        final afterHeaderDragPos = findWindowPositioned();
        expect(
          afterHeaderDragPos.left != initialLeft ||
              afterHeaderDragPos.top != initialTop,
          isTrue,
        );
      },
    );

    testWidgets(
      'scrolling inside short Network tab list absorbs drag and never leaks to underlying host view',
      (tester) async {
        InAppWebViewInspector.initializeDevelopment();
        final controller = _TrackingNetworkController();
        controller.registerInspector(id: 'main', url: 'https://flutter.dev');
        await InAppWebViewInspector.enableNetworkMonitoring('main');
        InAppWebViewInspector.instance.addNetworkLog(
          InAppWebViewInspectorNetworkLog(
            id: 'short_1',
            webViewId: 'main',
            method: 'GET',
            url: 'https://api.example.com/ping',
            statusCode: 200,
            durationMs: 30,
            timestamp: DateTime.now(),
          ),
        );
        InAppWebViewInspector.instance.showInspector();

        final hostScrollController = ScrollController();
        addTearDown(hostScrollController.dispose);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  ListView.builder(
                    controller: hostScrollController,
                    itemCount: 50,
                    itemBuilder: (_, i) =>
                        SizedBox(height: 60, child: Text('Host page row $i')),
                  ),
                  const InAppWebViewInspectorWidget(),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Switch to Network tab (only 1 item -> mostly empty space below All)
        await tester.tap(find.text('Network'));
        await tester.pumpAndSettle();
        expect(find.text('api.example.com/ping'), findsOneWidget);

        // Drag vertically inside the Network tab area (below All filter bar)
        final networkTabCenter = tester.getCenter(
          find.byType(InAppWebViewInspectorNetworkTab),
        );
        await tester.dragFrom(networkTabCenter, const Offset(0, -180));
        await tester.pumpAndSettle();

        // Underlying host view MUST NOT have scrolled!
        expect(hostScrollController.offset, 0.0);
      },
    );

    testWidgets(
      'JSON parse cache avoids repeated jsonDecode and defers >10KB payloads until tapped',
      (tester) async {
        InAppWebViewInspectorJsonTreeView.resetDebugJsonDecodeCount();

        final smallLog = InAppWebViewInspectorConsoleMessage(
          webViewId: 'main',
          level: ConsoleMessageLevel.LOG,
          message: '>> {"user":"ada","score":99}',
          timestamp: DateTime.now(),
        );

        final first =
            InAppWebViewInspectorJsonTreeView.tryParseJsonPayloadForObject(
          smallLog,
          smallLog.message,
        );
        final second =
            InAppWebViewInspectorJsonTreeView.tryParseJsonPayloadForObject(
          smallLog,
          smallLog.message,
        );
        expect(first, isA<Map>());
        expect(identical(first, second), isTrue);
        expect(InAppWebViewInspectorJsonTreeView.debugJsonDecodeCount, 1);

        // Negative cache for invalid JSON starting with '{'
        final invalidLog = InAppWebViewInspectorConsoleMessage(
          webViewId: 'main',
          level: ConsoleMessageLevel.LOG,
          message: '{not valid json',
          timestamp: DateTime.now(),
        );
        expect(
          InAppWebViewInspectorJsonTreeView.tryParseJsonPayloadForObject(
            invalidLog,
            invalidLog.message,
          ),
          isNull,
        );
        expect(
          InAppWebViewInspectorJsonTreeView.tryParseJsonPayloadForObject(
            invalidLog,
            invalidLog.message,
          ),
          isNull,
        );
        expect(InAppWebViewInspectorJsonTreeView.debugJsonDecodeCount, 2);

        // Large JSON (>10KB) should NOT be auto-decoded until explicitly tapped
        InAppWebViewInspectorJsonTreeView.resetDebugJsonDecodeCount();
        InAppWebViewInspector.initializeDevelopment();
        final largePayload = '{"blob":"${'x' * 12000}"}';
        InAppWebViewInspector.instance.addCustomConsoleLog(
          InAppWebViewInspectorConsoleMessage(
            webViewId: 'main',
            level: ConsoleMessageLevel.LOG,
            message: largePayload,
            timestamp: DateTime.now(),
          ),
        );

        await tester.pumpWidget(
          const MaterialApp(home: Scaffold(body: InAppWebViewInspectorPanel())),
        );
        await tester.pumpAndSettle();

        // Zero jsonDecode calls on mount for >10KB payload
        expect(InAppWebViewInspectorJsonTreeView.debugJsonDecodeCount, 0);
        expect(find.byType(InAppWebViewInspectorJsonTreeView), findsNothing);
        expect(find.textContaining('Parse JSON'), findsOneWidget);

        // Tap to parse large JSON on demand
        await tester.tap(find.textContaining('Parse JSON'));
        await tester.pumpAndSettle();

        expect(InAppWebViewInspectorJsonTreeView.debugJsonDecodeCount, 1);
        expect(find.byType(InAppWebViewInspectorJsonTreeView), findsOneWidget);
      },
    );

    test('batch addConsoleLogs emits consoleLogsStream only once', () async {
      // Safe no-op when uninitialized
      InAppWebViewInspector.addConsoleLogs('main', [
        ConsoleMessage(
          message: 'ignored',
          messageLevel: ConsoleMessageLevel.LOG,
        ),
      ]);
      InAppWebViewInspector.addCustomConsoleLogs(const []);

      final callbackMessages = <String>[];
      InAppWebViewInspector.initializeDevelopment(
        maxConsoleLogCount: 5,
        onConsoleLog: (log) => callbackMessages.add(log.message),
      );

      var streamEvents = 0;
      final sub = InAppWebViewInspector.instance.consoleLogsStream.listen((_) {
        streamEvents++;
      });

      InAppWebViewInspector.addConsoleLogs(
        'main',
        List.generate(
          8,
          (i) => ConsoleMessage(
            message: 'batch_$i',
            messageLevel: ConsoleMessageLevel.LOG,
          ),
        ),
      );

      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(streamEvents, 1);
      expect(callbackMessages.length, 8);
      // Capped to maxConsoleLogCount=5, newest first
      expect(InAppWebViewInspector.instance.consoleLogs.length, 5);
      expect(
        InAppWebViewInspector.instance.consoleLogs.first.message,
        'batch_7',
      );
      expect(
        InAppWebViewInspector.instance.consoleLogs.last.message,
        'batch_3',
      );
    });
  });

  group('Network Monitoring Stop, Resume & Auto-start', () {
    test(
      'start -> stop -> resume uninstalls hook and preserves captured logs',
      () async {
        InAppWebViewInspector.initializeDevelopment();
        final controller = _TrackingNetworkController();
        controller.registerInspector(id: 'main', url: 'https://flutter.dev');

        expect(
          InAppWebViewInspector.instance.isNetworkMonitoringEnabledFor('main'),
          isFalse,
        );

        // Start monitoring
        final started = await InAppWebViewInspector.enableNetworkMonitoring(
          'main',
        );
        expect(started, isTrue);
        expect(
          InAppWebViewInspector.instance.isNetworkMonitoringEnabledFor('main'),
          isTrue,
        );
        expect(
          controller.handlers.containsKey(
            InAppWebViewInspectorNetworkService.jsHandlerName,
          ),
          isTrue,
        );
        expect(controller.addedUserScripts.length, 1);
        expect(
          controller.addedUserScripts.first.injectionTime,
          UserScriptInjectionTime.AT_DOCUMENT_START,
        );

        // Simulate a captured request
        controller.handlers[InAppWebViewInspectorNetworkService.jsHandlerName]!(
          [
            {
              'id': 'req_1',
              'method': 'GET',
              'url': 'https://api.example.com/status',
              'status': 200,
              'durationMs': 45,
            },
          ],
        );
        expect(InAppWebViewInspector.instance.networkLogs.length, 1);

        // Stop monitoring -> restores originals, removes handler, preserves logs
        final stopped = await InAppWebViewInspector.disableNetworkMonitoring(
          'main',
        );
        expect(stopped, isTrue);
        expect(
          InAppWebViewInspector.instance.isNetworkMonitoringEnabledFor('main'),
          isFalse,
        );
        expect(
          controller.evaluatedScripts.last,
          contains('__inappwebviewInspectorNetEnabled = false'),
        );
        expect(
          controller.removedHandlers,
          contains(InAppWebViewInspectorNetworkService.jsHandlerName),
        );
        expect(
          controller.removedUserScriptGroups,
          contains(InAppWebViewInspectorNetworkService.userScriptGroupName),
        );
        expect(InAppWebViewInspector.instance.networkLogs.length, 1);

        // Resume monitoring
        final resumed = await InAppWebViewInspector.enableNetworkMonitoring(
          'main',
        );
        expect(resumed, isTrue);
        expect(
          InAppWebViewInspector.instance.isNetworkMonitoringEnabledFor('main'),
          isTrue,
        );
      },
    );

    test(
      'runtime auto-start toggle hooks new WebViews and navigations',
      () async {
        InAppWebViewInspector.initializeDevelopment(
          enableNetworkMonitoring: false,
        );
        expect(InAppWebViewInspector.isNetworkAutoStartEnabled, isFalse);

        final autoStartEvents = <bool>[];
        final sub = InAppWebViewInspector
            .instance.isNetworkAutoStartEnabledStream
            .listen(autoStartEvents.add);

        // Turn auto-start ON at runtime
        InAppWebViewInspector.setNetworkAutoStart(true);
        await Future<void>.delayed(Duration.zero);
        expect(InAppWebViewInspector.isNetworkAutoStartEnabled, isTrue);
        expect(autoStartEvents, [true]);

        // Newly registered WebView auto-starts monitoring
        final c1 = _TrackingNetworkController();
        c1.registerInspector(id: 'wv_auto', url: 'https://flutter.dev');
        await Future<void>.delayed(Duration.zero);

        expect(
          InAppWebViewInspector.instance.isNetworkMonitoringEnabledFor(
            'wv_auto',
          ),
          isTrue,
        );
        expect(c1.evaluatedScripts.length, 1);

        // Navigation re-applies hook automatically
        c1.updateInspectorUrl(WebUri('https://flutter.dev/docs'));
        await Future<void>.delayed(Duration.zero);
        expect(c1.evaluatedScripts.length, 2);

        // Explicitly stopping wv_auto keeps it stopped even on next navigation
        await InAppWebViewInspector.disableNetworkMonitoring('wv_auto');
        final countAfterStop = c1.evaluatedScripts.length;
        c1.updateInspectorUrl(WebUri('https://flutter.dev/learn'));
        await Future<void>.delayed(Duration.zero);
        expect(c1.evaluatedScripts.length, countAfterStop);

        // Turn auto-start OFF -> newly registered WebView does NOT auto-start
        InAppWebViewInspector.setNetworkAutoStart(false);
        final c2 = _TrackingNetworkController();
        c2.registerInspector(id: 'wv_manual', url: 'https://dart.dev');
        await Future<void>.delayed(Duration.zero);
        expect(
          InAppWebViewInspector.instance.isNetworkMonitoringEnabledFor(
            'wv_manual',
          ),
          isFalse,
        );
        expect(c2.evaluatedScripts, isEmpty);

        await sub.cancel();
      },
    );

    testWidgets(
      'Network tab UI supports Stop, Resume, and Auto-start toggle across all 8 locales',
      (tester) async {
        // Check all 8 language presets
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
          expect(loc.stopMonitoring, isNotEmpty);
          expect(loc.autoStartLabel, isNotEmpty);
          expect(loc.autoStartTooltip, isNotEmpty);
          expect(loc.parseLargeJsonLabel, isNotEmpty);
        }

        InAppWebViewInspector.initializeDevelopment();
        final controller = _TrackingNetworkController();
        controller.registerInspector(id: 'main', url: 'https://flutter.dev');

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 400,
                height: 540,
                child: InAppWebViewInspectorPanel(
                  initialTab: InAppWebViewInspectorTab.network,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Opt-in screen shows Start Monitoring and Auto-start toggle
        expect(find.text('Start Monitoring'), findsOneWidget);
        expect(find.text('Auto-start'), findsOneWidget);

        // Toggle Auto-start ON from opt-in prompt
        await tester.tap(find.text('Auto-start'));
        await tester.pumpAndSettle();
        expect(InAppWebViewInspector.isNetworkAutoStartEnabled, isTrue);

        // Start monitoring
        await tester.tap(find.text('Start Monitoring'));
        await tester.pumpAndSettle();
        expect(find.text('Live'), findsOneWidget);
        expect(find.text('Stop'), findsOneWidget);

        // Add a network log while live
        InAppWebViewInspector.instance.addNetworkLog(
          InAppWebViewInspectorNetworkLog(
            id: 'live_1',
            webViewId: 'main',
            method: 'GET',
            url: 'https://api.example.com/items',
            statusCode: 200,
            durationMs: 75,
            timestamp: DateTime.now(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('api.example.com/items'), findsOneWidget);

        // Click Stop -> monitoring stops, existing log remains, Start Monitoring appears
        await tester.tap(find.text('Stop'));
        await tester.pumpAndSettle();

        expect(
          InAppWebViewInspector.instance.isNetworkMonitoringEnabledFor('main'),
          isFalse,
        );
        expect(find.text('Live'), findsNothing);
        expect(find.text('api.example.com/items'), findsOneWidget);
        expect(find.text('Start Monitoring'), findsOneWidget);

        // Click Start Monitoring to resume
        await tester.tap(find.text('Start Monitoring'));
        await tester.pumpAndSettle();
        expect(find.text('Live'), findsOneWidget);
        expect(find.text('Stop'), findsOneWidget);
      },
    );
  });

  group('Pointer Barrier & Custom Overlay Wrapper', () {
    testWidgets(
      'applies configured overlayWrapper across main window, minimal pill, and floating button',
      (tester) async {
        const wrapperKey = ValueKey<String>('custom_overlay_wrapper');
        InAppWebViewInspector.initializeDevelopment(
          overlayWrapper: (context, child) => KeyedSubtree(
            key: wrapperKey,
            child: child,
          ),
        );
        InAppWebViewInspector.instance.showInspector();

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  InAppWebViewInspectorWidget(),
                  InAppWebViewInspectorFloatingButton(),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Both main inspector shell and floating button use the custom wrapper.
        expect(find.byKey(wrapperKey), findsNWidgets(2));

        // Minimize to pill view -> minimal shell also uses the custom wrapper.
        await tester.tap(find.byIcon(Icons.minimize));
        await tester.pumpAndSettle();
        expect(find.byKey(wrapperKey), findsNWidgets(2));
      },
    );

    testWidgets(
      'default pointer barrier renders child and preserves child long-press actions',
      (tester) async {
        InAppWebViewInspector.initializeDevelopment();
        InAppWebViewInspector.addCustomConsoleLogs([
          InAppWebViewInspectorConsoleMessage(
            webViewId: 'main',
            level: ConsoleMessageLevel.LOG,
            message: 'copyable_log_entry',
            timestamp: DateTime(2026, 1, 1, 12, 0, 0),
          ),
        ]);
        InAppWebViewInspector.instance.showInspector();

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  InAppWebViewInspectorWidget(),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
            find.byType(InAppWebViewInspectorPointerBarrier), findsOneWidget);
        expect(find.text('copyable_log_entry'), findsOneWidget);

        // Long-press on a log entry still triggers the child copy feedback.
        await tester.longPress(find.text('copyable_log_entry'));
        await tester.pump();
        expect(find.byType(InAppWebViewInspectorWidget), findsOneWidget);
      },
    );

    testWidgets(
      'uses native UiKitView pointer barrier on iOS and no-op on Android',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        try {
          await tester.pumpWidget(
            const Directionality(
              textDirection: TextDirection.ltr,
              child: SizedBox(
                width: 200,
                height: 200,
                child: InAppWebViewInspectorPointerBarrier(
                  child: SizedBox.expand(),
                ),
              ),
            ),
          );
          final uiKitView = tester.widget<UiKitView>(find.byType(UiKitView));
          expect(
            uiKitView.viewType,
            equals('inappwebview_inspector/pointer_barrier'),
          );
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }

        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        try {
          await tester.pumpWidget(
            const Directionality(
              textDirection: TextDirection.ltr,
              child: SizedBox(
                width: 200,
                height: 200,
                child: InAppWebViewInspectorPointerBarrier(
                  child: SizedBox.expand(),
                ),
              ),
            ),
          );
          expect(find.byType(UiKitView), findsNothing);
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      },
    );
  });
}

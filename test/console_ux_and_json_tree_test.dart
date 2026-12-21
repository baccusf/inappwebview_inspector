// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inappwebview_inspector/inappwebview_inspector.dart';

void main() {
  tearDown(() {
    InAppWebViewInspector.dispose();
    InAppWebViewInspectorOverlayManager.reset();
  });

  group('InAppWebViewInspectorJsonTreeView', () {
    test('tryParseJsonPayload parses plain and >> prefixed JSON objects/arrays',
        () {
      final obj = InAppWebViewInspectorJsonTreeView.tryParseJsonPayload(
        '>> {"name":"Ada","age":30}',
      );
      expect(obj, isA<Map>());
      expect((obj as Map)['name'], 'Ada');

      final arr = InAppWebViewInspectorJsonTreeView.tryParseJsonPayload(
        '[1, 2, 3]',
      );
      expect(arr, isA<List>());
      expect((arr as List).length, 3);

      expect(
        InAppWebViewInspectorJsonTreeView.tryParseJsonPayload('plain text'),
        isNull,
      );
      expect(
        InAppWebViewInspectorJsonTreeView.tryParseJsonPayload('>> 42'),
        isNull,
      );
    });

    testWidgets('renders collapsible JSON tree and toggles to Raw mode',
        (tester) async {
      const payload = {
        'user': {'name': 'Ada', 'active': true},
        'tags': ['dev', 'web'],
      };

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: InAppWebViewInspectorJsonTreeView(
                data: payload,
                rawText: '{"user":{"name":"Ada"}}',
                theme: InAppWebViewInspectorTheme.dark,
              ),
            ),
          ),
        ),
      );

      // Root map and nested 'user' map both show '{2 keys}'
      expect(find.text('{2 keys}'), findsNWidgets(2));
      expect(find.text('[2 items]'), findsOneWidget);

      // Collapse root map
      await tester.tap(find.text('{2 keys}').first);
      await tester.pump();
      expect(find.text('[2 items]'), findsNothing);

      // Switch to Raw mode
      await tester.tap(find.text('Raw'));
      await tester.pump();
      expect(find.text('{"user":{"name":"Ada"}}'), findsOneWidget);

      // Switch back to Tree mode
      await tester.tap(find.text('Tree'));
      await tester.pump();
      expect(find.text('{2 keys}'), findsOneWidget);
    });
  });

  group('Console UX: level filters, search, bookmarks, and JSON output', () {
    testWidgets('filters logs by level, search query, and bookmarks',
        (tester) async {
      InAppWebViewInspector.initializeDevelopment();
      final inspector = InAppWebViewInspector.instance;

      inspector.addCustomConsoleLog(
        InAppWebViewInspectorConsoleMessage(
          webViewId: 'main',
          level: ConsoleMessageLevel.LOG,
          message: 'user login succeeded',
          timestamp: DateTime.now(),
        ),
      );
      inspector.addCustomConsoleLog(
        InAppWebViewInspectorConsoleMessage(
          webViewId: 'main',
          level: ConsoleMessageLevel.WARNING,
          message: 'slow response warning',
          timestamp: DateTime.now(),
        ),
      );
      inspector.addCustomConsoleLog(
        InAppWebViewInspectorConsoleMessage(
          webViewId: 'main',
          level: ConsoleMessageLevel.ERROR,
          message: 'network timeout error',
          timestamp: DateTime.now(),
        ),
      );
      inspector.addCustomConsoleLog(
        InAppWebViewInspectorConsoleMessage(
          webViewId: 'main',
          level: ConsoleMessageLevel.LOG,
          message: '>> {"status":"ok","count":3}',
          timestamp: DateTime.now(),
        ),
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: InAppWebViewInspectorPanel(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Structured JSON log renders as JSON Tree Viewer
      expect(find.byType(InAppWebViewInspectorJsonTreeView), findsOneWidget);
      expect(find.text('network timeout error'), findsOneWidget);
      expect(find.text('slow response warning'), findsOneWidget);

      // Filter by ERROR chip
      await tester.tap(find.text('ERR (1)'));
      await tester.pumpAndSettle();
      expect(find.text('network timeout error'), findsOneWidget);
      expect(find.text('slow response warning'), findsNothing);

      // Reset to All
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      expect(find.text('slow response warning'), findsOneWidget);

      // Bookmark the first log and filter by Saved
      await tester.tap(find.byIcon(Icons.star_border).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('★ Saved (1)'));
      await tester.pumpAndSettle();
      expect(find.byType(InAppWebViewInspectorJsonTreeView), findsOneWidget);
      expect(find.text('network timeout error'), findsNothing);

      // Turn off bookmark filter and search by keyword
      await tester.tap(find.text('★ Saved (1)'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Search logs...'),
        'timeout',
      );
      await tester.pumpAndSettle();

      expect(find.text('network timeout error'), findsOneWidget);
      expect(find.text('slow response warning'), findsNothing);
    });
  });
}

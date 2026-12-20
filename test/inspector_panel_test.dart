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

  group('InAppWebViewInspectorPanel & InAppWebViewInspectorTheme', () {
    test('InAppWebViewInspectorTheme presets and copyWith work accurately', () {
      const dark = InAppWebViewInspectorTheme.dark;
      const light = InAppWebViewInspectorTheme.light;

      expect(dark.surface, isNot(light.surface));
      expect(dark.colorForLevel(ConsoleMessageLevel.ERROR), dark.errorColor);
      expect(light.colorForLevel(ConsoleMessageLevel.WARNING), light.warnColor);

      final custom = dark.copyWith(accent: const Color(0xFF10B981));
      expect(custom.accent, const Color(0xFF10B981));
      expect(custom.surface, dark.surface);
    });

    testWidgets(
        'InAppWebViewInspectorPanel renders standalone inside TabBarView / custom tab',
        (tester) async {
      InAppWebViewInspector.initializeDevelopment(
        theme: InAppWebViewInspectorTheme.light,
      );
      InAppWebViewInspector.instance.addCustomConsoleLog(
        InAppWebViewInspectorConsoleMessage(
          webViewId: 'main',
          level: ConsoleMessageLevel.LOG,
          message: 'embedded panel log',
          timestamp: DateTime.now(),
        ),
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: DefaultTabController(
            length: 2,
            child: Scaffold(
              body: TabBarView(
                children: [
                  InAppWebViewInspectorPanel(),
                  Center(child: Text('Other Tab')),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Panel works without needing InAppWebViewInspector.show() or Overlay
      expect(find.byType(InAppWebViewInspectorPanel), findsOneWidget);
      expect(find.text('embedded panel log'), findsOneWidget);
      expect(find.byType(InAppWebViewInspectorWidget), findsNothing);
    });
  });
}

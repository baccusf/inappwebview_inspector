// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inappwebview_inspector/inappwebview_inspector.dart';

void main() {
  tearDown(() {
    InAppWebViewInspector.dispose();
    InAppWebViewInspectorOverlayManager.reset();
  });

  group('InAppWebViewInspectorWidget layout stability', () {
    testWidgets('maximized mode settles cleanly without infinite rebuilds',
        (tester) async {
      InAppWebViewInspector.initializeDevelopment();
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

      // Switch to maximized mode
      await tester.tap(find.byIcon(Icons.maximize));

      // pumpAndSettle throws if infinite post-frame setState loops exist
      await tester.pumpAndSettle();

      expect(find.byType(InAppWebViewInspectorWidget), findsOneWidget);
    });

    testWidgets('renders and drags safely on narrow screens (< 350px width)',
        (tester) async {
      tester.view.physicalSize = const Size(300, 500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      InAppWebViewInspector.initializeDevelopment();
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

      expect(tester.takeException(), isNull);
      expect(find.byType(InAppWebViewInspectorWidget), findsOneWidget);

      // Drag widget across narrow viewport without clamp ArgumentError
      await tester.drag(
        find.byType(InAppWebViewInspectorWidget),
        const Offset(50, 50),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Switch to minimal mode and restore
      await tester.tap(find.byIcon(Icons.minimize));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Tap minimal icon to restore
      await tester.tap(find.byIcon(Icons.web));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Focus input field to open history popup on narrow screen
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}

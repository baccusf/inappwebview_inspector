// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inappwebview_inspector/inappwebview_inspector.dart';

void main() {
  tearDown(() {
    InAppWebViewInspector.dispose();
    InAppWebViewInspectorOverlayManager.reset();
  });

  group('Overlay duplication and lifecycle prevention', () {
    testWidgets(
        'calling show() multiple times inserts only a single overlay widget',
        (tester) async {
      InAppWebViewInspector.initializeDevelopment();

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: InAppWebViewInspector.navigatorKey,
          home: const Scaffold(body: SizedBox.expand()),
        ),
      );

      InAppWebViewInspector.show();
      InAppWebViewInspector.show();
      InAppWebViewInspector.show();
      await tester.pump();

      expect(InAppWebViewInspectorOverlayManager.isVisible, isTrue);
      expect(find.byType(InAppWebViewInspectorWidget), findsOneWidget);

      InAppWebViewInspector.hide();
      await tester.pump();

      expect(InAppWebViewInspectorOverlayManager.isVisible, isFalse);
      expect(find.byType(InAppWebViewInspectorWidget), findsNothing);
    });

    testWidgets(
        'repeated show() calls during context search race only insert one overlay',
        (tester) async {
      InAppWebViewInspector.initializeDevelopment();

      // Call show() multiple times before any MaterialApp / Overlay exists
      InAppWebViewInspector.show();
      InAppWebViewInspector.show();
      InAppWebViewInspector.show();

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: InAppWebViewInspector.navigatorKey,
          home: const Scaffold(body: SizedBox.expand()),
        ),
      );

      // Advance past the 100ms periodic discovery interval
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump();

      expect(InAppWebViewInspectorOverlayManager.isVisible, isTrue);
      expect(find.byType(InAppWebViewInspectorWidget), findsOneWidget);

      // Hiding must remove the single overlay with no orphan remaining
      InAppWebViewInspector.hide();
      await tester.pump();

      expect(InAppWebViewInspectorOverlayManager.isVisible, isFalse);
      expect(find.byType(InAppWebViewInspectorWidget), findsNothing);
    });

    testWidgets(
        'manual InAppWebViewInspectorWidget suppresses auto-injected overlay',
        (tester) async {
      InAppWebViewInspector.initializeDevelopment();

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: InAppWebViewInspector.navigatorKey,
          home: const Scaffold(
            body: Stack(
              children: [
                SizedBox.expand(),
                InAppWebViewInspectorWidget(),
              ],
            ),
          ),
        ),
      );

      expect(InAppWebViewInspectorOverlayManager.hasManualWidget, isTrue);

      InAppWebViewInspector.show();
      await tester.pump();

      expect(InAppWebViewInspectorOverlayManager.isVisible, isFalse);
      expect(find.byType(InAppWebViewInspectorWidget), findsOneWidget);
    });

    testWidgets(
        'mounting a manual widget removes an already visible auto-injected overlay',
        (tester) async {
      InAppWebViewInspector.initializeDevelopment();
      final showManual = ValueNotifier<bool>(false);

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: InAppWebViewInspector.navigatorKey,
          home: Scaffold(
            body: ValueListenableBuilder<bool>(
              valueListenable: showManual,
              builder: (context, mountedManual, _) {
                return Stack(
                  children: [
                    const SizedBox.expand(),
                    if (mountedManual) const InAppWebViewInspectorWidget(),
                  ],
                );
              },
            ),
          ),
        ),
      );

      InAppWebViewInspector.show();
      await tester.pump();
      expect(InAppWebViewInspectorOverlayManager.isVisible, isTrue);
      expect(find.byType(InAppWebViewInspectorWidget), findsOneWidget);

      // Now mount a manual widget; the auto overlay must be removed
      showManual.value = true;
      await tester.pumpAndSettle();

      expect(InAppWebViewInspectorOverlayManager.isVisible, isFalse);
      expect(find.byType(InAppWebViewInspectorWidget), findsOneWidget);

      showManual.dispose();
    });

    testWidgets('toggleInspectorEnabled() hides overlay when disabling',
        (tester) async {
      InAppWebViewInspector.initializeDevelopment();

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: InAppWebViewInspector.navigatorKey,
          home: const Scaffold(body: SizedBox.expand()),
        ),
      );

      InAppWebViewInspector.enable();
      InAppWebViewInspector.show();
      await tester.pump();
      expect(InAppWebViewInspectorOverlayManager.isVisible, isTrue);

      InAppWebViewInspector.instance.toggleInspectorEnabled();
      await tester.pump();

      expect(InAppWebViewInspector.isEnabled, isFalse);
      expect(InAppWebViewInspector.isVisible, isFalse);
      expect(InAppWebViewInspectorOverlayManager.isVisible, isFalse);
      expect(find.byType(InAppWebViewInspectorWidget), findsNothing);
    });

    test(
        'dispose() is idempotent and Factory.initialize() disposes old instance',
        () {
      InAppWebViewInspector.initializeDevelopment();
      final first = InAppWebViewInspector.instance;

      // Re-initializing should dispose the previous instance cleanly
      InAppWebViewInspector.initializeDevelopment();
      final second = InAppWebViewInspector.instance;

      expect(identical(first, second), isFalse);

      // Double dispose must not throw
      expect(() {
        InAppWebViewInspector.dispose();
        InAppWebViewInspector.dispose();
      }, returnsNormally);
    });
  });
}

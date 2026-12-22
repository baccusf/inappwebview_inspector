import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inappwebview_inspector/inappwebview_inspector.dart';

void main() {
  tearDown(() {
    InAppWebViewInspector.dispose();
    InAppWebViewInspectorOverlayManager.reset();
  });

  test('example app inspector development initialization works', () {
    InAppWebViewInspector.initializeDevelopment(
      enableScriptHistory: true,
      maxScriptHistoryCount: 25,
      localizations: InAppWebViewInspectorLocalizations.english,
    );

    expect(InAppWebViewInspector.isInitialized, isTrue);
    expect(InAppWebViewInspector.isVisible, isFalse);
  });

  testWidgets('example home page renders grouped demo sections', (
    tester,
  ) async {
    InAppWebViewInspector.initializeDevelopment();

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('BASIC DEMOS'), findsOneWidget);
    expect(find.text('Single WebView'), findsOneWidget);
    expect(find.text('Multiple WebViews'), findsOneWidget);
    expect(find.text('Console Logging'), findsOneWidget);
    expect(find.text('JavaScript Execution'), findsOneWidget);
    expect(find.text('ADVANCED FEATURES'), findsOneWidget);
    expect(find.text('Network & Storage Lab'), findsOneWidget);
  });
}

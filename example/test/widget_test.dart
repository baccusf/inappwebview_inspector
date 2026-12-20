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
}

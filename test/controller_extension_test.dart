import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inappwebview_inspector/inappwebview_inspector.dart';

class _FakeController implements InAppWebViewController {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  tearDown(() {
    InAppWebViewInspector.dispose();
    InAppWebViewInspectorOverlayManager.reset();
  });

  group('InAppWebViewControllerInspectorExtension & static tear-offs', () {
    test('registerInspector registers with explicit ID and tracks weak mapping',
        () {
      InAppWebViewInspector.initializeDevelopment();
      final controller = _FakeController();

      final id = controller.registerInspector(
        id: 'main_webview',
        url: 'https://flutter.dev',
      );

      expect(id, 'main_webview');
      expect(controller.inspectorWebViewId, 'main_webview');
      expect(InAppWebViewInspector.instance.hasWebView('main_webview'), isTrue);
      expect(
        InAppWebViewInspector.instance.getWebView('main_webview')?.url,
        'https://flutter.dev',
      );
    });

    test('registerInspector auto-generates unique IDs when omitted', () {
      InAppWebViewInspector.initializeDevelopment();
      final c1 = _FakeController();
      final c2 = _FakeController();

      final id1 = c1.registerInspector(url: 'https://flutter.dev');
      final id2 = c2.registerInspector(url: 'https://dart.dev');

      expect(id1, 'webview_1');
      expect(id2, 'webview_2');
      expect(c1.inspectorWebViewId, 'webview_1');
      expect(c2.inspectorWebViewId, 'webview_2');
    });

    test(
        'static tear-offs route multi-WebView URL updates and console logs automatically',
        () {
      InAppWebViewInspector.initializeDevelopment();
      final c1 = _FakeController();
      final c2 = _FakeController();

      c1.registerInspector(id: 'primary', url: 'https://flutter.dev');
      c2.registerInspector(id: 'popup', url: 'https://pub.dev');

      InAppWebViewInspector.handleLoadStop(
        c1,
        WebUri('https://flutter.dev/docs'),
      );
      InAppWebViewInspector.handleUpdateVisitedHistory(
        c2,
        WebUri('https://pub.dev/packages'),
        false,
      );
      InAppWebViewInspector.handleConsoleMessage(
        c1,
        ConsoleMessage(
          message: 'from primary',
          messageLevel: ConsoleMessageLevel.LOG,
        ),
      );
      InAppWebViewInspector.handleConsoleMessage(
        c2,
        ConsoleMessage(
          message: 'from popup',
          messageLevel: ConsoleMessageLevel.WARNING,
        ),
      );

      expect(
        InAppWebViewInspector.instance.getWebView('primary')?.url,
        'https://flutter.dev/docs',
      );
      expect(
        InAppWebViewInspector.instance.getWebView('popup')?.url,
        'https://pub.dev/packages',
      );

      final primaryLogs =
          InAppWebViewInspector.instance.getConsoleLogsForWebView('primary');
      final popupLogs =
          InAppWebViewInspector.instance.getConsoleLogsForWebView('popup');

      expect(primaryLogs.length, 1);
      expect(primaryLogs.first.message, 'from primary');
      expect(popupLogs.length, 1);
      expect(popupLogs.first.message, 'from popup');
    });

    test(
        'extension helpers update URL, log console, toggle visibility, and unregister',
        () {
      InAppWebViewInspector.initializeDevelopment();
      final controller = _FakeController();

      controller.registerInspector(id: 'main', url: 'https://flutter.dev');

      controller.updateInspectorUrl(WebUri('https://dart.dev'));
      expect(
        InAppWebViewInspector.instance.getWebView('main')?.url,
        'https://dart.dev',
      );

      controller.updateInspectorUrl('https://pub.dev');
      expect(
        InAppWebViewInspector.instance.getWebView('main')?.url,
        'https://pub.dev',
      );

      // Null URL should safely no-op
      controller.updateInspectorUrl(null);
      expect(
        InAppWebViewInspector.instance.getWebView('main')?.url,
        'https://pub.dev',
      );

      controller.logInspectorConsole(
        ConsoleMessage(
          message: 'extension log',
          messageLevel: ConsoleMessageLevel.ERROR,
        ),
      );
      expect(
        InAppWebViewInspector.instance.consoleLogs.first.message,
        'extension log',
      );

      controller.setInspectorVisibility(false);
      expect(
        InAppWebViewInspector.instance.getWebView('main')?.isVisible,
        isFalse,
      );

      controller.unregisterInspector();
      expect(controller.inspectorWebViewId, isNull);
      expect(InAppWebViewInspector.instance.hasWebView('main'), isFalse);
    });

    test(
        'legacy registerWebView also works with static tear-offs and dispose cleanup',
        () {
      InAppWebViewInspector.initializeDevelopment();
      final controller = _FakeController();

      InAppWebViewInspector.registerWebView(
        'legacy_id',
        controller,
        'https://flutter.dev',
      );

      expect(controller.inspectorWebViewId, 'legacy_id');

      InAppWebViewInspector.handleConsoleMessage(
        controller,
        ConsoleMessage(
          message: 'legacy tear-off',
          messageLevel: ConsoleMessageLevel.LOG,
        ),
      );
      expect(
        InAppWebViewInspector.instance
            .getConsoleLogsForWebView('legacy_id')
            .first
            .message,
        'legacy tear-off',
      );

      InAppWebViewInspector.dispose();
      expect(controller.inspectorWebViewId, isNull);
    });

    test(
        'extension methods and static tear-offs safely no-op when uninitialized or unregistered',
        () {
      InAppWebViewInspector.dispose();
      final controller = _FakeController();

      expect(() {
        controller.registerInspector(id: 'main', url: 'https://flutter.dev');
        controller.updateInspectorUrl(WebUri('https://dart.dev'));
        controller.logInspectorConsole(
          ConsoleMessage(
            message: 'ignored',
            messageLevel: ConsoleMessageLevel.LOG,
          ),
        );
        controller.setInspectorVisibility(true);
        InAppWebViewInspector.handleLoadStop(
          controller,
          WebUri('https://dart.dev'),
        );
        InAppWebViewInspector.handleUpdateVisitedHistory(
          controller,
          WebUri('https://dart.dev'),
          false,
        );
        InAppWebViewInspector.handleConsoleMessage(
          controller,
          ConsoleMessage(
            message: 'ignored',
            messageLevel: ConsoleMessageLevel.LOG,
          ),
        );
        controller.unregisterInspector();
      }, returnsNormally);

      expect(controller.inspectorWebViewId, isNull);
    });
  });
}

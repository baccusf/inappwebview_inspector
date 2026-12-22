// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inappwebview_inspector/inappwebview_inspector.dart';

class _MockCookieManager implements CookieManager {
  List<Cookie> cookies = [];
  final List<String> deletedNames = [];
  final List<String?> deletedDomains = [];
  final List<String?> deletedPaths = [];
  int clearCalls = 0;

  @override
  Future<List<Cookie>> getCookies({
    required WebUri url,
    @Deprecated('Use webViewController instead')
    InAppWebViewController? iosBelow11WebViewController,
    InAppWebViewController? webViewController,
  }) async {
    return List<Cookie>.from(cookies);
  }

  @override
  Future<bool> setCookie({
    required WebUri url,
    required String name,
    required String value,
    String path = '/',
    String? domain,
    int? expiresDate,
    int? maxAge,
    bool? isSecure,
    bool? isHttpOnly,
    HTTPCookieSameSitePolicy? sameSite,
    @Deprecated('Use webViewController instead')
    InAppWebViewController? iosBelow11WebViewController,
    InAppWebViewController? webViewController,
  }) async {
    cookies.removeWhere((c) => c.name == name);
    cookies.add(
      Cookie(
        name: name,
        value: value,
        domain: domain ?? url.host,
        path: path,
        isSecure: isSecure ?? false,
        isHttpOnly: isHttpOnly ?? false,
      ),
    );
    return true;
  }

  @override
  Future<bool> deleteCookie({
    required WebUri url,
    required String name,
    String path = '/',
    String? domain,
    @Deprecated('Use webViewController instead')
    InAppWebViewController? iosBelow11WebViewController,
    InAppWebViewController? webViewController,
  }) async {
    deletedNames.add(name);
    deletedDomains.add(domain);
    deletedPaths.add(path);
    cookies.removeWhere((c) => c.name == name);
    return true;
  }

  @override
  Future<bool> deleteCookies({
    required WebUri url,
    String path = '/',
    String? domain,
    @Deprecated('Use webViewController instead')
    InAppWebViewController? iosBelow11WebViewController,
    InAppWebViewController? webViewController,
  }) async {
    clearCalls++;
    cookies.clear();
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubController implements InAppWebViewController {
  final WebUri? currentUrl;
  final dynamic Function(String source)? onEvaluate;
  final List<UserScript> addedUserScripts = [];
  final List<String> addedHandlers = [];

  _StubController({this.currentUrl, this.onEvaluate});

  @override
  Future<WebUri?> getUrl() async => currentUrl;

  @override
  Future<dynamic> evaluateJavascript({
    required String source,
    ContentWorld? contentWorld,
  }) async {
    return onEvaluate?.call(source);
  }

  @override
  Future<void> addUserScript({required UserScript userScript}) async {
    addedUserScripts.add(userScript);
  }

  @override
  Future<void> removeUserScriptsByGroupName(
      {required String groupName}) async {}

  @override
  void addJavaScriptHandler({
    required String handlerName,
    required JavaScriptHandlerCallback callback,
  }) {
    addedHandlers.add(handlerName);
  }

  @override
  JavaScriptHandlerCallback? removeJavaScriptHandler({
    required String handlerName,
  }) =>
      null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  tearDown(() {
    InAppWebViewInspector.dispose();
    InAppWebViewInspectorOverlayManager.reset();
  });

  group('Native CookieManager HttpOnly & Secure Support', () {
    test(
      'merges native HttpOnly/Secure cookies with document.cookie and deletes via CookieManager',
      () async {
        final cookieManager = _MockCookieManager()
          ..cookies = [
            Cookie(
              name: 'auth_session',
              value: 'secret_jwt',
              domain: '.example.com',
              path: '/api',
              isHttpOnly: true,
              isSecure: true,
            ),
            Cookie(
              name: 'theme',
              value: 'dark',
              domain: 'example.com',
              path: '/',
              isHttpOnly: false,
              isSecure: false,
            ),
          ];

        final controller = _StubController(
          currentUrl: WebUri('https://example.com/dashboard'),
          onEvaluate: (source) {
            if (source.contains('document.cookie')) {
              return '{"ok":true,"items":[{"key":"theme","value":"dark"},{"key":"js_only","value":"1"}]}';
            }
            return '{"ok":true}';
          },
        );

        final result = await InAppWebViewInspectorStorageService.fetchEntries(
          controller,
          InAppWebViewInspectorStorageType.cookies,
          cookieManager: cookieManager,
        );

        expect(result.hasError, isFalse);
        expect(result.entries.length, equals(3));

        final auth = result.entries.firstWhere((e) => e.key == 'auth_session');
        expect(auth.value, equals('secret_jwt'));
        expect(auth.isHttpOnly, isTrue);
        expect(auth.isSecure, isTrue);
        expect(auth.domain, equals('.example.com'));
        expect(auth.path, equals('/api'));

        final jsOnly = result.entries.firstWhere((e) => e.key == 'js_only');
        expect(jsOnly.value, equals('1'));
        expect(jsOnly.isHttpOnly, isFalse);

        // Removing an HttpOnly cookie invokes CookieManager.deleteCookie with domain & path.
        final removeErr = await InAppWebViewInspectorStorageService.removeEntry(
          controller,
          InAppWebViewInspectorStorageType.cookies,
          'auth_session',
          url: 'https://example.com/dashboard',
          domain: '.example.com',
          path: '/api',
          cookieManager: cookieManager,
        );
        expect(removeErr, isNull);
        expect(cookieManager.deletedNames, contains('auth_session'));
        expect(cookieManager.deletedDomains, contains('.example.com'));
        expect(cookieManager.deletedPaths, contains('/api'));

        // clearAll invokes CookieManager.deleteCookies.
        final clearErr = await InAppWebViewInspectorStorageService.clearAll(
          controller,
          InAppWebViewInspectorStorageType.cookies,
          url: 'https://example.com/dashboard',
          cookieManager: cookieManager,
        );
        expect(clearErr, isNull);
        expect(cookieManager.clearCalls, equals(1));
      },
    );
  });

  group('0ms Initial Network UserScript & Per-WebView Network Option', () {
    test('createNetworkUserScript returns AT_DOCUMENT_START hook script', () {
      final script = InAppWebViewInspector.createNetworkUserScript();
      expect(
        script.groupName,
        equals(InAppWebViewInspectorNetworkService.userScriptGroupName),
      );
      expect(
        script.injectionTime,
        equals(UserScriptInjectionTime.AT_DOCUMENT_START),
      );
      expect(script.source, contains('__inappwebviewInspectorNetHooked'));
    });

    test(
      'registerInspector supports per-WebView enableNetworkMonitoring override',
      () async {
        // Global auto-start OFF -> per-WebView true overrides and enables hook
        InAppWebViewInspector.initializeDevelopment(
          enableNetworkMonitoring: false,
        );
        final ctrl1 = _StubController();
        final ctrl2 = _StubController();

        ctrl1.registerInspector(
          id: 'wv_enabled',
          url: 'https://a.example.com',
          enableNetworkMonitoring: true,
        );
        ctrl2.registerInspector(
          id: 'wv_default',
          url: 'https://b.example.com',
        );
        await Future<void>.delayed(Duration.zero);

        expect(
          InAppWebViewInspector.instance
              .isNetworkMonitoringEnabledFor('wv_enabled'),
          isTrue,
        );
        expect(
          InAppWebViewInspector.instance
              .isNetworkMonitoringEnabledFor('wv_default'),
          isFalse,
        );

        // Global auto-start ON -> per-WebView false suppresses auto-enable
        InAppWebViewInspector.initializeDevelopment(
          enableNetworkMonitoring: true,
        );
        final ctrl3 = _StubController();
        ctrl3.registerInspector(
          id: 'wv_suppressed',
          url: 'https://c.example.com',
          enableNetworkMonitoring: false,
        );
        await Future<void>.delayed(Duration.zero);

        expect(
          InAppWebViewInspector.instance
              .isNetworkMonitoringEnabledFor('wv_suppressed'),
          isFalse,
        );
      },
    );
  });

  group('System Theme, Platform Locale, BottomSheet Helper & INFO Chip', () {
    testWidgets('Theme.fromBrightness and Theme.of resolve dark/light', (
      tester,
    ) async {
      expect(
        InAppWebViewInspectorTheme.fromBrightness(Brightness.dark),
        equals(InAppWebViewInspectorTheme.dark),
      );
      expect(
        InAppWebViewInspectorTheme.fromBrightness(Brightness.light),
        equals(InAppWebViewInspectorTheme.light),
      );

      InAppWebViewInspectorTheme? resolvedLight;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(platformBrightness: Brightness.light),
          child: Builder(
            builder: (context) {
              resolvedLight = InAppWebViewInspectorTheme.of(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(resolvedLight, equals(InAppWebViewInspectorTheme.light));
    });

    testWidgets(
      'Localizations.fromLocale, fromPlatformLocale, and fromContext resolve correctly',
      (tester) async {
        expect(
          InAppWebViewInspectorLocalizations.supportedPresets.length,
          equals(8),
        );
        expect(
          InAppWebViewInspectorLocalizations.fromLocale(
            const Locale('ko', 'KR'),
          ),
          equals(InAppWebViewInspectorLocalizations.korean),
        );
        expect(
          InAppWebViewInspectorLocalizations.fromLocale(const Locale('ja')),
          equals(InAppWebViewInspectorLocalizations.japanese),
        );
        expect(
          InAppWebViewInspectorLocalizations.fromPlatformLocale(),
          isA<InAppWebViewInspectorLocalizations>(),
        );

        InAppWebViewInspectorLocalizations? contextLoc;
        await tester.pumpWidget(
          Localizations(
            locale: const Locale('de', 'DE'),
            delegates: const [
              DefaultWidgetsLocalizations.delegate,
            ],
            child: Builder(
              builder: (context) {
                contextLoc =
                    InAppWebViewInspectorLocalizations.fromContext(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        );
        expect(contextLoc, equals(InAppWebViewInspectorLocalizations.german));
      },
    );

    testWidgets(
      'InAppWebViewInspector.showBottomSheet opens modal bottom sheet with panel',
      (tester) async {
        InAppWebViewInspector.initializeDevelopment();

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    InAppWebViewInspector.showBottomSheet(
                      context,
                      initialTab: InAppWebViewInspectorTab.info,
                    );
                  },
                  child: const Text('Open Sheet'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Sheet'));
        await tester.pumpAndSettle();

        expect(find.byType(InAppWebViewInspectorPanel), findsOneWidget);
      },
    );

    testWidgets('Console INFO chip filters ConsoleMessageLevel.TIP entries', (
      tester,
    ) async {
      InAppWebViewInspector.initializeDevelopment();
      InAppWebViewInspector.addCustomConsoleLogs([
        InAppWebViewInspectorConsoleMessage(
          webViewId: 'main',
          level: ConsoleMessageLevel.LOG,
          message: 'standard_log_line',
          timestamp: DateTime(2026, 1, 1, 12, 0, 1),
        ),
        InAppWebViewInspectorConsoleMessage(
          webViewId: 'main',
          level: ConsoleMessageLevel.TIP,
          message: 'tip_info_line',
          timestamp: DateTime(2026, 1, 1, 12, 0, 2),
        ),
      ]);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 420,
              height: 520,
              child: InAppWebViewInspectorPanel(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('INFO'), findsAtLeastNWidgets(1));
      expect(find.text('standard_log_line'), findsOneWidget);
      expect(find.text('tip_info_line'), findsOneWidget);

      await tester.tap(find.text('INFO').first);
      await tester.pumpAndSettle();

      expect(find.text('tip_info_line'), findsOneWidget);
      expect(find.text('standard_log_line'), findsNothing);
    });
  });
}

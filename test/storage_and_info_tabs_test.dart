import 'dart:convert';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inappwebview_inspector/inappwebview_inspector.dart';

class _FakeDevToolsController implements InAppWebViewController {
  final Map<String, String> localStorage = {};
  final Map<String, String> sessionStorage = {};
  final Map<String, String> cookies = {};

  final List<String> evaluatedScripts = [];
  final List<String> loadedUrls = [];
  int goBackCalls = 0;
  int goForwardCalls = 0;
  int reloadCalls = 0;

  bool simulateStorageError = false;
  String pageTitle = 'Flutter DevTools Demo';
  String pageUrl = 'https://flutter.dev';
  String readyState = 'complete';
  int viewportWidth = 390;
  int viewportHeight = 844;
  double dpr = 3.0;
  int domNodeCount = 412;
  int loadTimeMs = 180;
  String userAgent = 'Mozilla/5.0 FlutterTest';

  @override
  Future<dynamic> evaluateJavascript({
    required String source,
    ContentWorld? contentWorld,
  }) async {
    evaluatedScripts.add(source);

    if (source.contains('performance.getEntriesByType')) {
      return jsonEncode({
        'title': pageTitle,
        'url': pageUrl,
        'readyState': readyState,
        'viewportWidth': viewportWidth,
        'viewportHeight': viewportHeight,
        'devicePixelRatio': dpr,
        'domNodeCount': domNodeCount,
        'userAgent': userAgent,
        'loadTimeMs': loadTimeMs,
      });
    }

    if (simulateStorageError) {
      return jsonEncode({
        'ok': false,
        'error': 'SecurityError: Storage is disabled',
      });
    }

    // Handle localStorage / sessionStorage
    if (source.contains('window.localStorage') ||
        source.contains('window.sessionStorage')) {
      final store = source.contains('window.localStorage')
          ? localStorage
          : sessionStorage;

      if (source.contains('.setItem(')) {
        final match = RegExp(r'\.setItem\((.+),\s*(.+)\);').firstMatch(source);
        if (match != null) {
          final key = jsonDecode(match.group(1)!) as String;
          final value = jsonDecode(match.group(2)!) as String;
          store[key] = value;
        }
        return jsonEncode({'ok': true});
      }

      if (source.contains('.removeItem(')) {
        final match = RegExp(r'\.removeItem\((.+)\);').firstMatch(source);
        if (match != null) {
          final key = jsonDecode(match.group(1)!) as String;
          store.remove(key);
        }
        return jsonEncode({'ok': true});
      }

      if (source.contains('.clear();')) {
        store.clear();
        return jsonEncode({'ok': true});
      }

      final sortedKeys = store.keys.toList()..sort();
      return jsonEncode({
        'ok': true,
        'items':
            sortedKeys.map((k) => {'key': k, 'value': store[k] ?? ''}).toList(),
      });
    }

    // Handle cookies
    if (source.contains('document.cookie')) {
      if (source.contains('var k = ') && source.contains('var v = ')) {
        final kMatch = RegExp(r'var k = (.+);').firstMatch(source);
        final vMatch = RegExp(r'var v = (.+);').firstMatch(source);
        if (kMatch != null && vMatch != null) {
          final key = jsonDecode(kMatch.group(1)!) as String;
          final value = jsonDecode(vMatch.group(1)!) as String;
          cookies[key] = value;
        }
        return jsonEncode({'ok': true});
      }

      if (source.contains('var k = encodeURIComponent(')) {
        final kMatch =
            RegExp(r'var k = encodeURIComponent\((.+)\);').firstMatch(source);
        if (kMatch != null) {
          final key = jsonDecode(kMatch.group(1)!) as String;
          cookies.remove(key);
        }
        return jsonEncode({'ok': true});
      }

      if (source.contains('expires=Thu, 01 Jan 1970')) {
        cookies.clear();
        return jsonEncode({'ok': true});
      }

      final sortedKeys = cookies.keys.toList()..sort();
      return jsonEncode({
        'ok': true,
        'items': sortedKeys
            .map((k) => {'key': k, 'value': cookies[k] ?? ''})
            .toList(),
      });
    }

    return null;
  }

  @override
  Future<void> loadUrl({
    required URLRequest urlRequest,
    WebUri? allowingReadAccessTo,
    // ignore: deprecated_member_use
    Uri? iosAllowingReadAccessTo,
  }) async {
    final url = urlRequest.url?.toString() ?? '';
    loadedUrls.add(url);
    pageUrl = url;
  }

  @override
  Future<void> goBack() async {
    goBackCalls++;
  }

  @override
  Future<void> goForward() async {
    goForwardCalls++;
  }

  @override
  Future<void> reload() async {
    reloadCalls++;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  tearDown(() {
    InAppWebViewInspector.dispose();
    InAppWebViewInspectorOverlayManager.reset();
  });

  group('InAppWebViewInspectorStorageService', () {
    test('supports CRUD operations for localStorage, sessionStorage & cookies',
        () async {
      final controller = _FakeDevToolsController();

      for (final type in InAppWebViewInspectorStorageType.values) {
        final setErr = await InAppWebViewInspectorStorageService.setEntry(
          controller,
          type,
          'theme',
          'dark',
        );
        expect(setErr, isNull);

        await InAppWebViewInspectorStorageService.setEntry(
          controller,
          type,
          'token',
          'abc"123',
        );

        final fetched = await InAppWebViewInspectorStorageService.fetchEntries(
          controller,
          type,
        );
        expect(fetched.hasError, isFalse);
        expect(fetched.entries.length, 2);
        expect(fetched.entries[0].key, 'theme');
        expect(fetched.entries[0].value, 'dark');
        expect(fetched.entries[1].key, 'token');
        expect(fetched.entries[1].value, 'abc"123');

        final removeErr = await InAppWebViewInspectorStorageService.removeEntry(
          controller,
          type,
          'theme',
        );
        expect(removeErr, isNull);

        final afterRemove =
            await InAppWebViewInspectorStorageService.fetchEntries(
          controller,
          type,
        );
        expect(afterRemove.entries.length, 1);
        expect(afterRemove.entries.first.key, 'token');

        final clearErr = await InAppWebViewInspectorStorageService.clearAll(
          controller,
          type,
        );
        expect(clearErr, isNull);

        final afterClear =
            await InAppWebViewInspectorStorageService.fetchEntries(
          controller,
          type,
        );
        expect(afterClear.entries, isEmpty);
      }
    });

    test('propagates SecurityError cleanly from JS evaluation', () async {
      final controller = _FakeDevToolsController()..simulateStorageError = true;

      final result = await InAppWebViewInspectorStorageService.fetchEntries(
        controller,
        InAppWebViewInspectorStorageType.localStorage,
      );

      expect(result.hasError, isTrue);
      expect(result.error, contains('SecurityError'));
    });
  });

  group('InAppWebViewInspectorPageInfoService', () {
    test('normalizeUrl prepends https:// when scheme is omitted', () {
      expect(
        InAppWebViewInspectorPageInfoService.normalizeUrl('flutter.dev'),
        'https://flutter.dev',
      );
      expect(
        InAppWebViewInspectorPageInfoService.normalizeUrl(
            'http://localhost:8080'),
        'http://localhost:8080',
      );
      expect(
        InAppWebViewInspectorPageInfoService.normalizeUrl('about:blank'),
        'about:blank',
      );
      expect(
        InAppWebViewInspectorPageInfoService.normalizeUrl('   '),
        '',
      );
    });

    test('fetchPageInfo parses metadata and formats viewport/load time',
        () async {
      final controller = _FakeDevToolsController();
      final info = await InAppWebViewInspectorPageInfoService.fetchPageInfo(
        controller,
      );

      expect(info.hasError, isFalse);
      expect(info.title, 'Flutter DevTools Demo');
      expect(info.url, 'https://flutter.dev');
      expect(info.readyState, 'complete');
      expect(info.formattedViewport, '390 × 844 @ 3.0x');
      expect(info.domNodeCount, 412);
      expect(info.formattedLoadTime, '180 ms');
      expect(info.userAgent, 'Mozilla/5.0 FlutterTest');
    });
  });

  group('DevTools Localizations', () {
    test('all 8 language presets include Phase 2 tab and DevTools strings', () {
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
        expect(loc.tabConsole, isNotEmpty);
        expect(loc.tabStorage, isNotEmpty);
        expect(loc.tabInfo, isNotEmpty);
        expect(loc.pageInfoTitle, isNotEmpty);
        expect(loc.noStorageEntries, isNotEmpty);
      }
    });
  });

  group('InAppWebViewInspectorPanel DevTools Tabs Widget Tests', () {
    testWidgets('switches between Console, Storage, and Info tabs',
        (tester) async {
      InAppWebViewInspector.initializeDevelopment();
      final controller = _FakeDevToolsController()
        ..localStorage['demo_key'] = 'demo_val'
        ..localStorage['demo_json'] = '{"env":"dev","count":3}'
        ..sessionStorage['step'] = 'payment'
        ..cookies['sid'] = 'xyz789';

      controller.registerInspector(
        id: 'main',
        url: 'https://flutter.dev',
      );

      final visitedTabs = <InAppWebViewInspectorTab>[];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 380,
              height: 520,
              child: InAppWebViewInspectorPanel(
                onTabChanged: visitedTabs.add,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Starts on Console tab by default
      expect(find.text('Console Output'), findsOneWidget);

      // Switch to Storage tab
      await tester.tap(find.text('Storage'));
      await tester.pumpAndSettle();

      expect(visitedTabs, [InAppWebViewInspectorTab.storage]);
      expect(find.text('demo_key'), findsOneWidget);
      expect(find.text('demo_val'), findsOneWidget);
      expect(find.text('demo_json'), findsOneWidget);
      // JSON value rendered with InAppWebViewInspectorJsonTreeView
      expect(find.byType(InAppWebViewInspectorJsonTreeView), findsOneWidget);

      // Search inside Storage tab
      await tester.enterText(
        find.widgetWithText(TextField, 'Filter by key or value...'),
        'demo_key',
      );
      await tester.pumpAndSettle();
      expect(find.text('demo_val'), findsOneWidget);
      expect(find.text('demo_json'), findsNothing);

      // Clear search and add a new entry via inline composer
      await tester.enterText(
        find.widgetWithText(TextField, 'Filter by key or value...'),
        '',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Add Entry'));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Key'), 'new_key');
      await tester.enterText(
        find.widgetWithText(TextField, 'Value'),
        'new_value',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(controller.localStorage['new_key'], 'new_value');
      expect(find.text('new_value'), findsOneWidget);

      // Edit an entry via inline composer
      await tester.tap(find.byTooltip('Edit').first);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Value'),
        'updated_value',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('updated_value'), findsOneWidget);

      // Delete an entry
      final countBeforeDelete = controller.localStorage.length;
      await tester.tap(find.byTooltip('Delete').first);
      await tester.pumpAndSettle();
      expect(controller.localStorage.length, countBeforeDelete - 1);

      // Switch to Cookies segment
      await tester.tap(find.text('Cookies'));
      await tester.pumpAndSettle();
      expect(find.text('sid'), findsOneWidget);
      expect(find.text('xyz789'), findsOneWidget);

      // Clear all cookies
      await tester.tap(find.byTooltip('Clear All'));
      await tester.pumpAndSettle();
      expect(controller.cookies, isEmpty);
      expect(find.text('No entries found.'), findsOneWidget);

      // Switch to Info tab
      await tester.tap(find.text('Info'));
      await tester.pumpAndSettle();

      expect(
        visitedTabs,
        [InAppWebViewInspectorTab.storage, InAppWebViewInspectorTab.info],
      );
      expect(find.text('Page & Environment'), findsOneWidget);
      expect(find.text('Flutter DevTools Demo'), findsOneWidget);
      expect(find.text('complete'), findsOneWidget);
      expect(find.text('390 × 844 @ 3.0x'), findsOneWidget);
      expect(find.text('412'), findsOneWidget);
      expect(find.text('180 ms'), findsOneWidget);

      // Test Back / Forward / Reload navigation controls
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Forward'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Reload'));
      await tester.pumpAndSettle();

      expect(controller.goBackCalls, 1);
      expect(controller.goForwardCalls, 1);
      expect(controller.reloadCalls, 1);

      // Test URL bar Go navigation (auto-prepends https://)
      await tester.enterText(
        find.byType(TextField).first,
        'pub.dev',
      );
      await tester.tap(find.text('Go'));
      await tester.pumpAndSettle();

      expect(controller.loadedUrls, ['https://pub.dev']);
      expect(
        InAppWebViewInspector.instance.getWebView('main')?.url,
        'https://pub.dev',
      );
    });
  });
}

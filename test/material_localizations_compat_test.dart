// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inappwebview_inspector/inappwebview_inspector.dart';

class _StubController implements InAppWebViewController {
  @override
  Future<dynamic> evaluateJavascript({
    required String source,
    ContentWorld? contentWorld,
  }) async {
    return null;
  }

  @override
  void addJavaScriptHandler({
    required String handlerName,
    required JavaScriptHandlerCallback callback,
  }) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  tearDown(() {
    InAppWebViewInspector.dispose();
    InAppWebViewInspectorOverlayManager.reset();
  });

  group('ensureInspectorLocalizations', () {
    testWidgets(
        'returns child untouched when Material and Cupertino localizations exist',
        (tester) async {
      const markerChild = SizedBox(key: ValueKey<String>('marker'));
      Widget? returned;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              returned = ensureInspectorLocalizations(context, markerChild);
              return returned!;
            },
          ),
        ),
      );

      expect(identical(returned, markerChild), isTrue);
    });

    testWidgets(
        'overrides missing delegates while preserving non-English host locale',
        (tester) async {
      Locale? resolvedLocale;
      MaterialLocalizations? resolvedMaterial;
      CupertinoLocalizations? resolvedCupertino;

      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          locale: const Locale('ko', 'KR'),
          supportedLocales: const [Locale('ko', 'KR'), Locale('en')],
          localizationsDelegates: const [
            DefaultWidgetsLocalizations.delegate,
          ],
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, __) => builder(context),
          ),
          home: Builder(
            builder: (context) => ensureInspectorLocalizations(
              context,
              Builder(
                builder: (innerContext) {
                  resolvedLocale = Localizations.maybeLocaleOf(innerContext);
                  resolvedMaterial = Localizations.of<MaterialLocalizations>(
                    innerContext,
                    MaterialLocalizations,
                  );
                  resolvedCupertino = Localizations.of<CupertinoLocalizations>(
                    innerContext,
                    CupertinoLocalizations,
                  );
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(resolvedLocale, const Locale('ko', 'KR'));
      expect(resolvedMaterial, isNotNull);
      expect(resolvedCupertino, isNotNull);
    });

    testWidgets(
        'wraps with standalone Localizations when no ancestor Localizations exists',
        (tester) async {
      MaterialLocalizations? resolvedMaterial;
      CupertinoLocalizations? resolvedCupertino;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Builder(
            builder: (context) => ensureInspectorLocalizations(
              context,
              Builder(
                builder: (innerContext) {
                  resolvedMaterial = Localizations.of<MaterialLocalizations>(
                    innerContext,
                    MaterialLocalizations,
                  );
                  resolvedCupertino = Localizations.of<CupertinoLocalizations>(
                    innerContext,
                    CupertinoLocalizations,
                  );
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(resolvedMaterial, isNotNull);
      expect(resolvedCupertino, isNotNull);
    });
  });

  group(
      'Host apps without SDK MaterialLocalizations (Flutter 3.50+ material_ui / WidgetsApp)',
      () {
    testWidgets(
        'InAppWebViewInspectorWidget renders via overlay and switches all 4 tabs in WidgetsApp (non-English locale)',
        (tester) async {
      InAppWebViewInspector.initializeDevelopment();
      final controller = _StubController();
      controller.registerInspector(id: 'main', url: 'https://flutter.dev');

      await tester.pumpWidget(
        WidgetsApp(
          navigatorKey: InAppWebViewInspector.navigatorKey,
          color: const Color(0xFF000000),
          locale: const Locale('ko', 'KR'),
          supportedLocales: const [Locale('ko', 'KR'), Locale('en')],
          localizationsDelegates: const [
            DefaultWidgetsLocalizations.delegate,
          ],
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, __) => builder(context),
          ),
          home: const SizedBox.expand(),
        ),
      );
      await tester.pumpAndSettle();

      // Auto-inject into root Overlay via show()
      InAppWebViewInspector.show();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(InAppWebViewInspectorWidget), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);

      // Type in Console JavaScript input
      await tester.enterText(find.byType(TextField), 'document.title');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Switch across Network, Storage, Info, and back to Console
      await tester.tap(find.text('Network'));
      await tester.pumpAndSettle();
      expect(find.text('Network monitoring is off'), findsOneWidget);

      await tester.tap(find.text('Storage'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Add Entry'), findsOneWidget);
      await tester.tap(find.byTooltip('Add Entry'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, 'Key'), findsOneWidget);

      await tester.tap(find.text('Info'));
      await tester.pumpAndSettle();
      expect(find.text('Page & Environment'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);

      await tester.tap(find.text('Console'));
      await tester.pumpAndSettle();
      expect(find.text('Console Output'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'InAppWebViewInspectorPanel renders standalone without Localizations or Material ancestor',
        (tester) async {
      InAppWebViewInspector.initializeDevelopment();
      final controller = _StubController();
      controller.registerInspector(id: 'main', url: 'https://flutter.dev');

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(400, 700)),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Overlay(
              initialEntries: [
                OverlayEntry(
                  builder: (_) => const SizedBox(
                    width: 400,
                    height: 600,
                    child: InAppWebViewInspectorPanel(),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(InAppWebViewInspectorPanel), findsOneWidget);

      // Verify TextField input & all 4 DevTools tabs work without MaterialApp
      await tester.enterText(find.byType(TextField), '1 + 1');
      await tester.pumpAndSettle();

      for (final tabLabel in ['Network', 'Storage', 'Info', 'Console']) {
        await tester.tap(find.text(tabLabel));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets(
        'InAppWebViewInspectorFloatingButton renders in WidgetsApp and via showFloatingButton()',
        (tester) async {
      InAppWebViewInspector.initializeDevelopment();

      await tester.pumpWidget(
        WidgetsApp(
          navigatorKey: InAppWebViewInspector.navigatorKey,
          color: const Color(0xFF000000),
          localizationsDelegates: const [
            DefaultWidgetsLocalizations.delegate,
          ],
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, __) => builder(context),
          ),
          home: const SizedBox.expand(),
        ),
      );
      await tester.pumpAndSettle();

      var tapped = false;
      InAppWebViewInspector.showFloatingButton(
        onPressed: () => tapped = true,
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(InAppWebViewInspectorFloatingButton), findsOneWidget);

      await tester.tap(find.byType(InAppWebViewInspectorFloatingButton));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
      expect(tester.takeException(), isNull);
    });
  });
}

import 'dart:convert';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inappwebview_inspector/inappwebview_inspector.dart';

class _ElementPickerController implements InAppWebViewController {
  final Map<String, JavaScriptHandlerCallback> handlers = {};
  final List<String> evaluatedScripts = [];
  String? nextRelativeResultJson;

  @override
  void addJavaScriptHandler({
    required String handlerName,
    required JavaScriptHandlerCallback callback,
  }) {
    handlers[handlerName] = callback;
  }

  @override
  JavaScriptHandlerCallback? removeJavaScriptHandler({
    required String handlerName,
  }) {
    return handlers.remove(handlerName);
  }

  @override
  Future<dynamic> evaluateJavascript({
    required String source,
    ContentWorld? contentWorld,
  }) async {
    evaluatedScripts.add(source);
    if (nextRelativeResultJson != null &&
        (source.contains('scrollIntoView') ||
            source.contains('serializeElement'))) {
      return nextRelativeResultJson;
    }
    return null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Map<String, dynamic> _sampleElementPayload({
  String tagName = 'button',
  String id = 'buy-btn',
  List<String> classes = const ['btn', 'btn-primary'],
}) {
  return {
    'tagName': tagName,
    'id': id,
    'classes': classes,
    'cssSelector': '#$id',
    'xpath': '//*[@id="$id"]',
    'textPreview': 'Primary Button',
    'outerHtmlPreview':
        '<button id="$id" class="btn btn-primary">Primary</button>',
    'attributes': {'id': id, 'data-action': 'checkout'},
    'boxModel': {
      'width': 140,
      'height': 42,
      'top': 120,
      'left': 24,
      'marginTop': 8,
      'marginRight': 0,
      'marginBottom': 8,
      'marginLeft': 0,
      'borderTop': 1,
      'borderRight': 1,
      'borderBottom': 1,
      'borderLeft': 1,
      'paddingTop': 10,
      'paddingRight': 16,
      'paddingBottom': 10,
      'paddingLeft': 16,
    },
    'computedStyles': {
      'display': 'inline-block',
      'background-color': 'rgb(37, 99, 235)',
      'color': 'rgb(255, 255, 255)',
      'font-size': '14px',
    },
    'parent': {
      'tagName': 'div',
      'id': '',
      'classes': ['action-row'],
    },
    'children': [
      {
        'tagName': 'span',
        'id': 'btn-label',
        'classes': ['label'],
        'childIndex': 0,
      },
    ],
    'hasPrevSibling': false,
    'hasNextSibling': true,
    'isInsideShadowDom': false,
  };
}

void main() {
  tearDown(() {
    InAppWebViewInspector.dispose();
    InAppWebViewInspectorOverlayManager.reset();
  });

  group('Element Info Model & Service', () {
    test('parses JS payload into InAppWebViewInspectorElementInfo accurately',
        () {
      final info = InAppWebViewInspectorElementInfo.fromJsPayload(
        'main',
        _sampleElementPayload(),
      );

      expect(info.webViewId, equals('main'));
      expect(info.tagName, equals('button'));
      expect(info.id, equals('buy-btn'));
      expect(info.displayTag, equals('button#buy-btn.btn.btn-primary'));
      expect(info.cssSelector, equals('#buy-btn'));
      expect(info.xpath, equals('//*[@id="buy-btn"]'));
      expect(info.boxModel.dimensionsLabel, equals('140 × 42'));
      expect(
        InAppWebViewInspectorBoxModel.formatEdge(info.boxModel.marginTop),
        equals('8'),
      );
      expect(
        InAppWebViewInspectorBoxModel.formatEdge(info.boxModel.marginLeft),
        equals('-'),
      );
      expect(info.attributes['data-action'], equals('checkout'));
      expect(info.computedStyles['display'], equals('inline-block'));
      expect(info.parent?.displayLabel, equals('div.action-row'));
      expect(info.children.single.displayLabel, equals('span#btn-label.label'));
      expect(info.hasNextSibling, isTrue);
    });

    test(
      'startElementPicker, JS callback confirmation, relative navigation, and cleanup work',
      () async {
        InAppWebViewInspector.initializeDevelopment();
        final controller = _ElementPickerController();
        controller.registerInspector(id: 'main', url: 'https://flutter.dev');

        final started = await InAppWebViewInspector.startElementPicker();
        expect(started, isTrue);
        expect(InAppWebViewInspector.isElementPickerActive, isTrue);
        expect(
          controller.handlers
              .containsKey(InAppWebViewInspectorElementService.jsHandlerName),
          isTrue,
        );

        // Simulate user releasing touch on an element -> JS invokes handler
        controller.handlers[InAppWebViewInspectorElementService.jsHandlerName]!
            .call([_sampleElementPayload()]);

        expect(InAppWebViewInspector.isElementPickerActive, isFalse);
        expect(InAppWebViewInspector.instance.selectedElement?.id, 'buy-btn');

        // Navigate to parent element
        controller.nextRelativeResultJson = jsonEncode(
          _sampleElementPayload(
            tagName: 'div',
            id: 'hero',
            classes: ['hero-card'],
          ),
        );
        final parent = await InAppWebViewInspector.instance
            .selectRelativeElement(
                InAppWebViewInspectorElementDirection.parent);
        expect(parent?.tagName, equals('div'));
        expect(parent?.id, equals('hero'));
        expect(InAppWebViewInspector.instance.selectedElement?.id, 'hero');

        // Clear highlight evaluates cleanup script
        final cleared = await InAppWebViewInspector.clearElementHighlight();
        expect(cleared, isTrue);
        expect(
          controller.evaluatedScripts.last,
          contains('clearHighlight'),
        );

        // Stopping picker removes JS handler
        await InAppWebViewInspector.startElementPicker();
        expect(InAppWebViewInspector.isElementPickerActive, isTrue);
        await InAppWebViewInspector.stopElementPicker(clearHighlight: true);
        expect(InAppWebViewInspector.isElementPickerActive, isFalse);
        expect(
          controller.handlers
              .containsKey(InAppWebViewInspectorElementService.jsHandlerName),
          isFalse,
        );
      },
    );

    test('all 8 localization presets define Element Inspector strings', () {
      for (final loc
          in InAppWebViewInspectorLocalizations.supportedPresets.values) {
        expect(loc.tabElements, isNotEmpty);
        expect(loc.inspectElementTooltip, isNotEmpty);
        expect(loc.pickElement, isNotEmpty);
        expect(loc.pickElementBannerText, isNotEmpty);
        expect(loc.boxModelTitle, isNotEmpty);
        expect(loc.attributesTitle, isNotEmpty);
        expect(loc.computedStylesTitle, isNotEmpty);
        expect(loc.useInConsoleLabel, contains(r'$0'));
      }
    });
  });

  group('Element Inspector Widget & Pick Banner UI', () {
    testWidgets(
      'switches floating widget to Pick Banner, restores to Elements tab on selection, and supports style filtering & Console \$0 shortcut',
      (tester) async {
        InAppWebViewInspector.initializeDevelopment();
        final controller = _ElementPickerController();
        controller.registerInspector(id: 'main', url: 'https://flutter.dev');
        InAppWebViewInspector.instance.showInspector();

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [InAppWebViewInspectorWidget()],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Tap Inspect button in floating inspector header
        await tester.tap(find.byIcon(Icons.ads_click).first);
        await tester.pumpAndSettle();

        // Floating window collapses into the compact top Pick Banner
        expect(find.byType(InAppWebViewInspectorPickBanner), findsOneWidget);
        expect(find.text('Cancel'), findsOneWidget);

        // Simulate element selection callback from WebView JS
        controller.handlers[InAppWebViewInspectorElementService.jsHandlerName]!
            .call([_sampleElementPayload()]);
        await tester.pumpAndSettle();

        // Banner disappears, floating panel restores directly on Elements tab
        expect(find.byType(InAppWebViewInspectorPickBanner), findsNothing);
        expect(find.byType(InAppWebViewInspectorElementsTab), findsOneWidget);
        expect(find.text('button#buy-btn.btn.btn-primary'), findsOneWidget);
        expect(find.text('Hide'), findsOneWidget);
        expect(find.text('Duplicate'), findsOneWidget);
        expect(find.text('Delete'), findsOneWidget);

        final elementsScrollable = find.descendant(
          of: find.byType(InAppWebViewInspectorElementsTab),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          find.text('Box Model'),
          120,
          scrollable: elementsScrollable,
        );
        expect(find.text('Box Model'), findsOneWidget);
        expect(find.text('140 × 42'), findsAtLeastNWidgets(1));

        // Scroll down to Computed Styles and filter
        final styleFilterField = find.widgetWithText(
          TextField,
          'Filter styles...',
        );
        await tester.scrollUntilVisible(
          styleFilterField,
          150,
          scrollable: elementsScrollable,
        );
        await tester.enterText(styleFilterField, 'background');
        await tester.pumpAndSettle();
        expect(find.text('rgb(37, 99, 235)'), findsOneWidget);
        expect(find.text('inline-block'), findsNothing);

        // Tap $0 shortcut -> switches to Console tab with $0 pre-filled
        await tester.tap(find.text(r'$0'));
        await tester.pumpAndSettle();
        expect(find.byType(InAppWebViewInspectorElementsTab), findsNothing);
        expect(find.text('Execute'), findsOneWidget);
        expect(find.text(r'$0'), findsOneWidget);
      },
    );

    test(
      'supports Hide/Show, Delete+Undo, Duplicate, Text, Attribute, Style, and Child HTML mutations',
      () async {
        InAppWebViewInspector.initializeDevelopment();
        final controller = _ElementPickerController();
        controller.registerInspector(id: 'main', url: 'https://flutter.dev');

        await InAppWebViewInspector.startElementPicker();
        controller.handlers[InAppWebViewInspectorElementService.jsHandlerName]!
            .call([_sampleElementPayload()]);

        // Hide toggle
        final hiddenPayload = _sampleElementPayload()..['isHidden'] = true;
        controller.nextRelativeResultJson = jsonEncode(hiddenPayload);
        final hidden = await InAppWebViewInspector.instance
            .toggleSelectedElementVisibility();
        expect(hidden?.isHidden, isTrue);
        expect(controller.evaluatedScripts.last,
            contains("setProperty('display', 'none'"));

        // Delete -> returns parent with canUndoDelete=true
        final deletedParentPayload = _sampleElementPayload(
          tagName: 'div',
          id: 'action-row',
          classes: ['action-row'],
        )..['canUndoDelete'] = true;
        controller.nextRelativeResultJson = jsonEncode(deletedParentPayload);
        final afterDelete =
            await InAppWebViewInspector.instance.deleteSelectedElement();
        expect(afterDelete?.canUndoDelete, isTrue);
        expect(controller.evaluatedScripts.last,
            contains('__inappwebviewInspectorLastRemoved'));

        // Undo delete -> restores button
        controller.nextRelativeResultJson = jsonEncode(_sampleElementPayload());
        final restored =
            await InAppWebViewInspector.instance.undoElementDelete();
        expect(restored?.id, equals('buy-btn'));
        expect(controller.evaluatedScripts.last, contains('insertBefore'));

        // Duplicate
        final dupPayload = _sampleElementPayload(id: '');
        controller.nextRelativeResultJson = jsonEncode(dupPayload);
        final dup =
            await InAppWebViewInspector.instance.duplicateSelectedElement();
        expect(dup?.id, isNull);
        expect(controller.evaluatedScripts.last, contains('cloneNode(true)'));

        // Set text
        final textPayload = _sampleElementPayload()
          ..['textPreview'] = 'Updated Label';
        controller.nextRelativeResultJson = jsonEncode(textPayload);
        final updatedText = await InAppWebViewInspector.instance
            .setSelectedElementText('Updated Label');
        expect(updatedText?.textPreview, equals('Updated Label'));
        expect(controller.evaluatedScripts.last, contains('el.textContent ='));

        // Set & remove attribute
        controller.nextRelativeResultJson = jsonEncode(_sampleElementPayload());
        await InAppWebViewInspector.instance
            .setSelectedElementAttribute('data-qa', 'pass');
        expect(controller.evaluatedScripts.last,
            contains('el.setAttribute("data-qa", "pass")'));
        await InAppWebViewInspector.instance
            .removeSelectedElementAttribute('data-qa');
        expect(controller.evaluatedScripts.last,
            contains('el.removeAttribute("data-qa")'));

        // Set inline style & insert child HTML
        await InAppWebViewInspector.instance
            .setSelectedElementStyle('color', 'red');
        expect(controller.evaluatedScripts.last,
            contains('el.style.setProperty("color", "red")'));
        await InAppWebViewInspector.instance
            .insertChildHtmlIntoSelectedElement('<span>hi</span>');
        expect(controller.evaluatedScripts.last,
            contains('insertAdjacentHTML("beforeend"'));
      },
    );
  });
}

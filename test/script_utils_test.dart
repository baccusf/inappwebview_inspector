import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:inappwebview_inspector/inappwebview_inspector.dart';

void main() {
  group('InAppWebViewInspectorScriptUtils', () {
    test('normalizeUnicodeQuotes converts all Unicode smart quotes to ASCII',
        () {
      const input = 'console.log(\u201CHello\u201D, \u2018World\u2019);';
      final normalized =
          InAppWebViewInspectorScriptUtils.normalizeUnicodeQuotes(input);

      expect(normalized, 'console.log("Hello", \'World\');');
    });

    test('normalizeUnicodeQuotes preserves regular ASCII quotes', () {
      const input = 'const a = "hello"; const b = \'world\';';
      final normalized =
          InAppWebViewInspectorScriptUtils.normalizeUnicodeQuotes(input);

      expect(normalized, input);
    });

    test('encodeScriptAsBase64Wrapper preserves UTF-8 characters cleanly', () {
      const script = 'console.log("안녕하세요 🚀 こんにちは");';
      final wrapped =
          InAppWebViewInspectorScriptUtils.encodeScriptAsBase64Wrapper(script);

      final expectedBase64 = base64Encode(utf8.encode(script));
      expect(wrapped, contains(expectedBase64));
      expect(wrapped, contains("new TextDecoder('utf-8')"));
    });

    test(
        'wrapScriptForSafeSerialization supports multi-statement scripts and circular guard',
        () {
      const multiStatement = '''
        const title = document.title;
        console.log("🚀", title);
        "done";
      ''';
      final wrapped =
          InAppWebViewInspectorScriptUtils.wrapScriptForSafeSerialization(
              multiStatement);

      expect(wrapped, isNot(contains('const result = const title')));
      expect(wrapped, contains('(0, eval)'));
      expect(wrapped, contains('WeakSet'));
      expect(wrapped, contains("'[Circular]'"));
    });

    test(
        'wrapScriptForSafeSerialization handles querySelector with trailing semicolon',
        () {
      final wrapped =
          InAppWebViewInspectorScriptUtils.wrapScriptForSafeSerialization(
              'document.querySelector("h1");');

      expect(
          wrapped, contains('const element = document.querySelector("h1");'));
      expect(wrapped, contains("type: 'DOM_ELEMENT'"));
    });

    test(
        'wrapScriptForSafeSerialization handles querySelectorAll with trailing semicolon',
        () {
      final wrapped =
          InAppWebViewInspectorScriptUtils.wrapScriptForSafeSerialization(
              'document.querySelectorAll("p");');

      expect(wrapped,
          contains('const nodeList = document.querySelectorAll("p");'));
      expect(wrapped, contains('Array.from(nodeList)'));
    });

    test('wrapScriptForSafeSerialization handles classList expression', () {
      final wrapped =
          InAppWebViewInspectorScriptUtils.wrapScriptForSafeSerialization(
              'document.body.classList;');

      expect(wrapped, contains('const classList = document.body.classList;'));
      expect(wrapped, contains('Array.from(classList)'));
    });
  });
}

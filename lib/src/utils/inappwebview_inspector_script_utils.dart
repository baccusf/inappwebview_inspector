import 'dart:convert';

/// JavaScript execution utilities for handling different result types
class InAppWebViewInspectorScriptUtils {
  // Disable constructor
  const InAppWebViewInspectorScriptUtils._();

  /// Normalize Unicode smart quotes to standard ASCII quotes.
  static String normalizeUnicodeQuotes(String script) {
    return script
        .replaceAll('\u201C', '"') // left double quotation mark (“)
        .replaceAll('\u201D', '"') // right double quotation mark (”)
        .replaceAll('\u2018', "'") // left single quotation mark (‘)
        .replaceAll('\u2019', "'"); // right single quotation mark (’)
  }

  /// Wrap a script in UTF-8 safe Base64 decoding and evaluation.
  static String encodeScriptAsBase64Wrapper(String script) {
    final scriptBytes = utf8.encode(script);
    final base64Script = base64Encode(scriptBytes);

    return '''
      (function() {
        try {
          const __binary = atob("$base64Script");
          const __bytes = new Uint8Array(__binary.length);
          for (let i = 0; i < __binary.length; i++) {
            __bytes[i] = __binary.charCodeAt(i);
          }
          const __decoded = typeof TextDecoder !== 'undefined'
              ? new TextDecoder('utf-8').decode(__bytes)
              : decodeURIComponent(escape(__binary));
          return eval(__decoded);
        } catch (e) {
          console.error('Script error:', e && e.message ? e.message : String(e));
          throw e;
        }
      })();
    ''';
  }

  /// Common unsupported types and their detection patterns
  static const Map<String, String> unsupportedTypePatterns = {
    'NodeList': 'querySelectorAll',
    'HTMLElement': 'querySelector|getElementById|getElementsBy',
    'HTMLCollection': 'getElementsBy|children',
    'DOMTokenList': 'classList',
    'CSSStyleDeclaration': 'style',
    'Function': 'function',
    'Promise': 'Promise|async|await',
  };

  /// Suggestions for common unsupported operations
  static const Map<String, List<String>> typeSuggestions = {
    'NodeList': [
      'Use Array.from(document.querySelectorAll("selector")).length to get count',
      'Use Array.from(document.querySelectorAll("selector")).map(el => el.textContent) to get text contents',
      'Use Array.from(document.querySelectorAll("selector")).map(el => ({tagName: el.tagName, textContent: el.textContent})) to get element info',
    ],
    'HTMLElement': [
      'Use element.textContent to get text content',
      'Use element.tagName to get tag name',
      'Use element.className to get CSS classes',
      'Use {tagName: element.tagName, textContent: element.textContent, className: element.className} to get element info',
    ],
    'HTMLCollection': [
      'Use Array.from(collection).length to get count',
      'Use Array.from(collection).map(el => el.textContent) to get text contents',
    ],
    'DOMTokenList': [
      'Use Array.from(element.classList) to get class names as array',
      'Use element.className to get classes as string',
    ],
    'CSSStyleDeclaration': [
      'Use getComputedStyle(element).propertyName to get specific style property',
      'Use element.style.cssText to get inline styles as text',
    ],
    'Function': [
      'Functions cannot be returned. Execute the function and return its result instead',
      'Use function.toString() to get function source code as string',
    ],
    'Promise': [
      'Use await or .then() to resolve Promise before returning',
      'Promises cannot be directly returned to Flutter',
    ],
  };

  /// Detect potential unsupported type from script content
  static String? detectUnsupportedType(String script) {
    final scriptLower = script.toLowerCase();

    for (final entry in unsupportedTypePatterns.entries) {
      final type = entry.key;
      final pattern = entry.value;

      if (RegExp(pattern, caseSensitive: false).hasMatch(scriptLower)) {
        return type;
      }
    }

    return null;
  }

  /// Get suggestions for handling unsupported type
  static List<String> getSuggestions(String? unsupportedType) {
    if (unsupportedType == null) {
      return [];
    }
    return typeSuggestions[unsupportedType] ?? [];
  }

  /// Create enhanced error message with suggestions
  static String createEnhancedErrorMessage(
      String originalError, String script) {
    final unsupportedType = detectUnsupportedType(script);
    final suggestions = getSuggestions(unsupportedType);

    final buffer = StringBuffer();
    buffer.writeln('❌ JavaScript Execution Error');
    buffer.writeln('Original: $originalError');

    if (unsupportedType != null) {
      buffer.writeln(
          '\n💡 Detected Issue: $unsupportedType cannot be serialized to Flutter');
      buffer.writeln('\n🔧 Try these alternatives:');
      for (int i = 0; i < suggestions.length; i++) {
        buffer.writeln('${i + 1}. ${suggestions[i]}');
      }
    } else if (originalError.contains('unsupported type')) {
      buffer.writeln(
          '\n💡 This happens when JavaScript returns objects that cannot be converted to Flutter types');
      buffer.writeln('\n🔧 General solutions:');
      buffer.writeln('1. Convert objects to JSON: JSON.stringify(yourObject)');
      buffer.writeln(
          '2. Extract specific properties: {prop1: obj.prop1, prop2: obj.prop2}');
      buffer.writeln(
          '3. Convert to primitive types: obj.toString() or obj.valueOf()');
    }

    return buffer.toString();
  }

  /// Wrap script to handle common unsupported types, multi-statement scripts,
  /// and circular references safely.
  static String wrapScriptForSafeSerialization(String script) {
    final trimmedScript = script.trim();

    // If script looks like it returns a NodeList, auto-convert to array of info objects
    if (RegExp(r'^document\.querySelectorAll\s*\([^)]+\)\s*;?$')
        .hasMatch(trimmedScript)) {
      final expr = trimmedScript.replaceFirst(RegExp(r';\s*$'), '');
      return '''
        (function() {
          try {
            const nodeList = $expr;
            return Array.from(nodeList).map(el => ({
              tagName: el.tagName,
              textContent: el.textContent?.trim() || '',
              className: typeof el.className === 'string' ? el.className : '',
              id: el.id || '',
              outerHTML: el.outerHTML?.substring(0, 200) || ''
            }));
          } catch (e) {
            return { error: e && e.message ? e.message : String(e), type: 'EXECUTION_ERROR' };
          }
        })()
      ''';
    }

    // If script looks like it returns a single HTMLElement
    if (RegExp(
            r'^(?:document\.querySelector\s*\([^)]+\)|document\.getElementById\s*\([^)]+\))\s*;?$')
        .hasMatch(trimmedScript)) {
      final expr = trimmedScript.replaceFirst(RegExp(r';\s*$'), '');
      return '''
        (function() {
          try {
            const element = $expr;
            if (!element) {
              return null;
            }
            return {
              type: 'DOM_ELEMENT',
              tagName: element.tagName,
              textContent: element.textContent?.trim() || '',
              className: typeof element.className === 'string' ? element.className : '',
              id: element.id || '',
              outerHTML: element.outerHTML?.substring(0, 200) || ''
            };
          } catch (e) {
            return { error: e && e.message ? e.message : String(e), type: 'EXECUTION_ERROR' };
          }
        })()
      ''';
    }

    // If script looks like it accesses classList as a single expression
    if (RegExp(r'^[A-Za-z0-9_$.()"\x27\[\]]+\.classList\s*;?$')
        .hasMatch(trimmedScript)) {
      final expr = trimmedScript.replaceFirst(RegExp(r';\s*$'), '');
      return '''
        (function() {
          try {
            const classList = $expr;
            return Array.from(classList);
          } catch (e) {
            return { error: e && e.message ? e.message : String(e), type: 'EXECUTION_ERROR' };
          }
        })()
      ''';
    }

    // Encode user script safely as a JS string literal (escaping line/paragraph separators)
    final encodedScript = jsonEncode(trimmedScript)
        .replaceAll('\u2028', r'\u2028')
        .replaceAll('\u2029', r'\u2029');

    // Support expressions, object literals, multi-statement scripts, and circular objects
    return '''
      (function() {
        const __serialize = function(value, seen) {
          if (value === undefined) {
            return '(undefined)';
          }
          if (value === null) {
            return null;
          }
          const valueType = typeof value;
          if (valueType === 'bigint') {
            return value.toString() + 'n';
          }
          if (valueType === 'symbol') {
            return value.toString();
          }
          if (valueType === 'function') {
            return {
              type: 'FUNCTION',
              name: value.name || 'anonymous',
              source: value.toString().substring(0, 100) + '...'
            };
          }
          if (valueType !== 'object') {
            return value;
          }
          if ((typeof Node !== 'undefined' && value instanceof Node) || value.nodeType) {
            return {
              type: 'DOM_ELEMENT',
              tagName: value.tagName || value.nodeName || 'unknown',
              textContent: (value.textContent || '').trim(),
              className: typeof value.className === 'string' ? value.className : '',
              id: value.id || ''
            };
          }
          if ((typeof NodeList !== 'undefined' && value instanceof NodeList) ||
              (typeof HTMLCollection !== 'undefined' && value instanceof HTMLCollection)) {
            return {
              type: 'NODE_COLLECTION',
              length: value.length,
              items: Array.from(value).slice(0, 5).map(function(el) {
                return {
                  tagName: el.tagName || el.nodeName || 'unknown',
                  textContent: (el.textContent || '').trim(),
                  className: typeof el.className === 'string' ? el.className : '',
                  id: el.id || ''
                };
              })
            };
          }
          if (typeof DOMTokenList !== 'undefined' && value instanceof DOMTokenList) {
            return Array.from(value);
          }
          if (typeof CSSStyleDeclaration !== 'undefined' && value instanceof CSSStyleDeclaration) {
            return value.cssText || '';
          }
          if (value instanceof Error) {
            return {
              type: 'EXECUTION_ERROR',
              error: value.message || String(value)
            };
          }
          seen = seen || new WeakSet();
          if (seen.has(value)) {
            return '[Circular]';
          }
          seen.add(value);
          try {
            if (Array.isArray(value)) {
              return value.map(function(item) { return __serialize(item, seen); });
            }
            const out = {};
            const keys = Object.keys(value);
            const limit = Math.min(keys.length, 50);
            for (let i = 0; i < limit; i++) {
              const k = keys[i];
              try {
                out[k] = __serialize(value[k], seen);
              } catch (_) {
                out[k] = '[Unreadable]';
              }
            }
            if (keys.length > 50) {
              out['...'] = '(' + (keys.length - 50) + ' more keys)';
            }
            return out;
          } catch (_) {
            return String(value);
          }
        };

        try {
          const __source = $encodedScript;
          let __result;
          try {
            __result = (0, eval)('(' + __source + '\\n)');
          } catch (__exprErr) {
            if (__exprErr instanceof SyntaxError) {
              try {
                __result = (0, eval)(__source);
              } catch (__stmtErr) {
                if (__stmtErr instanceof SyntaxError && /\\breturn\\b/.test(__source)) {
                  __result = (new Function(__source))();
                } else {
                  throw __stmtErr;
                }
              }
            } else {
              throw __exprErr;
            }
          }
          return __serialize(__result);
        } catch (e) {
          return {
            error: e && e.message ? e.message : String(e),
            type: 'EXECUTION_ERROR'
          };
        }
      })()
    ''';
  }

  /// Check if a script is likely to cause serialization issues
  static bool mightCauseSerializationIssue(String script) {
    final unsupportedType = detectUnsupportedType(script);
    return unsupportedType != null;
  }

  /// Get a user-friendly warning message for potentially problematic scripts
  static String? getWarningMessage(String script) {
    final unsupportedType = detectUnsupportedType(script);

    if (unsupportedType != null) {
      return '⚠️ This script might return $unsupportedType which cannot be directly shown. Consider using one of the suggested alternatives.';
    }

    return null;
  }
}

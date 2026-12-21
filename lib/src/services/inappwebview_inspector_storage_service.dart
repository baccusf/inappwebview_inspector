import 'dart:convert';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

/// Storage backend inspected by [InAppWebViewInspectorStorageService].
enum InAppWebViewInspectorStorageType {
  localStorage,
  sessionStorage,
  cookies;

  /// Human-readable display label for DevTools tabs.
  String get label {
    switch (this) {
      case InAppWebViewInspectorStorageType.localStorage:
        return 'localStorage';
      case InAppWebViewInspectorStorageType.sessionStorage:
        return 'sessionStorage';
      case InAppWebViewInspectorStorageType.cookies:
        return 'Cookies';
    }
  }
}

/// Key-value storage entry returned by [InAppWebViewInspectorStorageService].
class InAppWebViewInspectorStorageEntry {
  final String key;
  final String value;

  const InAppWebViewInspectorStorageEntry({
    required this.key,
    required this.value,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is InAppWebViewInspectorStorageEntry &&
        other.key == key &&
        other.value == value;
  }

  @override
  int get hashCode => Object.hash(key, value);
}

/// Result wrapper returned when reading storage entries from a WebView.
class InAppWebViewInspectorStorageResult {
  final List<InAppWebViewInspectorStorageEntry> entries;
  final String? error;

  const InAppWebViewInspectorStorageResult({
    this.entries = const [],
    this.error,
  });

  bool get hasError => error != null;
}

/// Reads and mutates `localStorage`, `sessionStorage`, and `document.cookie`
/// inside an [InAppWebViewController] via safe JSON-encoded JavaScript evaluation.
class InAppWebViewInspectorStorageService {
  const InAppWebViewInspectorStorageService._();

  static String _webStorageObjectName(InAppWebViewInspectorStorageType type) {
    return type == InAppWebViewInspectorStorageType.localStorage
        ? 'localStorage'
        : 'sessionStorage';
  }

  /// Fetches all entries for the given [type] from [controller].
  static Future<InAppWebViewInspectorStorageResult> fetchEntries(
    InAppWebViewController controller,
    InAppWebViewInspectorStorageType type,
  ) async {
    final script = type == InAppWebViewInspectorStorageType.cookies
        ? _fetchCookiesScript
        : _buildFetchWebStorageScript(_webStorageObjectName(type));

    try {
      final rawResult = await controller.evaluateJavascript(source: script);
      final decoded = _decodePayload(rawResult);
      if (decoded == null) {
        return const InAppWebViewInspectorStorageResult(entries: []);
      }

      final isOk = decoded['ok'] == true;
      if (!isOk) {
        return InAppWebViewInspectorStorageResult(
          error: decoded['error']?.toString() ?? 'Unknown storage error',
        );
      }

      final rawItems = decoded['items'];
      if (rawItems is! List) {
        return const InAppWebViewInspectorStorageResult(entries: []);
      }

      final entries = <InAppWebViewInspectorStorageEntry>[];
      for (final item in rawItems) {
        if (item is Map) {
          entries.add(
            InAppWebViewInspectorStorageEntry(
              key: item['key']?.toString() ?? '',
              value: item['value']?.toString() ?? '',
            ),
          );
        }
      }

      return InAppWebViewInspectorStorageResult(entries: entries);
    } catch (e) {
      return InAppWebViewInspectorStorageResult(error: e.toString());
    }
  }

  /// Creates or updates [key] with [value] in the specified storage [type].
  /// Returns `null` on success, or an error message if evaluation failed.
  static Future<String?> setEntry(
    InAppWebViewController controller,
    InAppWebViewInspectorStorageType type,
    String key,
    String value,
  ) async {
    final encodedKey = jsonEncode(key);
    final encodedValue = jsonEncode(value);

    final String script;
    if (type == InAppWebViewInspectorStorageType.cookies) {
      script = '''
(function() {
  try {
    var k = $encodedKey;
    var v = $encodedValue;
    document.cookie = encodeURIComponent(k) + '=' + encodeURIComponent(v) + '; path=/';
    return JSON.stringify({ ok: true });
  } catch (e) {
    return JSON.stringify({ ok: false, error: String(e) });
  }
})()
''';
    } else {
      final target = _webStorageObjectName(type);
      script = '''
(function() {
  try {
    window.$target.setItem($encodedKey, $encodedValue);
    return JSON.stringify({ ok: true });
  } catch (e) {
    return JSON.stringify({ ok: false, error: String(e) });
  }
})()
''';
    }

    return _evaluateMutation(controller, script);
  }

  /// Removes [key] from the specified storage [type].
  /// Returns `null` on success, or an error message on failure.
  static Future<String?> removeEntry(
    InAppWebViewController controller,
    InAppWebViewInspectorStorageType type,
    String key,
  ) async {
    final encodedKey = jsonEncode(key);

    final String script;
    if (type == InAppWebViewInspectorStorageType.cookies) {
      script = '''
(function() {
  try {
    var k = encodeURIComponent($encodedKey);
    document.cookie = k + '=; expires=Thu, 01 Jan 1970 00:00:00 GMT; path=/';
    document.cookie = k + '=; expires=Thu, 01 Jan 1970 00:00:00 GMT';
    return JSON.stringify({ ok: true });
  } catch (e) {
    return JSON.stringify({ ok: false, error: String(e) });
  }
})()
''';
    } else {
      final target = _webStorageObjectName(type);
      script = '''
(function() {
  try {
    window.$target.removeItem($encodedKey);
    return JSON.stringify({ ok: true });
  } catch (e) {
    return JSON.stringify({ ok: false, error: String(e) });
  }
})()
''';
    }

    return _evaluateMutation(controller, script);
  }

  /// Clears all entries in the specified storage [type].
  /// Returns `null` on success, or an error message on failure.
  static Future<String?> clearAll(
    InAppWebViewController controller,
    InAppWebViewInspectorStorageType type,
  ) async {
    final String script;
    if (type == InAppWebViewInspectorStorageType.cookies) {
      script = '''
(function() {
  try {
    var raw = document.cookie || '';
    if (raw.trim().length > 0) {
      var parts = raw.split(';');
      for (var i = 0; i < parts.length; i++) {
        var part = parts[i].trim();
        if (!part) continue;
        var eq = part.indexOf('=');
        var name = eq >= 0 ? part.substring(0, eq).trim() : part;
        document.cookie = name + '=; expires=Thu, 01 Jan 1970 00:00:00 GMT; path=/';
        document.cookie = name + '=; expires=Thu, 01 Jan 1970 00:00:00 GMT';
      }
    }
    return JSON.stringify({ ok: true });
  } catch (e) {
    return JSON.stringify({ ok: false, error: String(e) });
  }
})()
''';
    } else {
      final target = _webStorageObjectName(type);
      script = '''
(function() {
  try {
    window.$target.clear();
    return JSON.stringify({ ok: true });
  } catch (e) {
    return JSON.stringify({ ok: false, error: String(e) });
  }
})()
''';
    }

    return _evaluateMutation(controller, script);
  }

  static Future<String?> _evaluateMutation(
    InAppWebViewController controller,
    String script,
  ) async {
    try {
      final rawResult = await controller.evaluateJavascript(source: script);
      final decoded = _decodePayload(rawResult);
      if (decoded == null) {
        return null;
      }
      if (decoded['ok'] == true) {
        return null;
      }
      return decoded['error']?.toString() ?? 'Operation failed';
    } catch (e) {
      return e.toString();
    }
  }

  static Map<String, dynamic>? _decodePayload(dynamic rawResult) {
    if (rawResult == null) {
      return null;
    }
    if (rawResult is Map) {
      return rawResult.map((k, v) => MapEntry(k.toString(), v));
    }
    if (rawResult is String) {
      final trimmed = rawResult.trim();
      if (trimmed.isEmpty) {
        return null;
      }
      final parsed = jsonDecode(trimmed);
      if (parsed is Map) {
        return parsed.map((k, v) => MapEntry(k.toString(), v));
      }
    }
    return null;
  }

  static String _buildFetchWebStorageScript(String target) {
    return '''
(function() {
  try {
    var s = window.$target;
    var items = [];
    for (var i = 0; i < s.length; i++) {
      var k = s.key(i);
      items.push({ key: k, value: s.getItem(k) });
    }
    items.sort(function(a, b) { return a.key.localeCompare(b.key); });
    return JSON.stringify({ ok: true, items: items });
  } catch (e) {
    return JSON.stringify({ ok: false, error: String(e) });
  }
})()
''';
  }

  static const String _fetchCookiesScript = '''
(function() {
  try {
    var raw = document.cookie || '';
    var items = [];
    if (raw.trim().length > 0) {
      var parts = raw.split(';');
      for (var i = 0; i < parts.length; i++) {
        var part = parts[i].trim();
        if (!part) continue;
        var eq = part.indexOf('=');
        var key = eq >= 0 ? part.substring(0, eq).trim() : part;
        var value = eq >= 0 ? part.substring(eq + 1).trim() : '';
        try { key = decodeURIComponent(key); } catch (_) {}
        try { value = decodeURIComponent(value); } catch (_) {}
        items.push({ key: key, value: value });
      }
    }
    items.sort(function(a, b) { return a.key.localeCompare(b.key); });
    return JSON.stringify({ ok: true, items: items });
  } catch (e) {
    return JSON.stringify({ ok: false, error: String(e) });
  }
})()
''';
}

import 'dart:convert';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

/// Snapshot of page and browser environment metadata for the active WebView.
class InAppWebViewInspectorPageInfo {
  final String title;
  final String url;
  final String readyState;
  final int viewportWidth;
  final int viewportHeight;
  final double devicePixelRatio;
  final int domNodeCount;
  final String userAgent;
  final int? loadTimeMs;
  final String? error;

  const InAppWebViewInspectorPageInfo({
    this.title = '',
    this.url = '',
    this.readyState = '',
    this.viewportWidth = 0,
    this.viewportHeight = 0,
    this.devicePixelRatio = 1.0,
    this.domNodeCount = 0,
    this.userAgent = '',
    this.loadTimeMs,
    this.error,
  });

  bool get hasError => error != null;

  /// Formats viewport dimensions and DPR as `390 × 844 @ 3.0x`.
  String get formattedViewport {
    if (viewportWidth <= 0 && viewportHeight <= 0) {
      return '—';
    }
    return '$viewportWidth × $viewportHeight @ ${devicePixelRatio.toStringAsFixed(1)}x';
  }

  /// Formats load timing as `245 ms` or `—` if unavailable.
  String get formattedLoadTime {
    if (loadTimeMs == null || loadTimeMs! < 0) {
      return '—';
    }
    return '$loadTimeMs ms';
  }
}

/// Fetches live page & environment metadata and normalizes navigation URLs.
class InAppWebViewInspectorPageInfoService {
  const InAppWebViewInspectorPageInfoService._();

  /// Normalizes user-entered URLs by prepending `https://` when no scheme is
  /// specified (e.g., `flutter.dev` -> `https://flutter.dev`).
  static String normalizeUrl(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      return '';
    }
    final lower = trimmed.toLowerCase();
    if (lower.contains('://') ||
        lower.startsWith('about:') ||
        lower.startsWith('data:') ||
        lower.startsWith('javascript:')) {
      return trimmed;
    }
    return 'https://$trimmed';
  }

  /// Evaluates a lightweight read-only JavaScript snippet to inspect page
  /// metadata and browser environment details.
  static Future<InAppWebViewInspectorPageInfo> fetchPageInfo(
    InAppWebViewController controller,
  ) async {
    try {
      final rawResult = await controller.evaluateJavascript(
        source: _fetchPageInfoScript,
      );
      final map = _decodePayload(rawResult);
      if (map == null) {
        return const InAppWebViewInspectorPageInfo();
      }
      if (map['error'] != null) {
        return InAppWebViewInspectorPageInfo(
          error: map['error'].toString(),
        );
      }

      return InAppWebViewInspectorPageInfo(
        title: map['title']?.toString() ?? '',
        url: map['url']?.toString() ?? '',
        readyState: map['readyState']?.toString() ?? '',
        viewportWidth: _asInt(map['viewportWidth']) ?? 0,
        viewportHeight: _asInt(map['viewportHeight']) ?? 0,
        devicePixelRatio: _asDouble(map['devicePixelRatio']) ?? 1.0,
        domNodeCount: _asInt(map['domNodeCount']) ?? 0,
        userAgent: map['userAgent']?.toString() ?? '',
        loadTimeMs: _asInt(map['loadTimeMs']),
      );
    } catch (e) {
      return InAppWebViewInspectorPageInfo(error: e.toString());
    }
  }

  static int? _asInt(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.round();
    }
    if (value is String) {
      return int.tryParse(value);
    }
    return null;
  }

  static double? _asDouble(dynamic value) {
    if (value is double) {
      return value;
    }
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value);
    }
    return null;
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

  static const String _fetchPageInfoScript = '''
(function() {
  try {
    var navEntries = (window.performance && performance.getEntriesByType)
      ? performance.getEntriesByType('navigation') : [];
    var loadMs = null;
    if (navEntries && navEntries.length > 0 && navEntries[0].loadEventEnd > 0) {
      loadMs = Math.round(navEntries[0].loadEventEnd - navEntries[0].startTime);
    } else if (window.performance && performance.timing &&
        performance.timing.loadEventEnd > 0 &&
        performance.timing.navigationStart > 0) {
      loadMs = performance.timing.loadEventEnd - performance.timing.navigationStart;
    }
    return JSON.stringify({
      title: document.title || '',
      url: window.location ? (window.location.href || '') : '',
      readyState: document.readyState || '',
      viewportWidth: window.innerWidth || 0,
      viewportHeight: window.innerHeight || 0,
      devicePixelRatio: window.devicePixelRatio || 1,
      domNodeCount: document.getElementsByTagName('*').length,
      userAgent: navigator.userAgent || '',
      loadTimeMs: loadMs
    });
  } catch (e) {
    return JSON.stringify({ error: String(e) });
  }
})()
''';
}

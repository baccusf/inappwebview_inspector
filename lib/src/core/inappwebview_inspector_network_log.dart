/// Captured WebView `fetch` or `XMLHttpRequest` network entry.
class InAppWebViewInspectorNetworkLog {
  final String id;
  final String webViewId;
  final String method;
  final String url;

  /// Transport origin: `'fetch'` or `'xhr'`.
  final String type;

  /// HTTP status code, or `null` if the request failed before receiving a status.
  final int? statusCode;
  final String? statusText;
  final int durationMs;
  final Map<String, String> requestHeaders;
  final String? requestBody;
  final Map<String, String> responseHeaders;
  final String? responseBody;
  final String? error;
  final DateTime timestamp;

  const InAppWebViewInspectorNetworkLog({
    required this.id,
    required this.webViewId,
    required this.method,
    required this.url,
    this.type = 'fetch',
    this.statusCode,
    this.statusText,
    this.durationMs = 0,
    this.requestHeaders = const {},
    this.requestBody,
    this.responseHeaders = const {},
    this.responseBody,
    this.error,
    required this.timestamp,
  });

  /// Returns `true` if the request threw a network error or returned status >= 400.
  bool get isError =>
      error != null || (statusCode != null && statusCode! >= 400);

  /// Returns `true` if the request succeeded with a 2xx HTTP status.
  bool get isSuccess =>
      error == null &&
      statusCode != null &&
      statusCode! >= 200 &&
      statusCode! < 300;

  /// Returns `true` when [durationMs] meets or exceeds [threshold].
  bool isSlow(Duration threshold) => durationMs >= threshold.inMilliseconds;

  /// Compact host + path display string for list rows.
  String get displayUrl {
    try {
      final uri = Uri.parse(url);
      if (uri.host.isEmpty) {
        return url;
      }
      final pathWithQuery =
          uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;
      return '${uri.host}${pathWithQuery.isEmpty ? '/' : pathWithQuery}';
    } catch (_) {
      return url;
    }
  }

  /// Generates a reproducible POSIX shell `curl` command for this request.
  String toCurlCommand() {
    final buffer = StringBuffer('curl');
    final normalizedMethod = method.toUpperCase();
    if (normalizedMethod != 'GET') {
      buffer.write(' -X $normalizedMethod');
    }
    buffer.write(" '${_escapeSingleQuotes(url)}'");

    for (final entry in requestHeaders.entries) {
      final header = '${entry.key}: ${entry.value}';
      buffer.write(" -H '${_escapeSingleQuotes(header)}'");
    }

    if (requestBody != null && requestBody!.isNotEmpty) {
      buffer.write(" --data-raw '${_escapeSingleQuotes(requestBody!)}'");
    }

    return buffer.toString();
  }

  static String _escapeSingleQuotes(String value) {
    return value.replaceAll("'", "'\\''");
  }

  /// Constructs a network log from a JavaScript handler payload map.
  factory InAppWebViewInspectorNetworkLog.fromJsPayload(
    String webViewId,
    Map<String, dynamic> payload,
  ) {
    final timestampMs = _parseInt(payload['timestamp']);
    return InAppWebViewInspectorNetworkLog(
      id: payload['id']?.toString() ??
          '${DateTime.now().microsecondsSinceEpoch}',
      webViewId: webViewId,
      method: (payload['method']?.toString() ?? 'GET').toUpperCase(),
      url: payload['url']?.toString() ?? '',
      type: payload['type']?.toString() ?? 'fetch',
      statusCode: _parseInt(payload['status']),
      statusText: _nonEmptyOrNull(payload['statusText']),
      durationMs: _parseInt(payload['durationMs']) ?? 0,
      requestHeaders: _parseHeaders(payload['requestHeaders']),
      requestBody: _nonEmptyOrNull(payload['requestBody']),
      responseHeaders: _parseHeaders(payload['responseHeaders']),
      responseBody: _nonEmptyOrNull(payload['responseBody']),
      error: _nonEmptyOrNull(payload['error']),
      timestamp: timestampMs != null
          ? DateTime.fromMillisecondsSinceEpoch(timestampMs)
          : DateTime.now(),
    );
  }

  static int? _parseInt(dynamic value) {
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

  static String? _nonEmptyOrNull(dynamic value) {
    if (value == null) {
      return null;
    }
    final text = value.toString();
    return text.isEmpty ? null : text;
  }

  static Map<String, String> _parseHeaders(dynamic raw) {
    if (raw is! Map) {
      return const {};
    }
    final result = <String, String>{};
    raw.forEach((key, value) {
      if (key != null && value != null) {
        result[key.toString()] = value.toString();
      }
    });
    return Map<String, String>.unmodifiable(result);
  }
}

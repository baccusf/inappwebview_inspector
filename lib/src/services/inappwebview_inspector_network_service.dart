import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import '../core/inappwebview_inspector_network_log.dart';

/// Opt-in JavaScript network interceptor for capturing WebView `fetch` and
/// `XMLHttpRequest` traffic via `addJavaScriptHandler` and a document-start
/// [UserScript].
///
/// The injected hook is idempotent (`window.__inappwebviewInspectorNetHooked`),
/// supports pause/restore via [uninstallHook], and is only installed when
/// explicitly enabled by config or user action.
class InAppWebViewInspectorNetworkService {
  const InAppWebViewInspectorNetworkService._();

  /// JavaScript handler name registered on hooked [InAppWebViewController]s.
  static const String jsHandlerName = '__inappwebviewInspectorNetwork';

  /// UserScript group name used to inject the hook at document start on future
  /// navigations and cleanly remove it on [uninstallHook].
  static const String userScriptGroupName = '__inappwebviewInspectorNetwork';

  /// Default maximum character length kept for captured request/response bodies.
  static const int defaultMaxBodyLength = 8192;

  /// Creates an `AT_DOCUMENT_START` [UserScript] for passing to
  /// `InAppWebView(initialUserScripts: UnmodifiableListView([...]))` so
  /// `fetch`/`XHR` requests fired during the very first page load are buffered
  /// from 0ms before [InAppWebView.onWebViewCreated] registers the handler.
  static UserScript createInitialUserScript({
    int maxBodyLength = defaultMaxBodyLength,
  }) {
    return UserScript(
      groupName: userScriptGroupName,
      source: buildHookScript(maxBodyLength: maxBodyLength),
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
    );
  }

  /// Installs the JavaScript handler, registers a document-start [UserScript]
  /// so subsequent reloads/navigations capture early `fetch`/`XHR` requests,
  /// and injects (or re-enables) the hook into the currently loaded document.
  static Future<bool> installHook({
    required String webViewId,
    required InAppWebViewController controller,
    required void Function(InAppWebViewInspectorNetworkLog log) onLog,
    int maxBodyLength = defaultMaxBodyLength,
  }) async {
    final script = buildHookScript(maxBodyLength: maxBodyLength);
    try {
      controller.addJavaScriptHandler(
        handlerName: jsHandlerName,
        callback: (args) {
          if (args.isEmpty) {
            return null;
          }
          final first = args.first;
          if (first is Map) {
            final normalized = first.map((k, v) => MapEntry(k.toString(), v));
            onLog(
              InAppWebViewInspectorNetworkLog.fromJsPayload(
                webViewId,
                normalized,
              ),
            );
          }
          return null;
        },
      );

      // Register AT_DOCUMENT_START user script so page-load requests on reloads
      // and navigations are captured before page scripts run.
      try {
        await controller.removeUserScriptsByGroupName(
          groupName: userScriptGroupName,
        );
      } catch (_) {
        // Ignore if unsupported by platform or mock controller
      }
      try {
        await controller.addUserScript(
          userScript: UserScript(
            groupName: userScriptGroupName,
            source: script,
            injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
          ),
        );
      } catch (_) {
        // Ignore if unsupported by platform or mock controller
      }

      await controller.evaluateJavascript(source: script);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Disables network capture, restores the original `window.fetch` and
  /// `XMLHttpRequest.prototype` methods when possible, removes the
  /// document-start [UserScript], and removes the JavaScript handler.
  static Future<bool> uninstallHook({
    required InAppWebViewController controller,
  }) async {
    var succeeded = true;
    try {
      await controller.removeUserScriptsByGroupName(
        groupName: userScriptGroupName,
      );
    } catch (_) {
      // Ignore if unsupported by platform or mock controller
    }
    try {
      await controller.evaluateJavascript(source: buildUninstallScript());
    } catch (_) {
      succeeded = false;
    }
    try {
      controller.removeJavaScriptHandler(handlerName: jsHandlerName);
    } catch (_) {
      // Ignore if handler was not registered or controller is detached
    }
    return succeeded;
  }

  /// Builds a JS snippet that disables capture and restores original `fetch`
  /// and `XMLHttpRequest.prototype` methods.
  static String buildUninstallScript() {
    return '''
(function() {
  window.__inappwebviewInspectorNetEnabled = false;
  var orig = window.__inappwebviewInspectorNetOriginals;
  if (orig) {
    try {
      if (orig.fetch && typeof window.fetch === 'function') {
        window.fetch = orig.fetch;
      }
      if (typeof window.XMLHttpRequest === 'function') {
        if (orig.xhrOpen) XMLHttpRequest.prototype.open = orig.xhrOpen;
        if (orig.xhrSetHeader) XMLHttpRequest.prototype.setRequestHeader = orig.xhrSetHeader;
        if (orig.xhrSend) XMLHttpRequest.prototype.send = orig.xhrSend;
      }
    } catch (_) {}
    delete window.__inappwebviewInspectorNetOriginals;
  }
  window.__inappwebviewInspectorNetHooked = false;
  return 'unhooked';
})()
''';
  }

  /// Builds an idempotent JS snippet that wraps `window.fetch` and
  /// `XMLHttpRequest` without altering page behavior.
  static String buildHookScript({int maxBodyLength = defaultMaxBodyLength}) {
    final safeMaxBody = maxBodyLength < 256 ? 256 : maxBodyLength;
    return '''
(function() {
  window.__inappwebviewInspectorNetEnabled = true;
  if (window.__inappwebviewInspectorNetHooked) {
    return 'already_hooked';
  }
  window.__inappwebviewInspectorNetHooked = true;
  var MAX_BODY = $safeMaxBody;
  var HANDLER = '$jsHandlerName';
  var seq = 0;
  var pending = [];
  var originals = {};
  window.__inappwebviewInspectorNetOriginals = originals;

  function nextId() {
    seq += 1;
    return Date.now() + '_' + seq;
  }

  function truncate(val) {
    if (val === null || val === undefined) return null;
    var s;
    if (typeof val === 'string') {
      s = val;
    } else {
      try {
        s = JSON.stringify(val);
      } catch (_) {
        s = String(val);
      }
    }
    if (s.length > MAX_BODY) {
      return s.substring(0, MAX_BODY) + '... [truncated]';
    }
    return s;
  }

  function headersToMap(headers) {
    var map = {};
    if (!headers) return map;
    try {
      if (typeof headers.forEach === 'function') {
        headers.forEach(function(value, key) {
          map[String(key)] = String(value);
        });
      } else if (Array.isArray(headers)) {
        for (var i = 0; i < headers.length; i++) {
          if (headers[i] && headers[i].length >= 2) {
            map[String(headers[i][0])] = String(headers[i][1]);
          }
        }
      } else if (typeof headers === 'object') {
        Object.keys(headers).forEach(function(key) {
          map[String(key)] = String(headers[key]);
        });
      }
    } catch (_) {}
    return map;
  }

  function parseRawHeaders(raw) {
    var map = {};
    if (!raw || typeof raw !== 'string') return map;
    var lines = raw.trim().split(/[\\r\\n]+/);
    for (var i = 0; i < lines.length; i++) {
      var idx = lines[i].indexOf(':');
      if (idx > 0) {
        var key = lines[i].substring(0, idx).trim();
        var val = lines[i].substring(idx + 1).trim();
        map[key] = val;
      }
    }
    return map;
  }

  function flushPending() {
    if (!window.__inappwebviewInspectorNetEnabled) {
      pending.length = 0;
      return;
    }
    if (!window.flutter_inappwebview ||
        typeof window.flutter_inappwebview.callHandler !== 'function') {
      return;
    }
    while (pending.length > 0) {
      var item = pending.shift();
      try {
        window.flutter_inappwebview.callHandler(HANDLER, item);
      } catch (_) {}
    }
  }

  try {
    window.addEventListener('flutterInAppWebViewPlatformReady', flushPending);
  } catch (_) {}

  function emit(payload) {
    if (!window.__inappwebviewInspectorNetEnabled) return;
    try {
      if (window.flutter_inappwebview &&
          typeof window.flutter_inappwebview.callHandler === 'function') {
        flushPending();
        window.flutter_inappwebview.callHandler(HANDLER, payload);
      } else if (pending.length < 100) {
        pending.push(payload);
      }
    } catch (_) {}
  }

  if (typeof window.fetch === 'function') {
    var originalFetch = window.fetch;
    originals.fetch = originalFetch;
    window.fetch = function(input, init) {
      if (!window.__inappwebviewInspectorNetEnabled) {
        return originalFetch.apply(this, arguments);
      }
      var start = Date.now();
      var method = 'GET';
      var url = '';
      var reqHeaders = {};
      var reqBody = null;
      try {
        if (typeof input === 'string') {
          url = input;
        } else if (input && typeof input === 'object') {
          url = input.url || String(input);
          if (input.method) method = String(input.method);
          if (input.headers) reqHeaders = headersToMap(input.headers);
        }
        if (init) {
          if (init.method) method = String(init.method);
          if (init.headers) reqHeaders = headersToMap(init.headers);
          if (init.body !== undefined) reqBody = truncate(init.body);
        }
      } catch (_) {}

      return originalFetch.apply(this, arguments).then(function(response) {
        var duration = Date.now() - start;
        var resHeaders = headersToMap(response.headers);
        var status = response.status;
        var statusText = response.statusText || '';
        try {
          var cloned = response.clone();
          cloned.text().then(function(text) {
            emit({
              id: nextId(),
              type: 'fetch',
              method: method.toUpperCase(),
              url: url,
              status: status,
              statusText: statusText,
              durationMs: duration,
              requestHeaders: reqHeaders,
              requestBody: reqBody,
              responseHeaders: resHeaders,
              responseBody: truncate(text),
              timestamp: start
            });
          }).catch(function() {
            emit({
              id: nextId(),
              type: 'fetch',
              method: method.toUpperCase(),
              url: url,
              status: status,
              statusText: statusText,
              durationMs: duration,
              requestHeaders: reqHeaders,
              requestBody: reqBody,
              responseHeaders: resHeaders,
              timestamp: start
            });
          });
        } catch (_) {
          emit({
            id: nextId(),
            type: 'fetch',
            method: method.toUpperCase(),
            url: url,
            status: status,
            statusText: statusText,
            durationMs: duration,
            requestHeaders: reqHeaders,
            requestBody: reqBody,
            responseHeaders: resHeaders,
            timestamp: start
          });
        }
        return response;
      }).catch(function(err) {
        emit({
          id: nextId(),
          type: 'fetch',
          method: method.toUpperCase(),
          url: url,
          durationMs: Date.now() - start,
          requestHeaders: reqHeaders,
          requestBody: reqBody,
          error: String(err),
          timestamp: start
        });
        throw err;
      });
    };
  }

  if (typeof window.XMLHttpRequest === 'function') {
    var origOpen = XMLHttpRequest.prototype.open;
    var origSetHeader = XMLHttpRequest.prototype.setRequestHeader;
    var origSend = XMLHttpRequest.prototype.send;
    originals.xhrOpen = origOpen;
    originals.xhrSetHeader = origSetHeader;
    originals.xhrSend = origSend;

    XMLHttpRequest.prototype.open = function(method, url) {
      if (window.__inappwebviewInspectorNetEnabled) {
        this.__inspNet = {
          method: String(method || 'GET').toUpperCase(),
          url: String(url || ''),
          requestHeaders: {},
          requestBody: null,
          start: 0,
          reported: false
        };
      }
      return origOpen.apply(this, arguments);
    };

    XMLHttpRequest.prototype.setRequestHeader = function(header, value) {
      if (this.__inspNet) {
        this.__inspNet.requestHeaders[String(header)] = String(value);
      }
      return origSetHeader.apply(this, arguments);
    };

    XMLHttpRequest.prototype.send = function(body) {
      var meta = this.__inspNet;
      if (meta && window.__inappwebviewInspectorNetEnabled) {
        meta.start = Date.now();
        if (body !== undefined && body !== null) {
          meta.requestBody = truncate(body);
        }
        var xhr = this;
        function report(errMsg) {
          if (meta.reported) return;
          meta.reported = true;
          var resBody = null;
          try {
            if (!xhr.responseType || xhr.responseType === 'text') {
              resBody = truncate(xhr.responseText);
            }
          } catch (_) {}
          var rawHeaders = '';
          try {
            rawHeaders = xhr.getAllResponseHeaders() || '';
          } catch (_) {}
          emit({
            id: nextId(),
            type: 'xhr',
            method: meta.method,
            url: meta.url,
            status: errMsg ? null : xhr.status,
            statusText: errMsg ? null : (xhr.statusText || ''),
            durationMs: Date.now() - meta.start,
            requestHeaders: meta.requestHeaders,
            requestBody: meta.requestBody,
            responseHeaders: parseRawHeaders(rawHeaders),
            responseBody: resBody,
            error: errMsg || null,
            timestamp: meta.start
          });
        }
        xhr.addEventListener('load', function() { report(null); });
        xhr.addEventListener('error', function() { report('Network Error'); });
        xhr.addEventListener('timeout', function() { report('Request Timeout'); });
        xhr.addEventListener('abort', function() { report('Request Aborted'); });
      }
      return origSend.apply(this, arguments);
    };
  }

  return 'hooked';
})()
''';
  }
}

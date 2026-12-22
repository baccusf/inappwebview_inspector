import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'inappwebview_inspector_interface.dart';
import 'inappwebview_inspector_network_log.dart';
import '../services/inappwebview_inspector_network_service.dart';
import '../utils/inappwebview_inspector_script_utils.dart';
import '../ui/inappwebview_inspector_overlay_manager.dart';

/// Concrete implementation of WebView inspection
class InAppWebViewInspectorImpl implements InAppWebViewInspectorInterface {
  final InAppWebViewInspectorConfig _config;

  final Map<String, InAppWebViewInspectorInstance> _webViews = {};
  final List<InAppWebViewInspectorConsoleMessage> _consoleLogs = [];
  final List<InAppWebViewInspectorNetworkLog> _networkLogs = [];
  final Set<String> _networkEnabledWebViews = <String>{};
  final Set<String> _networkPausedWebViews = <String>{};

  String _activeWebViewId = '';
  bool _isInspectorVisible = false;
  bool _isInspectorEnabled = false;
  bool _isNetworkAutoStartEnabled = false;
  bool _isDisposed = false;

  // Stream controllers for reactive updates
  final StreamController<List<InAppWebViewInspectorConsoleMessage>>
      _consoleLogsController =
      StreamController<List<InAppWebViewInspectorConsoleMessage>>.broadcast();
  final StreamController<List<InAppWebViewInspectorNetworkLog>>
      _networkLogsController =
      StreamController<List<InAppWebViewInspectorNetworkLog>>.broadcast();
  final StreamController<bool> _networkAutoStartController =
      StreamController<bool>.broadcast();
  final StreamController<String> _activeWebViewController =
      StreamController<String>.broadcast();
  final StreamController<bool> _visibilityController =
      StreamController<bool>.broadcast();
  final StreamController<bool> _enabledController =
      StreamController<bool>.broadcast();
  final StreamController<Map<String, InAppWebViewInspectorInstance>>
      _webViewsController =
      StreamController<Map<String, InAppWebViewInspectorInstance>>.broadcast();

  InAppWebViewInspectorImpl([
    this._config = InAppWebViewInspectorConfig.defaultConfig,
  ]) : _isNetworkAutoStartEnabled = _config.enableNetworkMonitoring;

  /// Current inspector configuration
  @override
  InAppWebViewInspectorConfig get config => _config;

  // Stream getters for reactive updates
  @override
  Stream<List<InAppWebViewInspectorConsoleMessage>> get consoleLogsStream =>
      _consoleLogsController.stream;

  @override
  Stream<List<InAppWebViewInspectorNetworkLog>> get networkLogsStream =>
      _networkLogsController.stream;

  @override
  Stream<bool> get isNetworkAutoStartEnabledStream =>
      _networkAutoStartController.stream;

  @override
  Stream<String> get activeWebViewIdStream => _activeWebViewController.stream;

  @override
  Stream<bool> get isInspectorVisibleStream => _visibilityController.stream;

  @override
  Stream<bool> get isInspectorEnabledStream => _enabledController.stream;

  @override
  Stream<Map<String, InAppWebViewInspectorInstance>> get webViewsStream =>
      _webViewsController.stream;

  void _safeAdd<T>(StreamController<T> controller, T value) {
    if (!_isDisposed && !controller.isClosed) {
      controller.add(value);
    }
  }

  @override
  void registerWebView(
    String id,
    InAppWebViewController controller,
    String url, {
    bool? enableNetworkMonitoring,
  }) {
    _webViews[id] = InAppWebViewInspectorInstance(
      id: id,
      controller: controller,
      url: url,
      isVisible: true, // Automatically mark as visible
    );

    if (_activeWebViewId.isEmpty) {
      _activeWebViewId = id;
      _safeAdd(_activeWebViewController, _activeWebViewId);
    }

    // Automatically enable inspector
    if (!_isInspectorEnabled) {
      _isInspectorEnabled = true;
      _safeAdd(_enabledController, _isInspectorEnabled);
    }

    _safeAdd(
      _webViewsController,
      Map<String, InAppWebViewInspectorInstance>.unmodifiable(_webViews),
    );

    if (_config.debugMode) {
      debugPrint('InAppWebViewInspector: Registered WebView $id');
    }

    final shouldEnableNetwork =
        enableNetworkMonitoring ?? _isNetworkAutoStartEnabled;
    if (shouldEnableNetwork) {
      _networkPausedWebViews.remove(id);
      unawaited(enableNetworkMonitoringForWebView(id));
    } else if (enableNetworkMonitoring == false) {
      _networkPausedWebViews.add(id);
    } else {
      _networkPausedWebViews.remove(id);
    }
  }

  @override
  void unregisterWebView(String id) {
    _webViews.remove(id);
    _networkEnabledWebViews.remove(id);
    _networkPausedWebViews.remove(id);

    if (_activeWebViewId == id) {
      _activeWebViewId = _webViews.keys.isNotEmpty ? _webViews.keys.first : '';
      _safeAdd(_activeWebViewController, _activeWebViewId);
    }

    _safeAdd(
      _webViewsController,
      Map<String, InAppWebViewInspectorInstance>.unmodifiable(_webViews),
    );

    if (_config.debugMode) {
      debugPrint('InAppWebViewInspector: Unregistered WebView $id');
    }
  }

  @override
  void setActiveWebView(String id) {
    if (_webViews.containsKey(id)) {
      _webViews.forEach((key, value) {
        value.isVisible = key == id;
      });
      _activeWebViewId = id;
      _safeAdd(_activeWebViewController, _activeWebViewId);
      _safeAdd(
        _webViewsController,
        Map<String, InAppWebViewInspectorInstance>.unmodifiable(_webViews),
      );
    }
  }

  @override
  void setWebViewVisibility(String id, bool isVisible) {
    final webView = _webViews[id];
    if (webView != null) {
      webView.isVisible = isVisible;

      if (isVisible && _activeWebViewId != id) {
        setActiveWebView(id);
      }

      _safeAdd(
        _webViewsController,
        Map<String, InAppWebViewInspectorInstance>.unmodifiable(_webViews),
      );
    }
  }

  @override
  void updateWebViewUrl(String id, String url) {
    final webView = _webViews[id];
    if (webView != null) {
      webView.url = url;
      _safeAdd(
        _webViewsController,
        Map<String, InAppWebViewInspectorInstance>.unmodifiable(_webViews),
      );

      if (_networkEnabledWebViews.contains(id) ||
          (_isNetworkAutoStartEnabled &&
              !_networkPausedWebViews.contains(id))) {
        unawaited(enableNetworkMonitoringForWebView(id));
      }
    }
  }

  @override
  void addConsoleLog(String webViewId, ConsoleMessage message) {
    final consoleLog = InAppWebViewInspectorConsoleMessage(
      webViewId: webViewId,
      level: message.messageLevel,
      message: message.message,
      source: null, // sourceId not available in current version
      line: null, // lineNumber not available in current version
      timestamp: DateTime.now(),
    );

    _addConsoleLogInternal(consoleLog);

    // Call custom callback if provided
    _config.onConsoleLog?.call(consoleLog);
  }

  @override
  void addConsoleLogs(String webViewId, List<ConsoleMessage> messages) {
    if (messages.isEmpty) {
      return;
    }
    final now = DateTime.now();
    final converted = messages
        .map(
          (message) => InAppWebViewInspectorConsoleMessage(
            webViewId: webViewId,
            level: message.messageLevel,
            message: message.message,
            source: null,
            line: null,
            timestamp: now,
          ),
        )
        .toList(growable: false);
    addCustomConsoleLogs(converted);
  }

  @override
  void addCustomConsoleLog(InAppWebViewInspectorConsoleMessage message) {
    _addConsoleLogInternal(message);

    // Call custom callback if provided
    _config.onConsoleLog?.call(message);
  }

  @override
  void addCustomConsoleLogs(
    List<InAppWebViewInspectorConsoleMessage> messages,
  ) {
    if (messages.isEmpty) {
      return;
    }

    for (final message in messages) {
      _consoleLogs.insert(0, message);
    }

    if (_consoleLogs.length > _config.maxConsoleLogCount) {
      _consoleLogs.removeRange(_config.maxConsoleLogCount, _consoleLogs.length);
    }

    _safeAdd(
      _consoleLogsController,
      List<InAppWebViewInspectorConsoleMessage>.unmodifiable(_consoleLogs),
    );

    final callback = _config.onConsoleLog;
    if (callback != null) {
      for (final message in messages) {
        callback(message);
      }
    }
  }

  void _addConsoleLogInternal(InAppWebViewInspectorConsoleMessage consoleLog) {
    _consoleLogs.insert(0, consoleLog);

    if (_consoleLogs.length > _config.maxConsoleLogCount) {
      _consoleLogs.removeRange(_config.maxConsoleLogCount, _consoleLogs.length);
    }

    _safeAdd(
      _consoleLogsController,
      List<InAppWebViewInspectorConsoleMessage>.unmodifiable(_consoleLogs),
    );
  }

  @override
  void clearConsoleLogs() {
    _consoleLogs.clear();
    _safeAdd(
      _consoleLogsController,
      List<InAppWebViewInspectorConsoleMessage>.unmodifiable(_consoleLogs),
    );
  }

  @override
  void addNetworkLog(InAppWebViewInspectorNetworkLog log) {
    _networkLogs.insert(0, log);
    if (_networkLogs.length > _config.maxNetworkLogCount) {
      _networkLogs.removeRange(_config.maxNetworkLogCount, _networkLogs.length);
    }
    _safeAdd(
      _networkLogsController,
      List<InAppWebViewInspectorNetworkLog>.unmodifiable(_networkLogs),
    );
    _config.onNetworkLog?.call(log);
  }

  @override
  void clearNetworkLogs() {
    _networkLogs.clear();
    _safeAdd(
      _networkLogsController,
      List<InAppWebViewInspectorNetworkLog>.unmodifiable(_networkLogs),
    );
  }

  @override
  bool isNetworkMonitoringEnabledFor(String webViewId) {
    if (webViewId.isEmpty) {
      return false;
    }
    return _networkEnabledWebViews.contains(webViewId);
  }

  @override
  Future<bool> enableNetworkMonitoringForWebView(String webViewId) async {
    final webView = _webViews[webViewId];
    if (webView == null) {
      return false;
    }

    _networkPausedWebViews.remove(webViewId);
    _networkEnabledWebViews.add(webViewId);
    return InAppWebViewInspectorNetworkService.installHook(
      webViewId: webViewId,
      controller: webView.controller,
      onLog: addNetworkLog,
    );
  }

  @override
  Future<bool> disableNetworkMonitoringForWebView(String webViewId) async {
    _networkEnabledWebViews.remove(webViewId);
    if (webViewId.isNotEmpty) {
      _networkPausedWebViews.add(webViewId);
    }
    final webView = _webViews[webViewId];
    if (webView == null) {
      return false;
    }

    return InAppWebViewInspectorNetworkService.uninstallHook(
      controller: webView.controller,
    );
  }

  @override
  bool get isNetworkAutoStartEnabled => _isNetworkAutoStartEnabled;

  @override
  void setNetworkAutoStart(bool enabled) {
    if (_isNetworkAutoStartEnabled == enabled) {
      return;
    }
    _isNetworkAutoStartEnabled = enabled;
    if (enabled) {
      _networkPausedWebViews.clear();
    }
    _safeAdd(_networkAutoStartController, _isNetworkAutoStartEnabled);
  }

  @override
  Future<void> executeScript(String script) async {
    final activeWebView = _webViews[_activeWebViewId];
    if (activeWebView == null) {
      return;
    }

    try {
      String normalizedScript = script;

      if (_config.enableUnicodeQuoteNormalization) {
        normalizedScript =
            InAppWebViewInspectorScriptUtils.normalizeUnicodeQuotes(script);
      }

      // Use enhanced script wrapping for better DOM object handling
      final safeScript =
          InAppWebViewInspectorScriptUtils.wrapScriptForSafeSerialization(
        normalizedScript,
      );

      final wrappedScript = _config.enableBase64ScriptEncoding
          ? InAppWebViewInspectorScriptUtils.encodeScriptAsBase64Wrapper(
              safeScript,
            )
          : safeScript;

      // Execute the script and capture the result
      final result = await activeWebView.controller.evaluateJavascript(
        source: wrappedScript,
      );

      // Enhanced result handling
      if (result is Map && result['type'] == 'EXECUTION_ERROR') {
        final errorMessage = result['error']?.toString() ?? 'Unknown error';
        addCustomConsoleLog(
          InAppWebViewInspectorConsoleMessage(
            webViewId: _activeWebViewId,
            level: ConsoleMessageLevel.ERROR,
            message: '>> Error: $errorMessage',
            source: 'InAppWebViewInspector',
            line: 0,
            timestamp: DateTime.now(),
          ),
        );
        _config.onError?.call(errorMessage, _activeWebViewId);
      } else if (_config.enableAutoResultLogging) {
        if (result != null) {
          String resultString;
          try {
            if (result is Map) {
              // Handle structured results from safe serialization
              if (result.containsKey('type')) {
                switch (result['type']) {
                  case 'DOM_ELEMENT':
                    final tagName = result['tagName']?.toString() ?? 'unknown';
                    final id = result['id']?.toString() ?? '';
                    final className = result['className']?.toString() ?? '';
                    final textContent = result['textContent']?.toString() ?? '';
                    resultString =
                        'DOM Element: <$tagName>${id.isNotEmpty ? ' id="$id"' : ''}${className.isNotEmpty ? ' class="$className"' : ''} textContent: "$textContent"';
                    break;
                  case 'NODE_COLLECTION':
                    final items = result['items'] as List? ?? [];
                    final itemStrings = items.map((item) {
                      final tag = item['tagName']?.toString() ?? 'unknown';
                      final id = item['id']?.toString() ?? '';
                      final className = item['className']?.toString() ?? '';
                      final textContent = item['textContent']?.toString() ?? '';

                      String desc = '<$tag';
                      if (id.isNotEmpty) {
                        desc += ' id="$id"';
                      }
                      if (className.isNotEmpty) {
                        desc += ' class="$className"';
                      }
                      desc += '>';
                      if (textContent.isNotEmpty) {
                        desc += ' "$textContent"';
                      }

                      return desc;
                    }).toList();

                    resultString =
                        'NodeList (${result['length']} items): ${itemStrings.join(', ')}';
                    break;
                  case 'FUNCTION':
                    resultString =
                        'Function: ${result['name']}() { ${result['source']} }';
                    break;
                  default:
                    resultString = jsonEncode(result);
                }
              } else {
                resultString = jsonEncode(result);
              }
            } else if (result is List) {
              // Handle array results (e.g., from querySelectorAll)
              if (result.isNotEmpty &&
                  result.first is Map &&
                  result.first.containsKey('tagName')) {
                final elementStrings = result.map((item) {
                  final tag = item['tagName']?.toString() ?? 'unknown';
                  final id = item['id']?.toString() ?? '';
                  final className = item['className']?.toString() ?? '';
                  final textContent = item['textContent']?.toString() ?? '';

                  String desc = '<$tag';
                  if (id.isNotEmpty) {
                    desc += ' id="$id"';
                  }
                  if (className.isNotEmpty) {
                    desc += ' class="$className"';
                  }
                  desc += '>';
                  if (textContent.isNotEmpty) {
                    desc += ' "$textContent"';
                  }

                  return desc;
                }).toList();

                resultString =
                    'Elements (${result.length}): ${elementStrings.join(', ')}';
              } else {
                resultString = jsonEncode(result);
              }
            } else if (result is String) {
              resultString = result;
            } else {
              resultString = result.toString();
            }
          } catch (e) {
            resultString = '[Cannot convert result to string: $e]';
          }

          // Add result message to console output with ">>" prefix
          addCustomConsoleLog(
            InAppWebViewInspectorConsoleMessage(
              webViewId: _activeWebViewId,
              level: ConsoleMessageLevel.LOG,
              message: '>> $resultString',
              source: null,
              line: null,
              timestamp: DateTime.now(),
            ),
          );
        } else {
          // Show when result is explicitly null
          addCustomConsoleLog(
            InAppWebViewInspectorConsoleMessage(
              webViewId: _activeWebViewId,
              level: ConsoleMessageLevel.LOG,
              message: '>> null',
              source: null,
              line: null,
              timestamp: DateTime.now(),
            ),
          );
        }
      }

      // Call custom callback if provided
      _config.onScriptExecuted?.call(script, _activeWebViewId);
    } catch (e) {
      // Enhanced error handling with suggestions
      final enhancedError =
          InAppWebViewInspectorScriptUtils.createEnhancedErrorMessage(
        e.toString(),
        script,
      );
      addCustomConsoleLog(
        InAppWebViewInspectorConsoleMessage(
          webViewId: _activeWebViewId,
          level: ConsoleMessageLevel.ERROR,
          message: enhancedError,
          source: 'InAppWebViewInspector',
          line: 0,
          timestamp: DateTime.now(),
        ),
      );

      // Call custom error callback if provided
      _config.onError?.call(enhancedError, _activeWebViewId);
    }
  }

  @override
  List<InAppWebViewInspectorConsoleMessage> get consoleLogs =>
      List.unmodifiable(_consoleLogs);

  @override
  List<InAppWebViewInspectorNetworkLog> get networkLogs =>
      List.unmodifiable(_networkLogs);

  @override
  String get activeWebViewId => _activeWebViewId;

  @override
  Map<String, InAppWebViewInspectorInstance> get webViews =>
      Map.unmodifiable(_webViews);

  @override
  bool get isInspectorVisible => _isInspectorVisible;

  @override
  bool get isInspectorEnabled => _isInspectorEnabled;

  @override
  void toggleInspectorVisibility() {
    if (_isInspectorVisible) {
      hideInspector();
    } else {
      showInspector();
    }
  }

  @override
  void showInspector() {
    _isInspectorVisible = true;
    _safeAdd(_visibilityController, _isInspectorVisible);

    // Auto-inject UI using overlay manager (skipped if manual widget is mounted)
    InAppWebViewInspectorOverlayManager.showInspector(
      inspector: this,
      config: _config,
    );
  }

  @override
  void hideInspector() {
    _isInspectorVisible = false;
    _safeAdd(_visibilityController, _isInspectorVisible);

    // Hide overlay UI
    InAppWebViewInspectorOverlayManager.hideInspector();
  }

  @override
  void enableInspector() {
    _isInspectorEnabled = true;
    _safeAdd(_enabledController, _isInspectorEnabled);
  }

  @override
  void disableInspector() {
    _isInspectorEnabled = false;
    _isInspectorVisible = false;
    _safeAdd(_enabledController, _isInspectorEnabled);
    _safeAdd(_visibilityController, _isInspectorVisible);

    // Hide overlay UI when disabling
    InAppWebViewInspectorOverlayManager.hideInspector();
  }

  @override
  void toggleInspectorEnabled() {
    if (_isInspectorEnabled) {
      disableInspector();
    } else {
      enableInspector();
    }
  }

  @override
  void dispose() {
    if (_isDisposed) {
      return;
    }
    _isDisposed = true;

    // Clean up overlay UI
    InAppWebViewInspectorOverlayManager.dispose();

    _consoleLogsController.close();
    _networkLogsController.close();
    _networkAutoStartController.close();
    _activeWebViewController.close();
    _visibilityController.close();
    _enabledController.close();
    _webViewsController.close();
  }
}

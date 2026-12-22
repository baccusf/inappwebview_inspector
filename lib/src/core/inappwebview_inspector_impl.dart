import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'inappwebview_inspector_element_info.dart';
import 'inappwebview_inspector_interface.dart';
import 'inappwebview_inspector_network_log.dart';
import '../services/inappwebview_inspector_element_service.dart';
import '../services/inappwebview_inspector_network_service.dart';
import '../utils/inappwebview_inspector_script_utils.dart';
import '../ui/inappwebview_inspector_overlay_manager.dart';

part 'inappwebview_inspector_impl_network.dart';
part 'inappwebview_inspector_impl_element.dart';

/// Shared state base for domain mixins used by [InAppWebViewInspectorImpl].
abstract class _InAppWebViewInspectorStateBase {
  InAppWebViewInspectorConfig _config;
  final Map<String, InAppWebViewInspectorInstance> _webViews = {};
  String _activeWebViewId = '';
  bool _isDisposed = false;

  _InAppWebViewInspectorStateBase(this._config);

  void _safeAdd<T>(StreamController<T> controller, T value) {
    if (!_isDisposed && !controller.isClosed) {
      controller.add(value);
    }
  }
}

/// Concrete implementation of WebView inspection
class InAppWebViewInspectorImpl extends _InAppWebViewInspectorStateBase
    with _InspectorNetworkMixin, _InspectorElementMixin
    implements InAppWebViewInspectorInterface {
  final List<InAppWebViewInspectorConsoleMessage> _consoleLogs = [];

  bool _isInspectorVisible = false;
  bool _isInspectorEnabled = false;

  // Stream controllers for reactive updates
  final StreamController<InAppWebViewInspectorConfig> _configController =
      StreamController<InAppWebViewInspectorConfig>.broadcast();
  final StreamController<List<InAppWebViewInspectorConsoleMessage>>
      _consoleLogsController =
      StreamController<List<InAppWebViewInspectorConsoleMessage>>.broadcast();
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
    super.config = InAppWebViewInspectorConfig.defaultConfig,
  ]) {
    _isNetworkAutoStartEnabled = _config.enableNetworkMonitoring;
  }

  /// Current inspector configuration
  @override
  InAppWebViewInspectorConfig get config => _config;

  @override
  Stream<InAppWebViewInspectorConfig> get configStream =>
      _configController.stream;

  @override
  void updateConfig(InAppWebViewInspectorConfig config) {
    if (_isDisposed) {
      return;
    }
    _config = config;
    if (_consoleLogs.length > _config.maxConsoleLogCount) {
      _consoleLogs.removeRange(_config.maxConsoleLogCount, _consoleLogs.length);
      _safeAdd(
        _consoleLogsController,
        List<InAppWebViewInspectorConsoleMessage>.unmodifiable(_consoleLogs),
      );
    }
    _trimNetworkLogsToConfigLimit();
    _safeAdd(_configController, _config);
  }

  // Stream getters for reactive updates
  @override
  Stream<List<InAppWebViewInspectorConsoleMessage>> get consoleLogsStream =>
      _consoleLogsController.stream;

  @override
  Stream<String> get activeWebViewIdStream => _activeWebViewController.stream;

  @override
  Stream<bool> get isInspectorVisibleStream => _visibilityController.stream;

  @override
  Stream<bool> get isInspectorEnabledStream => _enabledController.stream;

  @override
  Stream<Map<String, InAppWebViewInspectorInstance>> get webViewsStream =>
      _webViewsController.stream;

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
    final removed = _webViews.remove(id);
    _networkEnabledWebViews.remove(id);
    _networkPausedWebViews.remove(id);
    _cleanupElementStateForUnregisteredWebView(id, removed);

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
    _cleanupElementHighlightOnHideOrDispose();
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
    _cleanupElementHighlightOnHideOrDispose();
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

    _cleanupElementHighlightOnHideOrDispose();

    // Clean up overlay UI
    InAppWebViewInspectorOverlayManager.dispose();

    _configController.close();
    _consoleLogsController.close();
    _disposeNetworkControllers();
    _disposeElementControllers();
    _activeWebViewController.close();
    _visibilityController.close();
    _enabledController.close();
    _webViewsController.close();
  }
}

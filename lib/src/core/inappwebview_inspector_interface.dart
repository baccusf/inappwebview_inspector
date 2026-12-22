import 'package:flutter/widgets.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'inappwebview_inspector_element_info.dart';
import 'inappwebview_inspector_network_log.dart';
import '../ui/inappwebview_inspector_pointer_barrier.dart';
import '../ui/inappwebview_inspector_theme.dart';
import '../utils/inappwebview_inspector_localizations.dart';

/// Abstract interface for WebView inspection
abstract class InAppWebViewInspectorInterface {
  /// Register a WebView instance for inspection
  /// [id] - Unique identifier for this WebView (e.g., 'main', 'secondary', 'popup')
  /// [enableNetworkMonitoring] - Optional per-WebView override for network
  /// monitoring. When `null`, follows [isNetworkAutoStartEnabled].
  ///
  /// This automatically:
  /// - Enables the inspector if not already enabled
  /// - Makes the WebView visible in the inspector
  /// - Sets this WebView as active if it's the first one registered
  void registerWebView(
    String id,
    InAppWebViewController controller,
    String url, {
    bool? enableNetworkMonitoring,
  });

  /// Unregister a WebView instance
  void unregisterWebView(String id);

  /// Set active WebView for inspection
  void setActiveWebView(String id);

  /// Set WebView visibility state
  void setWebViewVisibility(String id, bool isVisible);

  /// Update WebView URL (for URL changes during navigation)
  void updateWebViewUrl(String id, String url);

  /// Add console log message
  void addConsoleLog(String webViewId, ConsoleMessage message);

  /// Add multiple console log messages in a single batch (single stream emission).
  void addConsoleLogs(String webViewId, List<ConsoleMessage> messages);

  /// Add custom console log message
  void addCustomConsoleLog(InAppWebViewInspectorConsoleMessage message);

  /// Add multiple custom console log messages in a single batch (single stream emission).
  void addCustomConsoleLogs(List<InAppWebViewInspectorConsoleMessage> messages);

  /// Execute JavaScript in active WebView
  Future<void> executeScript(String script);

  /// Clear all console logs
  void clearConsoleLogs();

  /// Add captured network request log
  void addNetworkLog(InAppWebViewInspectorNetworkLog log);

  /// Clear all captured network logs
  void clearNetworkLogs();

  /// Returns `true` if opt-in network monitoring is enabled for [webViewId].
  bool isNetworkMonitoringEnabledFor(String webViewId);

  /// Installs the opt-in `fetch`/`XHR` network hook on [webViewId].
  Future<bool> enableNetworkMonitoringForWebView(String webViewId);

  /// Stops network monitoring and uninstalls the JS hook on [webViewId].
  ///
  /// Existing captured logs are preserved.
  Future<bool> disableNetworkMonitoringForWebView(String webViewId);

  /// Whether newly registered WebViews and navigations automatically enable
  /// network monitoring. Initialized from `config.enableNetworkMonitoring`.
  bool get isNetworkAutoStartEnabled;

  /// Updates the runtime auto-start setting for WebView network monitoring.
  void setNetworkAutoStart(bool enabled);

  /// Whether interactive HTML element pick mode is currently active.
  bool get isElementPickerActive;

  /// Most recently selected DOM element snapshot, if any.
  InAppWebViewInspectorElementInfo? get selectedElement;

  /// Starts interactive HTML element pick mode on [webViewId] (or active WebView).
  Future<bool> startElementPicker({String? webViewId});

  /// Stops interactive HTML element pick mode.
  Future<bool> stopElementPicker({bool clearHighlight = false});

  /// Removes the Box Model highlight overlay from the active WebView.
  Future<bool> clearElementHighlight();

  /// Navigates from the currently selected element (`window.$0`) to its
  /// parent, sibling, or child node and updates the highlight overlay.
  Future<InAppWebViewInspectorElementInfo?> selectRelativeElement(
    InAppWebViewInspectorElementDirection direction, {
    int? childIndex,
  });

  /// Toggles visibility (`display: none` vs original `display`) on the
  /// currently selected element (`window.$0`).
  Future<InAppWebViewInspectorElementInfo?> toggleSelectedElementVisibility();

  /// Removes the currently selected element (`window.$0`) with 1-level undo
  /// support and selects its parent node.
  Future<InAppWebViewInspectorElementInfo?> deleteSelectedElement();

  /// Restores the most recently deleted element to its original DOM position.
  Future<InAppWebViewInspectorElementInfo?> undoElementDelete();

  /// Duplicates the currently selected element (`window.$0`) right after itself.
  Future<InAppWebViewInspectorElementInfo?> duplicateSelectedElement();

  /// Updates `textContent` of the currently selected element (`window.$0`).
  Future<InAppWebViewInspectorElementInfo?> setSelectedElementText(String text);

  /// Creates or updates an attribute on the currently selected element.
  Future<InAppWebViewInspectorElementInfo?> setSelectedElementAttribute(
    String name,
    String value,
  );

  /// Removes an attribute from the currently selected element.
  Future<InAppWebViewInspectorElementInfo?> removeSelectedElementAttribute(
    String name,
  );

  /// Sets (or removes when [value] is empty) an inline CSS style property on
  /// the currently selected element.
  Future<InAppWebViewInspectorElementInfo?> setSelectedElementStyle(
    String property,
    String value,
  );

  /// Appends child HTML inside the currently selected element.
  Future<InAppWebViewInspectorElementInfo?> insertChildHtmlIntoSelectedElement(
    String html,
  );

  /// Get current console logs
  List<InAppWebViewInspectorConsoleMessage> get consoleLogs;

  /// Get current captured network logs
  List<InAppWebViewInspectorNetworkLog> get networkLogs;

  /// Get active WebView ID
  String get activeWebViewId;

  /// Get all registered WebViews
  Map<String, InAppWebViewInspectorInstance> get webViews;

  /// Inspector visibility state
  bool get isInspectorVisible;

  /// Inspector enabled state (for toggle in settings)
  bool get isInspectorEnabled;

  /// Toggle inspector visibility
  void toggleInspectorVisibility();

  /// Show inspector
  void showInspector();

  /// Hide inspector
  void hideInspector();

  /// Enable inspector (shows button)
  void enableInspector();

  /// Disable inspector (hides button and inspector view)
  void disableInspector();

  /// Toggle inspector enabled state
  void toggleInspectorEnabled();

  /// Get inspector configuration
  InAppWebViewInspectorConfig get config;

  /// Updates the active inspector configuration at runtime without losing
  /// registered WebViews, console/network logs, or selected DOM element state.
  void updateConfig(InAppWebViewInspectorConfig config);

  /// Reactive stream of configuration updates (theme, localizations, limits, etc.)
  Stream<InAppWebViewInspectorConfig> get configStream;

  /// Reactive stream of console logs
  Stream<List<InAppWebViewInspectorConsoleMessage>> get consoleLogsStream;

  /// Reactive stream of captured network logs
  Stream<List<InAppWebViewInspectorNetworkLog>> get networkLogsStream;

  /// Reactive stream of the network auto-start setting
  Stream<bool> get isNetworkAutoStartEnabledStream;

  /// Reactive stream of active WebView ID
  Stream<String> get activeWebViewIdStream;

  /// Reactive stream of inspector visibility state
  Stream<bool> get isInspectorVisibleStream;

  /// Reactive stream of inspector enabled state
  Stream<bool> get isInspectorEnabledStream;

  /// Reactive stream of registered WebViews
  Stream<Map<String, InAppWebViewInspectorInstance>> get webViewsStream;

  /// Reactive stream of whether element pick mode is currently active
  Stream<bool> get isElementPickerActiveStream;

  /// Reactive stream of the currently selected DOM element snapshot
  Stream<InAppWebViewInspectorElementInfo?> get selectedElementStream;

  /// Dispose resources
  void dispose();
}

/// WebView inspection configuration
class InAppWebViewInspectorConfig {
  /// Maximum number of console logs to keep
  final int maxConsoleLogCount;

  /// Enable automatic result logging for script execution
  final bool enableAutoResultLogging;

  /// Enable unicode quote normalization
  final bool enableUnicodeQuoteNormalization;

  /// Enable Base64 encoding for script execution
  final bool enableBase64ScriptEncoding;

  /// Debug mode enabled
  final bool debugMode;

  /// Enable script history feature
  final bool enableScriptHistory;

  /// Maximum number of script history items
  final int maxScriptHistoryCount;

  /// Custom script execution callback
  final Function(String script, String webViewId)? onScriptExecuted;

  /// Custom console log callback
  final Function(InAppWebViewInspectorConsoleMessage log)? onConsoleLog;

  /// Custom error callback
  final Function(String error, String webViewId)? onError;

  /// Enable opt-in WebView network monitoring (`fetch` / `XMLHttpRequest`).
  ///
  /// Defaults to `false` so pages are never mutated unless explicitly opted in.
  final bool enableNetworkMonitoring;

  /// Maximum number of network logs to retain in memory.
  final int maxNetworkLogCount;

  /// Threshold above which a network request is highlighted with a `SLOW` badge.
  final Duration slowRequestThreshold;

  /// Custom callback invoked whenever a network request is captured.
  final Function(InAppWebViewInspectorNetworkLog log)? onNetworkLog;

  /// Localization settings for UI text
  final InAppWebViewInspectorLocalizations localizations;

  /// Visual theme for the inspector UI
  final InAppWebViewInspectorTheme theme;

  /// Optional custom wrapper applied around floating inspector overlay shells
  /// (main floating window, minimal pill, and floating debug button).
  ///
  /// For example, iOS host apps using `InAppWebView(preventGestureDelay: true)`
  /// can plug in `pointer_interceptor` without restricting this package's
  /// pub.dev platform support:
  /// ```dart
  /// overlayWrapper: (context, child) => PointerInterceptor(child: child),
  /// ```
  final InAppWebViewInspectorOverlayWrapper? overlayWrapper;

  const InAppWebViewInspectorConfig({
    this.maxConsoleLogCount = 1000,
    this.enableAutoResultLogging = true,
    this.enableUnicodeQuoteNormalization = true,
    this.enableBase64ScriptEncoding = true,
    this.debugMode = false,
    this.enableScriptHistory = true,
    this.maxScriptHistoryCount = 15,
    this.onScriptExecuted,
    this.onConsoleLog,
    this.onError,
    this.enableNetworkMonitoring = false,
    this.maxNetworkLogCount = 200,
    this.slowRequestThreshold = const Duration(seconds: 3),
    this.onNetworkLog,
    this.localizations = InAppWebViewInspectorLocalizations.english,
    this.theme = InAppWebViewInspectorTheme.dark,
    this.overlayWrapper,
  });

  static const InAppWebViewInspectorConfig defaultConfig =
      InAppWebViewInspectorConfig();

  /// Returns a copy of this configuration with the given fields replaced.
  InAppWebViewInspectorConfig copyWith({
    int? maxConsoleLogCount,
    bool? enableAutoResultLogging,
    bool? enableUnicodeQuoteNormalization,
    bool? enableBase64ScriptEncoding,
    bool? debugMode,
    bool? enableScriptHistory,
    int? maxScriptHistoryCount,
    Function(String script, String webViewId)? onScriptExecuted,
    Function(InAppWebViewInspectorConsoleMessage log)? onConsoleLog,
    Function(String error, String webViewId)? onError,
    bool? enableNetworkMonitoring,
    int? maxNetworkLogCount,
    Duration? slowRequestThreshold,
    Function(InAppWebViewInspectorNetworkLog log)? onNetworkLog,
    InAppWebViewInspectorLocalizations? localizations,
    InAppWebViewInspectorTheme? theme,
    InAppWebViewInspectorOverlayWrapper? overlayWrapper,
  }) {
    return InAppWebViewInspectorConfig(
      maxConsoleLogCount: maxConsoleLogCount ?? this.maxConsoleLogCount,
      enableAutoResultLogging:
          enableAutoResultLogging ?? this.enableAutoResultLogging,
      enableUnicodeQuoteNormalization: enableUnicodeQuoteNormalization ??
          this.enableUnicodeQuoteNormalization,
      enableBase64ScriptEncoding:
          enableBase64ScriptEncoding ?? this.enableBase64ScriptEncoding,
      debugMode: debugMode ?? this.debugMode,
      enableScriptHistory: enableScriptHistory ?? this.enableScriptHistory,
      maxScriptHistoryCount:
          maxScriptHistoryCount ?? this.maxScriptHistoryCount,
      onScriptExecuted: onScriptExecuted ?? this.onScriptExecuted,
      onConsoleLog: onConsoleLog ?? this.onConsoleLog,
      onError: onError ?? this.onError,
      enableNetworkMonitoring:
          enableNetworkMonitoring ?? this.enableNetworkMonitoring,
      maxNetworkLogCount: maxNetworkLogCount ?? this.maxNetworkLogCount,
      slowRequestThreshold: slowRequestThreshold ?? this.slowRequestThreshold,
      onNetworkLog: onNetworkLog ?? this.onNetworkLog,
      localizations: localizations ?? this.localizations,
      theme: theme ?? this.theme,
      overlayWrapper: overlayWrapper ?? this.overlayWrapper,
    );
  }
}

/// WebView instance information
class InAppWebViewInspectorInstance {
  final String id;
  final InAppWebViewController controller;
  String url;
  bool isVisible;

  InAppWebViewInspectorInstance({
    required this.id,
    required this.controller,
    required this.url,
    this.isVisible = false,
  });
}

/// Console message for inspection
class InAppWebViewInspectorConsoleMessage {
  final String webViewId;
  final ConsoleMessageLevel level;
  final String message;
  final String? source;
  final int? line;
  final DateTime timestamp;

  InAppWebViewInspectorConsoleMessage({
    required this.webViewId,
    required this.level,
    required this.message,
    this.source,
    this.line,
    required this.timestamp,
  });

  /// Get color for message level
  Color get levelColor {
    switch (level) {
      case ConsoleMessageLevel.ERROR:
        return const Color(0xFFFF5252);
      case ConsoleMessageLevel.WARNING:
        return const Color(0xFFFF9800);
      case ConsoleMessageLevel.DEBUG:
        return const Color(0xFF2196F3);
      case ConsoleMessageLevel.LOG:
        return const Color(0xFF4CAF50);
      default:
        return const Color(0xFF607D8B);
    }
  }

  /// Get text representation of message level
  String get levelText {
    switch (level) {
      case ConsoleMessageLevel.ERROR:
        return 'ERROR';
      case ConsoleMessageLevel.WARNING:
        return 'WARN';
      case ConsoleMessageLevel.DEBUG:
        return 'DEBUG';
      case ConsoleMessageLevel.LOG:
        return 'LOG';
      default:
        return 'INFO';
    }
  }
}

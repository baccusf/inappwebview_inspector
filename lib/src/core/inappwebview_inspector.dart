import 'package:flutter/widgets.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'inappwebview_inspector_interface.dart';
import 'inappwebview_inspector_factory.dart';
import 'inappwebview_inspector_network_log.dart';
import '../services/inappwebview_inspector_network_service.dart';
import '../utils/inappwebview_inspector_localizations.dart';
import '../ui/inappwebview_inspector_overlay_manager.dart';
import '../ui/inappwebview_inspector_panel.dart';
import '../ui/inappwebview_inspector_pointer_barrier.dart';
import '../ui/inappwebview_inspector_theme.dart';

/// Main WebView Inspector class - Convenience class for quick setup
class InAppWebViewInspector {
  /// NavigatorKey for optimal context access (optional but recommended)
  static final GlobalKey<NavigatorState> _navigatorKey =
      GlobalKey<NavigatorState>();

  /// Weak-reference mapping from controller instance to registered WebView ID
  static final Expando<String> _controllerIds = Expando<String>(
    'inappwebview_inspector_controller_id',
  );

  /// Counter for auto-generated WebView IDs
  static int _autoWebViewCounter = 0;

  /// Get NavigatorKey for MaterialApp
  static GlobalKey<NavigatorState> get navigatorKey => _navigatorKey;

  /// Generates a unique auto WebView ID (`webview_1`, `webview_2`, ...).
  static String nextAutoWebViewId() {
    _autoWebViewCounter++;
    return 'webview_$_autoWebViewCounter';
  }

  /// Returns the WebView ID associated with [controller], if registered.
  static String? getRegisteredWebViewId(InAppWebViewController controller) {
    return _controllerIds[controller];
  }

  /// Initialize WebView inspection with default configuration
  static void initialize({
    bool debugMode = false,
    int maxConsoleLogCount = 1000,
    bool enableAutoResultLogging = true,
    bool enableScriptHistory = true,
    int maxScriptHistoryCount = 15,
    bool enableNetworkMonitoring = false,
    int maxNetworkLogCount = 200,
    Duration slowRequestThreshold = const Duration(seconds: 3),
    InAppWebViewInspectorLocalizations localizations =
        InAppWebViewInspectorLocalizations.english,
    InAppWebViewInspectorTheme theme = InAppWebViewInspectorTheme.dark,
    InAppWebViewInspectorOverlayWrapper? overlayWrapper,
    Function(String script, String webViewId)? onScriptExecuted,
    Function(InAppWebViewInspectorConsoleMessage log)? onConsoleLog,
    Function(InAppWebViewInspectorNetworkLog log)? onNetworkLog,
    Function(String error, String webViewId)? onError,
  }) {
    final config = InAppWebViewInspectorConfig(
      debugMode: debugMode,
      maxConsoleLogCount: maxConsoleLogCount,
      enableAutoResultLogging: enableAutoResultLogging,
      enableUnicodeQuoteNormalization: true,
      enableBase64ScriptEncoding: true,
      enableScriptHistory: enableScriptHistory,
      maxScriptHistoryCount: maxScriptHistoryCount,
      enableNetworkMonitoring: enableNetworkMonitoring,
      maxNetworkLogCount: maxNetworkLogCount,
      slowRequestThreshold: slowRequestThreshold,
      localizations: localizations,
      theme: theme,
      overlayWrapper: overlayWrapper,
      onScriptExecuted: onScriptExecuted,
      onConsoleLog: onConsoleLog,
      onNetworkLog: onNetworkLog,
      onError: onError,
    );

    InAppWebViewInspectorFactory.initialize(config: config);
    InAppWebViewInspectorService.register(
      InAppWebViewInspectorFactory.getInstance(),
    );

    // Register NavigatorKey for optimal context access
    InAppWebViewInspectorOverlayManager.registerNavigatorKey(_navigatorKey);
  }

  /// Initialize with custom configuration
  static void initializeWithConfig(InAppWebViewInspectorConfig config) {
    InAppWebViewInspectorFactory.initialize(config: config);
    InAppWebViewInspectorService.register(
      InAppWebViewInspectorFactory.getInstance(),
    );

    // Register NavigatorKey for optimal context access
    InAppWebViewInspectorOverlayManager.registerNavigatorKey(_navigatorKey);
  }

  /// Initialize with development mode (shortcut for common use case)
  static void initializeDevelopment({
    int maxConsoleLogCount = 500,
    bool enableScriptHistory = true,
    int maxScriptHistoryCount = 15,
    bool enableNetworkMonitoring = false,
    int maxNetworkLogCount = 200,
    Duration slowRequestThreshold = const Duration(seconds: 3),
    InAppWebViewInspectorLocalizations localizations =
        InAppWebViewInspectorLocalizations.english,
    InAppWebViewInspectorTheme theme = InAppWebViewInspectorTheme.dark,
    InAppWebViewInspectorOverlayWrapper? overlayWrapper,
    Function(String script, String webViewId)? onScriptExecuted,
    Function(InAppWebViewInspectorConsoleMessage log)? onConsoleLog,
    Function(InAppWebViewInspectorNetworkLog log)? onNetworkLog,
    Function(String error, String webViewId)? onError,
  }) {
    initialize(
      debugMode: true,
      maxConsoleLogCount: maxConsoleLogCount,
      enableAutoResultLogging: true,
      enableScriptHistory: enableScriptHistory,
      maxScriptHistoryCount: maxScriptHistoryCount,
      enableNetworkMonitoring: enableNetworkMonitoring,
      maxNetworkLogCount: maxNetworkLogCount,
      slowRequestThreshold: slowRequestThreshold,
      localizations: localizations,
      theme: theme,
      overlayWrapper: overlayWrapper,
      onScriptExecuted: onScriptExecuted,
      onConsoleLog: onConsoleLog,
      onNetworkLog: onNetworkLog,
      onError: onError,
    );
  }

  /// Initialize with production mode (minimal logging)
  static void initializeProduction({
    int maxConsoleLogCount = 100,
    bool enableAutoResultLogging = false,
    bool enableScriptHistory = false,
    InAppWebViewInspectorLocalizations localizations =
        InAppWebViewInspectorLocalizations.english,
    InAppWebViewInspectorTheme theme = InAppWebViewInspectorTheme.dark,
    InAppWebViewInspectorOverlayWrapper? overlayWrapper,
  }) {
    initialize(
      debugMode: false,
      maxConsoleLogCount: maxConsoleLogCount,
      enableAutoResultLogging: enableAutoResultLogging,
      enableScriptHistory: enableScriptHistory,
      localizations: localizations,
      theme: theme,
      overlayWrapper: overlayWrapper,
    );
  }

  /// Get the current inspector instance
  static InAppWebViewInspectorInterface get instance =>
      InAppWebViewInspectorService.inspector;

  /// Check if inspector is initialized
  static bool get isInitialized => InAppWebViewInspectorService.isRegistered;

  /// Auto-initialize if not already initialized (for lazy loading)
  static InAppWebViewInspectorInterface getOrInitialize({
    bool debugMode = false,
  }) {
    if (!isInitialized) {
      initialize(debugMode: debugMode);
    }
    return instance;
  }

  /// Dispose the inspector
  static void dispose() {
    if (isInitialized) {
      for (final webView in instance.webViews.values) {
        _controllerIds[webView.controller] = null;
      }
    }
    _autoWebViewCounter = 0;
    InAppWebViewInspectorService.unregister();
    InAppWebViewInspectorFactory.dispose();
  }

  // Convenience methods that delegate to the instance (safe no-op when uninitialized)

  /// Register a WebView for inspection.
  ///
  /// Pass [enableNetworkMonitoring] to override the global auto-start setting
  /// for this specific WebView.
  static void registerWebView(
    String id,
    InAppWebViewController controller,
    String url, {
    bool? enableNetworkMonitoring,
  }) {
    if (!isInitialized) {
      return;
    }
    _controllerIds[controller] = id;
    instance.registerWebView(
      id,
      controller,
      url,
      enableNetworkMonitoring: enableNetworkMonitoring,
    );
  }

  /// Unregister a WebView by ID
  static void unregisterWebView(String id) {
    if (!isInitialized) {
      return;
    }
    final existing = instance.webViews[id];
    if (existing != null) {
      _controllerIds[existing.controller] = null;
    }
    instance.unregisterWebView(id);
  }

  /// Unregister a WebView using its controller instance
  static void unregisterController(InAppWebViewController controller) {
    final id = _controllerIds[controller];
    _controllerIds[controller] = null;
    if (id != null && isInitialized) {
      instance.unregisterWebView(id);
    }
  }

  /// Static tear-off for `InAppWebView.onLoadStop`.
  ///
  /// Automatically resolves the registered WebView ID from [controller].
  static void handleLoadStop(InAppWebViewController controller, WebUri? url) {
    if (!isInitialized || url == null) {
      return;
    }
    final id = _controllerIds[controller];
    if (id == null) {
      return;
    }
    instance.updateWebViewUrl(id, url.toString());
  }

  /// Static tear-off for `InAppWebView.onUpdateVisitedHistory` (SPA navigation).
  ///
  /// Automatically resolves the registered WebView ID from [controller].
  static void handleUpdateVisitedHistory(
    InAppWebViewController controller,
    WebUri? url,
    bool? isReload,
  ) {
    handleLoadStop(controller, url);
  }

  /// Static tear-off for `InAppWebView.onConsoleMessage`.
  ///
  /// Automatically resolves the registered WebView ID from [controller].
  static void handleConsoleMessage(
    InAppWebViewController controller,
    ConsoleMessage consoleMessage,
  ) {
    if (!isInitialized) {
      return;
    }
    final id = _controllerIds[controller];
    if (id == null) {
      return;
    }
    instance.addConsoleLog(id, consoleMessage);
  }

  /// Add console log from WebView
  static void addConsoleLog(String webViewId, ConsoleMessage consoleMessage) {
    if (!isInitialized) {
      return;
    }
    instance.addConsoleLog(webViewId, consoleMessage);
  }

  /// Add multiple console logs in a single batch (single stream emission)
  static void addConsoleLogs(String webViewId, List<ConsoleMessage> messages) {
    if (!isInitialized) {
      return;
    }
    instance.addConsoleLogs(webViewId, messages);
  }

  /// Add multiple custom console logs in a single batch (single stream emission)
  static void addCustomConsoleLogs(
    List<InAppWebViewInspectorConsoleMessage> messages,
  ) {
    if (!isInitialized) {
      return;
    }
    instance.addCustomConsoleLogs(messages);
  }

  /// Set WebView visibility
  static void setWebViewVisibility(String id, bool isVisible) {
    if (!isInitialized) {
      return;
    }
    instance.setWebViewVisibility(id, isVisible);
  }

  /// Update WebView URL
  static void updateWebViewUrl(String id, String url) {
    if (!isInitialized) {
      return;
    }
    instance.updateWebViewUrl(id, url);
  }

  /// Show inspector
  static void show() {
    if (!isInitialized) {
      return;
    }
    instance.showInspector();
  }

  /// Hide inspector
  static void hide() {
    if (!isInitialized) {
      return;
    }
    instance.hideInspector();
  }

  /// Toggle inspector visibility
  static void toggle() {
    if (!isInitialized) {
      return;
    }
    instance.toggleInspectorVisibility();
  }

  /// Enable inspector
  static void enable() {
    if (!isInitialized) {
      return;
    }
    instance.enableInspector();
  }

  /// Disable inspector
  static void disable() {
    if (!isInitialized) {
      return;
    }
    instance.disableInspector();
  }

  /// Check if inspector is visible
  static bool get isVisible =>
      isInitialized ? instance.isInspectorVisible : false;

  /// Check if inspector is enabled
  static bool get isEnabled =>
      isInitialized ? instance.isInspectorEnabled : false;

  /// Show a draggable floating button overlay to toggle the inspector.
  static void showFloatingButton({
    InAppWebViewInspectorTheme? theme,
    VoidCallback? onPressed,
    Alignment initialAlignment = Alignment.bottomRight,
    InAppWebViewInspectorOverlayWrapper? overlayWrapper,
  }) {
    if (!isInitialized) {
      return;
    }
    InAppWebViewInspectorOverlayManager.showFloatingButton(
      inspector: instance,
      theme: theme,
      onPressed: onPressed,
      initialAlignment: initialAlignment,
      overlayWrapper: overlayWrapper,
    );
  }

  /// Hide the floating inspector toggle button overlay.
  static void hideFloatingButton() {
    InAppWebViewInspectorOverlayManager.hideFloatingButton();
  }

  /// Check if the floating debug button overlay is currently visible.
  static bool get isFloatingButtonVisible =>
      InAppWebViewInspectorOverlayManager.isFloatingButtonVisible;

  /// Enable opt-in `fetch`/`XHR` network monitoring for [webViewId].
  static Future<bool> enableNetworkMonitoring(String webViewId) async {
    if (!isInitialized) {
      return false;
    }
    return instance.enableNetworkMonitoringForWebView(webViewId);
  }

  /// Disable `fetch`/`XHR` network monitoring and restore original browser
  /// APIs on [webViewId], preserving existing captured logs.
  static Future<bool> disableNetworkMonitoring(String webViewId) async {
    if (!isInitialized) {
      return false;
    }
    return instance.disableNetworkMonitoringForWebView(webViewId);
  }

  /// Whether newly registered WebViews and navigations automatically start
  /// network monitoring.
  static bool get isNetworkAutoStartEnabled =>
      isInitialized ? instance.isNetworkAutoStartEnabled : false;

  /// Updates the runtime auto-start setting for WebView network monitoring.
  static void setNetworkAutoStart(bool enabled) {
    if (!isInitialized) {
      return;
    }
    instance.setNetworkAutoStart(enabled);
  }

  /// Creates an `AT_DOCUMENT_START` [UserScript] for passing to
  /// `InAppWebView(initialUserScripts: UnmodifiableListView([...]))` to capture
  /// initial page-load `fetch`/`XHR` requests from 0ms.
  static UserScript createNetworkUserScript({
    int maxBodyLength =
        InAppWebViewInspectorNetworkService.defaultMaxBodyLength,
  }) {
    return InAppWebViewInspectorNetworkService.createInitialUserScript(
      maxBodyLength: maxBodyLength,
    );
  }

  /// Presents an embeddable [InAppWebViewInspectorPanel] inside a modal bottom
  /// sheet with a drag handle and theme-matched surface.
  static Future<void> showBottomSheet(
    BuildContext context, {
    InAppWebViewInspectorInterface? inspector,
    InAppWebViewInspectorConfig? config,
    InAppWebViewInspectorTheme? theme,
    InAppWebViewInspectorTab initialTab = InAppWebViewInspectorTab.console,
    double heightFactor = 0.65,
    bool showDragHandle = true,
  }) {
    return InAppWebViewInspectorPanel.showBottomSheet(
      context,
      inspector: inspector,
      config: config,
      theme: theme,
      initialTab: initialTab,
      heightFactor: heightFactor,
      showDragHandle: showDragHandle,
    );
  }

  /// Updates the active inspector configuration at runtime without losing
  /// registered WebViews, logs, network monitoring, or selected DOM elements.
  static void updateConfig(InAppWebViewInspectorConfig config) {
    if (!isInitialized) {
      return;
    }
    instance.updateConfig(config);
  }

  /// Updates the visual [theme] of all mounted inspector overlays and panels
  /// at runtime without losing state.
  static void setTheme(InAppWebViewInspectorTheme theme) {
    if (!isInitialized) {
      return;
    }
    instance.updateConfig(instance.config.copyWith(theme: theme));
  }

  /// Updates the UI [localizations] of all mounted inspector overlays and
  /// panels at runtime without losing state.
  static void setLocalizations(
    InAppWebViewInspectorLocalizations localizations,
  ) {
    if (!isInitialized) {
      return;
    }
    instance.updateConfig(
      instance.config.copyWith(localizations: localizations),
    );
  }

  /// Clear all captured network request logs.
  static void clearNetworkLogs() {
    if (!isInitialized) {
      return;
    }
    instance.clearNetworkLogs();
  }

  /// Whether interactive HTML element pick mode is currently active.
  static bool get isElementPickerActive =>
      isInitialized ? instance.isElementPickerActive : false;

  /// Starts interactive HTML element pick mode on [webViewId] (or active WebView).
  static Future<bool> startElementPicker({String? webViewId}) async {
    if (!isInitialized) {
      return false;
    }
    return instance.startElementPicker(webViewId: webViewId);
  }

  /// Stops interactive HTML element pick mode.
  static Future<bool> stopElementPicker({bool clearHighlight = false}) async {
    if (!isInitialized) {
      return false;
    }
    return instance.stopElementPicker(clearHighlight: clearHighlight);
  }

  /// Removes the Box Model highlight overlay from the active WebView.
  static Future<bool> clearElementHighlight() async {
    if (!isInitialized) {
      return false;
    }
    return instance.clearElementHighlight();
  }
}

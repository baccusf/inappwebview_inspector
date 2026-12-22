part of 'inappwebview_inspector_impl.dart';

/// Network monitoring logs, JS hook installation, and auto-start state.
mixin _InspectorNetworkMixin on _InAppWebViewInspectorStateBase
    implements InAppWebViewInspectorInterface {
  final List<InAppWebViewInspectorNetworkLog> _networkLogs = [];
  final Set<String> _networkEnabledWebViews = <String>{};
  final Set<String> _networkPausedWebViews = <String>{};
  bool _isNetworkAutoStartEnabled = false;

  final StreamController<List<InAppWebViewInspectorNetworkLog>>
      _networkLogsController =
      StreamController<List<InAppWebViewInspectorNetworkLog>>.broadcast();
  final StreamController<bool> _networkAutoStartController =
      StreamController<bool>.broadcast();

  @override
  Stream<List<InAppWebViewInspectorNetworkLog>> get networkLogsStream =>
      _networkLogsController.stream;

  @override
  Stream<bool> get isNetworkAutoStartEnabledStream =>
      _networkAutoStartController.stream;

  @override
  List<InAppWebViewInspectorNetworkLog> get networkLogs =>
      List.unmodifiable(_networkLogs);

  @override
  bool get isNetworkAutoStartEnabled => _isNetworkAutoStartEnabled;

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

  void _trimNetworkLogsToConfigLimit() {
    if (_networkLogs.length > _config.maxNetworkLogCount) {
      _networkLogs.removeRange(_config.maxNetworkLogCount, _networkLogs.length);
      _safeAdd(
        _networkLogsController,
        List<InAppWebViewInspectorNetworkLog>.unmodifiable(_networkLogs),
      );
    }
  }

  void _disposeNetworkControllers() {
    _networkLogsController.close();
    _networkAutoStartController.close();
  }
}

import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'inappwebview_inspector_element_info.dart';
import 'inappwebview_inspector_interface.dart';
import 'inappwebview_inspector_network_log.dart';

/// Future-proof abstract base class implementing [InAppWebViewInspectorInterface]
/// with safe default no-op implementations.
///
/// Custom inspector subclasses and test fakes should `extends` this class rather
/// than directly `implements InAppWebViewInspectorInterface` so minor version
/// additions never break custom implementations.
abstract class InAppWebViewInspectorBase
    implements InAppWebViewInspectorInterface {
  @override
  void registerWebView(
    String id,
    InAppWebViewController controller,
    String url, {
    bool? enableNetworkMonitoring,
  }) {}

  @override
  void unregisterWebView(String id) {}

  @override
  void setActiveWebView(String id) {}

  @override
  void setWebViewVisibility(String id, bool isVisible) {}

  @override
  void updateWebViewUrl(String id, String url) {}

  @override
  void addConsoleLog(String webViewId, ConsoleMessage message) {}

  @override
  void addConsoleLogs(String webViewId, List<ConsoleMessage> messages) {}

  @override
  void addCustomConsoleLog(InAppWebViewInspectorConsoleMessage message) {}

  @override
  void addCustomConsoleLogs(
    List<InAppWebViewInspectorConsoleMessage> messages,
  ) {}

  @override
  Future<void> executeScript(String script) async {}

  @override
  void clearConsoleLogs() {}

  @override
  void addNetworkLog(InAppWebViewInspectorNetworkLog log) {}

  @override
  void clearNetworkLogs() {}

  @override
  bool isNetworkMonitoringEnabledFor(String webViewId) => false;

  @override
  Future<bool> enableNetworkMonitoringForWebView(String webViewId) async =>
      false;

  @override
  Future<bool> disableNetworkMonitoringForWebView(String webViewId) async =>
      false;

  @override
  bool get isNetworkAutoStartEnabled => false;

  @override
  void setNetworkAutoStart(bool enabled) {}

  @override
  bool get isElementPickerActive => false;

  @override
  InAppWebViewInspectorElementInfo? get selectedElement => null;

  @override
  Future<bool> startElementPicker({String? webViewId}) async => false;

  @override
  Future<bool> stopElementPicker({bool clearHighlight = false}) async => false;

  @override
  Future<bool> clearElementHighlight() async => false;

  @override
  Future<InAppWebViewInspectorElementInfo?> selectRelativeElement(
    InAppWebViewInspectorElementDirection direction, {
    int? childIndex,
  }) async =>
      null;

  @override
  Future<InAppWebViewInspectorElementInfo?>
      toggleSelectedElementVisibility() async => null;

  @override
  Future<InAppWebViewInspectorElementInfo?> deleteSelectedElement() async =>
      null;

  @override
  Future<InAppWebViewInspectorElementInfo?> undoElementDelete() async => null;

  @override
  Future<InAppWebViewInspectorElementInfo?> duplicateSelectedElement() async =>
      null;

  @override
  Future<InAppWebViewInspectorElementInfo?> setSelectedElementText(
    String text,
  ) async =>
      null;

  @override
  Future<InAppWebViewInspectorElementInfo?> setSelectedElementAttribute(
    String name,
    String value,
  ) async =>
      null;

  @override
  Future<InAppWebViewInspectorElementInfo?> removeSelectedElementAttribute(
    String name,
  ) async =>
      null;

  @override
  Future<InAppWebViewInspectorElementInfo?> setSelectedElementStyle(
    String property,
    String value,
  ) async =>
      null;

  @override
  Future<InAppWebViewInspectorElementInfo?> insertChildHtmlIntoSelectedElement(
    String html,
  ) async =>
      null;

  @override
  List<InAppWebViewInspectorConsoleMessage> get consoleLogs => const [];

  @override
  List<InAppWebViewInspectorNetworkLog> get networkLogs => const [];

  @override
  String get activeWebViewId => '';

  @override
  Map<String, InAppWebViewInspectorInstance> get webViews => const {};

  @override
  bool get isInspectorVisible => false;

  @override
  bool get isInspectorEnabled => false;

  @override
  void toggleInspectorVisibility() {}

  @override
  void showInspector() {}

  @override
  void hideInspector() {}

  @override
  void enableInspector() {}

  @override
  void disableInspector() {}

  @override
  void toggleInspectorEnabled() {}

  @override
  InAppWebViewInspectorConfig get config =>
      InAppWebViewInspectorConfig.defaultConfig;

  @override
  void updateConfig(InAppWebViewInspectorConfig config) {}

  @override
  Stream<InAppWebViewInspectorConfig> get configStream =>
      const Stream<InAppWebViewInspectorConfig>.empty();

  @override
  Stream<List<InAppWebViewInspectorConsoleMessage>> get consoleLogsStream =>
      const Stream<List<InAppWebViewInspectorConsoleMessage>>.empty();

  @override
  Stream<List<InAppWebViewInspectorNetworkLog>> get networkLogsStream =>
      const Stream<List<InAppWebViewInspectorNetworkLog>>.empty();

  @override
  Stream<bool> get isNetworkAutoStartEnabledStream =>
      const Stream<bool>.empty();

  @override
  Stream<String> get activeWebViewIdStream => const Stream<String>.empty();

  @override
  Stream<bool> get isInspectorVisibleStream => const Stream<bool>.empty();

  @override
  Stream<bool> get isInspectorEnabledStream => const Stream<bool>.empty();

  @override
  Stream<Map<String, InAppWebViewInspectorInstance>> get webViewsStream =>
      const Stream<Map<String, InAppWebViewInspectorInstance>>.empty();

  @override
  Stream<bool> get isElementPickerActiveStream => const Stream<bool>.empty();

  @override
  Stream<InAppWebViewInspectorElementInfo?> get selectedElementStream =>
      const Stream<InAppWebViewInspectorElementInfo?>.empty();

  @override
  void dispose() {}
}

import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'inappwebview_inspector.dart';

/// Zero-wrapper extension methods on [InAppWebViewController] for streamlined
/// integration with [InAppWebViewInspector].
extension InAppWebViewControllerInspectorExtension on InAppWebViewController {
  /// Registers this controller with [InAppWebViewInspector] and remembers its
  /// identifier via a weak reference so subsequent calls do not need to repeat
  /// the ID.
  ///
  /// If [id] is omitted or empty, a unique identifier (`webview_1`, `webview_2`,
  /// ...) is generated automatically. Pass [enableNetworkMonitoring] to
  /// override global auto-start for this WebView. Returns the resolved WebView ID.
  String registerInspector({
    String? id,
    String url = '',
    bool? enableNetworkMonitoring,
  }) {
    final resolvedId = (id != null && id.isNotEmpty)
        ? id
        : InAppWebViewInspector.nextAutoWebViewId();
    InAppWebViewInspector.registerWebView(
      resolvedId,
      this,
      url,
      enableNetworkMonitoring: enableNetworkMonitoring,
    );
    return resolvedId;
  }

  /// Updates the URL of this registered WebView in [InAppWebViewInspector].
  ///
  /// Accepts [WebUri], [Uri], or [String] values and safely no-ops when [url]
  /// is null or the controller is not registered.
  void updateInspectorUrl(Object? url) {
    if (url == null) {
      return;
    }
    final id = InAppWebViewInspector.getRegisteredWebViewId(this);
    if (id == null) {
      return;
    }
    InAppWebViewInspector.updateWebViewUrl(id, url.toString());
  }

  /// Forwards a [ConsoleMessage] from this registered WebView to
  /// [InAppWebViewInspector].
  void logInspectorConsole(ConsoleMessage consoleMessage) {
    final id = InAppWebViewInspector.getRegisteredWebViewId(this);
    if (id == null) {
      return;
    }
    InAppWebViewInspector.addConsoleLog(id, consoleMessage);
  }

  /// Updates the visibility state of this registered WebView in
  /// [InAppWebViewInspector].
  void setInspectorVisibility(bool isVisible) {
    final id = InAppWebViewInspector.getRegisteredWebViewId(this);
    if (id == null) {
      return;
    }
    InAppWebViewInspector.setWebViewVisibility(id, isVisible);
  }

  /// Unregisters this WebView from [InAppWebViewInspector] and clears its weak
  /// ID association.
  void unregisterInspector() {
    InAppWebViewInspector.unregisterController(this);
  }

  /// The inspector WebView ID currently associated with this controller, if any.
  String? get inspectorWebViewId =>
      InAppWebViewInspector.getRegisteredWebViewId(this);
}

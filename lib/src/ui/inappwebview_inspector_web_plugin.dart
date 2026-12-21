import 'package:flutter_web_plugins/flutter_web_plugins.dart';

/// Web plugin registrant for `inappwebview_inspector`.
///
/// Pointer interception on Web is implemented directly via
/// `HtmlElementView.fromTagName` in
/// `inappwebview_inspector_pointer_barrier_web.dart`.
class InAppWebViewInspectorWebPlugin {
  /// No-op registration entry point invoked by Flutter's web plugin registrant.
  static void registerWith(Registrar registrar) {}
}

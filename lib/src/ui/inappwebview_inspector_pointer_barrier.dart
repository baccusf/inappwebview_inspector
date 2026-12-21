import 'package:flutter/widgets.dart';
import 'inappwebview_inspector_pointer_barrier_stub.dart'
    if (dart.library.js_interop) 'inappwebview_inspector_pointer_barrier_web.dart';

/// Signature for wrapping floating inspector overlay shells with a custom
/// pointer-interception widget.
typedef InAppWebViewInspectorOverlayWrapper = Widget Function(
  BuildContext context,
  Widget child,
);

/// Dart-only plugin registrant for platforms that do not require native
/// pointer-interception code (Android, macOS, Windows).
class InAppWebViewInspectorPluginRegistrant {
  /// No-op registration entry point invoked by Flutter's Dart plugin registrant.
  static void registerWith() {}
}

/// Platform-aware pointer barrier for floating inspector overlay shells.
///
/// - When [overlayWrapper] is provided, it wraps [child] directly.
/// - On iOS, renders a transparent native `UIView` via `UiKitView` behind
///   [child] (registered by `InAppWebViewInspectorPlugin`) so touches and
///   scroll gestures never bleed through to an underlying `WKWebView`.
/// - On Web, renders an invisible `HtmlElementView` `div` behind [child] so
///   pointer events are not swallowed by underlying `iframe` elements.
/// - On Android, macOS, Windows, and Linux, renders [child] directly.
class InAppWebViewInspectorPointerBarrier extends StatelessWidget {
  final Widget child;
  final InAppWebViewInspectorOverlayWrapper? overlayWrapper;

  const InAppWebViewInspectorPointerBarrier({
    super.key,
    required this.child,
    this.overlayWrapper,
  });

  @override
  Widget build(BuildContext context) {
    final wrapper = overlayWrapper;
    if (wrapper != null) {
      return wrapper(context, child);
    }
    return buildPlatformPointerBarrier(child: child);
  }
}

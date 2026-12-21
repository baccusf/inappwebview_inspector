import 'package:flutter/widgets.dart';
import '../core/inappwebview_inspector.dart';

/// Wraps any small UI element (such as an app logo, version label, or AppBar
/// title) to trigger the WebView Inspector after [tapCount] rapid taps within
/// [window].
///
/// This trigger is intentionally independent of `InAppWebView` so you never need
/// to wrap your WebView widget.
class InAppWebViewInspectorGestureTrigger extends StatefulWidget {
  /// Child widget that receives the multi-tap gesture.
  final Widget child;

  /// Number of taps required within [window] to trigger the inspector.
  final int tapCount;

  /// Rolling time window during which [tapCount] taps must occur.
  final Duration window;

  /// Whether the gesture trigger is active. Set to `false` in release builds
  /// to pass taps through with zero inspector side effects.
  final bool enabled;

  /// Optional custom action when triggered. Defaults to
  /// [InAppWebViewInspector.toggle].
  final VoidCallback? onTriggered;

  /// Optional clock override for deterministic unit testing.
  final DateTime Function()? now;

  /// Hit test behavior passed to the underlying [GestureDetector].
  final HitTestBehavior behavior;

  const InAppWebViewInspectorGestureTrigger({
    super.key,
    required this.child,
    this.tapCount = 5,
    this.window = const Duration(seconds: 2),
    this.enabled = true,
    this.onTriggered,
    this.now,
    this.behavior = HitTestBehavior.opaque,
  });

  @override
  State<InAppWebViewInspectorGestureTrigger> createState() =>
      _InAppWebViewInspectorGestureTriggerState();
}

class _InAppWebViewInspectorGestureTriggerState
    extends State<InAppWebViewInspectorGestureTrigger> {
  final List<DateTime> _tapTimestamps = [];

  void _handleTap() {
    if (!widget.enabled) {
      return;
    }

    final requiredTaps = widget.tapCount < 1 ? 1 : widget.tapCount;
    final currentTime = (widget.now ?? DateTime.now)();
    final cutoff = currentTime.subtract(widget.window);

    _tapTimestamps.removeWhere((ts) => ts.isBefore(cutoff));
    _tapTimestamps.add(currentTime);

    if (_tapTimestamps.length >= requiredTaps) {
      _tapTimestamps.clear();
      final callback = widget.onTriggered;
      if (callback != null) {
        callback();
      } else {
        InAppWebViewInspector.toggle();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      return widget.child;
    }
    return GestureDetector(
      behavior: widget.behavior,
      onTap: _handleTap,
      child: widget.child,
    );
  }
}

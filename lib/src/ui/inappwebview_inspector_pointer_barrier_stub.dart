import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Native iOS [UiKitView] viewType registered by `InAppWebViewInspectorPlugin`.
const String kInspectorIosPointerBarrierViewType =
    'inappwebview_inspector/pointer_barrier';

/// Platform pointer barrier for non-Web platforms.
///
/// - On iOS, renders a transparent native `UIView` via [UiKitView] behind
///   [child] so UIKit hit-testing stops touches and scroll gestures from
///   bleeding through to underlying `WKWebView` instances.
/// - On Android, macOS, Windows, and Linux, returns [child] directly.
Widget buildPlatformPointerBarrier({required Widget child}) {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        const Positioned.fill(
          child: UiKitView(
            viewType: kInspectorIosPointerBarrierViewType,
            creationParamsCodec: StandardMessageCodec(),
          ),
        ),
        child,
      ],
    );
  }
  return child;
}

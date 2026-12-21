import Flutter
import UIKit

/// Flutter iOS plugin registering a transparent native `UIView` platform view
/// used to intercept touches and scroll gestures above underlying `WKWebView`
/// instances.
public class InAppWebViewInspectorPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    registrar.register(
      InAppWebViewInspectorPointerBarrierFactory(),
      withId: "inappwebview_inspector/pointer_barrier"
    )
  }
}

private class InAppWebViewInspectorPointerBarrierFactory: NSObject, FlutterPlatformViewFactory {
  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    return InAppWebViewInspectorPointerBarrierView(frame: frame)
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }
}

private class InAppWebViewInspectorPointerBarrierView: NSObject, FlutterPlatformView {
  private let barrierView: UIView

  init(frame: CGRect) {
    barrierView = UIView(frame: frame)
    barrierView.backgroundColor = .clear
    super.init()
  }

  func view() -> UIView {
    return barrierView
  }
}

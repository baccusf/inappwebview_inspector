import 'dart:js_interop';
import 'package:flutter/widgets.dart';

extension type _JsEvent._(JSObject _) implements JSObject {
  external void preventDefault();
}

extension type _JsHtmlElement._(JSObject _) implements JSObject {
  external void addEventListener(String type, JSFunction listener);
}

/// Web pointer barrier using an invisible [HtmlElementView] `div` so pointer
/// events on inspector overlays are not swallowed by underlying `iframe` /
/// `HtmlElementView` elements.
Widget buildPlatformPointerBarrier({required Widget child}) {
  return Stack(
    alignment: Alignment.center,
    children: <Widget>[
      Positioned.fill(
        child: HtmlElementView.fromTagName(
          tagName: 'div',
          isVisible: false,
          onElementCreated: (Object element) {
            final jsElement = element as _JsHtmlElement;
            jsElement.addEventListener(
              'mousedown',
              ((_JsEvent event) {
                event.preventDefault();
              }).toJS,
            );
          },
        ),
      ),
      child,
    ],
  );
}

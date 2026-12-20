// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../utils/inappwebview_inspector_constants.dart';

/// Compact draggable minimal inspector view with status indicator dots.
class InAppWebViewInspectorMinimalView extends StatelessWidget {
  final Offset position;
  final Size size;
  final bool hasActiveWebViews;
  final bool hasConsoleErrors;
  final GestureDragStartCallback onPanStart;
  final GestureDragUpdateCallback onPanUpdate;
  final GestureDragEndCallback onPanEnd;
  final VoidCallback onRestore;

  const InAppWebViewInspectorMinimalView({
    super.key,
    required this.position,
    required this.size,
    required this.hasActiveWebViews,
    required this.hasConsoleErrors,
    required this.onPanStart,
    required this.onPanUpdate,
    required this.onPanEnd,
    required this.onRestore,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          left: position.dx,
          top: position.dy,
          child: SizedBox(
            width: size.width,
            height: size.height,
            child: GestureDetector(
              onPanStart: onPanStart,
              onPanUpdate: onPanUpdate,
              onPanEnd: onPanEnd,
              child: GestureDetector(
                onTap: onRestore,
                child: Material(
                  elevation: InAppWebViewInspectorConstants.defaultElevation,
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    width: size.width,
                    height: size.height,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(
                        alpha: InAppWebViewInspectorConstants.backgroundAlpha,
                      ),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.grey.shade600),
                    ),
                    child: Center(
                      child: Stack(
                        children: [
                          const Icon(
                            Icons.web,
                            color: Colors.white,
                            size: InAppWebViewInspectorConstants.webIconSize,
                          ),
                          if (hasActiveWebViews)
                            Positioned(
                              right: 0,
                              top: 0,
                              child: Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: Colors.green,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          if (hasConsoleErrors)
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'inappwebview_inspector_pointer_barrier.dart';
import 'inappwebview_inspector_theme.dart';

/// Compact draggable pill-shaped minimal inspector view with status and error
/// count indicators.
class InAppWebViewInspectorMinimalView extends StatelessWidget {
  final Offset position;
  final Size size;
  final bool hasActiveWebViews;
  final bool hasConsoleErrors;
  final int errorCount;
  final GestureDragStartCallback onPanStart;
  final GestureDragUpdateCallback onPanUpdate;
  final GestureDragEndCallback onPanEnd;
  final VoidCallback onRestore;
  final InAppWebViewInspectorTheme theme;
  final InAppWebViewInspectorOverlayWrapper? overlayWrapper;

  const InAppWebViewInspectorMinimalView({
    super.key,
    required this.position,
    required this.size,
    required this.hasActiveWebViews,
    required this.hasConsoleErrors,
    this.errorCount = 0,
    required this.onPanStart,
    required this.onPanUpdate,
    required this.onPanEnd,
    required this.onRestore,
    this.theme = InAppWebViewInspectorTheme.dark,
    this.overlayWrapper,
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
            child: InAppWebViewInspectorPointerBarrier(
              overlayWrapper: overlayWrapper,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onRestore,
                onLongPressStart: (_) {},
                onPanStart: onPanStart,
                onPanUpdate: onPanUpdate,
                onPanEnd: onPanEnd,
                child: Container(
                  width: size.width,
                  height: size.height,
                  decoration: BoxDecoration(
                    color: theme.surface.withValues(alpha: theme.opacity),
                    borderRadius: BorderRadius.circular(size.height / 2),
                    border: Border.all(
                      color: hasConsoleErrors ? theme.errorColor : theme.border,
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.28),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Icon(
                            Icons.web,
                            color: theme.accent,
                            size: 18,
                          ),
                          if (hasActiveWebViews)
                            Positioned(
                              right: -2,
                              top: -2,
                              child: Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: theme.logColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (hasConsoleErrors) ...[
                        const SizedBox(width: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: theme.errorColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            errorCount > 99
                                ? '99+'
                                : '${errorCount > 0 ? errorCount : '!'}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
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

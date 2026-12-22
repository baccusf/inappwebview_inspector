import 'dart:async';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import '../core/inappwebview_inspector.dart';
import '../core/inappwebview_inspector_factory.dart';
import '../core/inappwebview_inspector_interface.dart';
import '../core/inappwebview_inspector_network_log.dart';
import 'inappwebview_inspector_localization_wrapper.dart';
import 'inappwebview_inspector_pointer_barrier.dart';
import 'inappwebview_inspector_theme.dart';

/// Draggable, edge-snapping floating debug button that toggles the WebView
/// Inspector and displays a live badge of console + network error counts.
class InAppWebViewInspectorFloatingButton extends StatefulWidget {
  final InAppWebViewInspectorInterface? inspector;
  final InAppWebViewInspectorTheme? theme;
  final VoidCallback? onPressed;
  final Alignment initialAlignment;
  final InAppWebViewInspectorOverlayWrapper? overlayWrapper;

  const InAppWebViewInspectorFloatingButton({
    super.key,
    this.inspector,
    this.theme,
    this.onPressed,
    this.initialAlignment = Alignment.bottomRight,
    this.overlayWrapper,
  });

  @override
  State<InAppWebViewInspectorFloatingButton> createState() =>
      _InAppWebViewInspectorFloatingButtonState();
}

class _InAppWebViewInspectorFloatingButtonState
    extends State<InAppWebViewInspectorFloatingButton> {
  static const double _buttonSize = 46.0;
  static const double _edgeMargin = 12.0;

  Offset? _position;
  bool _isDragging = false;
  int _consoleErrorCount = 0;
  int _networkErrorCount = 0;
  InAppWebViewInspectorConfig? _config;

  StreamSubscription<List<InAppWebViewInspectorConsoleMessage>>?
      _consoleLogsSub;
  StreamSubscription<List<InAppWebViewInspectorNetworkLog>>? _networkLogsSub;
  StreamSubscription<InAppWebViewInspectorConfig>? _configSub;

  InAppWebViewInspectorInterface? get _resolvedInspector {
    if (widget.inspector != null) {
      return widget.inspector;
    }
    if (InAppWebViewInspectorService.isRegistered) {
      return InAppWebViewInspectorService.inspector;
    }
    return null;
  }

  InAppWebViewInspectorTheme get _theme {
    if (widget.theme != null) {
      return widget.theme!;
    }
    return _config?.theme ??
        _resolvedInspector?.config.theme ??
        InAppWebViewInspectorTheme.dark;
  }

  InAppWebViewInspectorOverlayWrapper? get _overlayWrapper =>
      widget.overlayWrapper ??
      _config?.overlayWrapper ??
      _resolvedInspector?.config.overlayWrapper;

  @override
  void initState() {
    super.initState();
    _subscribeToErrors();
  }

  void _subscribeToErrors() {
    final inspector = _resolvedInspector;
    if (inspector == null) {
      return;
    }

    _consoleErrorCount = _countConsoleErrors(inspector.consoleLogs);
    _networkErrorCount = _countNetworkErrors(inspector.networkLogs);
    _config = inspector.config;

    _consoleLogsSub = inspector.consoleLogsStream.listen((logs) {
      if (mounted) {
        setState(() {
          _consoleErrorCount = _countConsoleErrors(logs);
        });
      }
    });

    _networkLogsSub = inspector.networkLogsStream.listen((logs) {
      if (mounted) {
        setState(() {
          _networkErrorCount = _countNetworkErrors(logs);
        });
      }
    });

    _configSub = inspector.configStream.listen((config) {
      if (mounted) {
        setState(() {
          _config = config;
        });
      }
    });
  }

  int _countConsoleErrors(List<InAppWebViewInspectorConsoleMessage> logs) {
    return logs.where((l) => l.level == ConsoleMessageLevel.ERROR).length;
  }

  int _countNetworkErrors(List<InAppWebViewInspectorNetworkLog> logs) {
    return logs.where((l) => l.isError).length;
  }

  Offset _resolveInitialPosition(Size screenSize, EdgeInsets safePadding) {
    final minX = safePadding.left + _edgeMargin;
    final maxX =
        (screenSize.width - safePadding.right - _buttonSize - _edgeMargin)
            .clamp(minX, double.infinity);
    final minY = safePadding.top + _edgeMargin;
    final maxY =
        (screenSize.height - safePadding.bottom - _buttonSize - _edgeMargin)
            .clamp(minY, double.infinity);

    final normalizedX = (widget.initialAlignment.x + 1.0) / 2.0;
    final normalizedY = (widget.initialAlignment.y + 1.0) / 2.0;

    return Offset(
      minX + (maxX - minX) * normalizedX,
      minY + (maxY - minY) * normalizedY,
    );
  }

  Offset _clampPosition(Offset raw, Size screenSize, EdgeInsets safePadding) {
    final minX = safePadding.left + _edgeMargin;
    final maxX =
        (screenSize.width - safePadding.right - _buttonSize - _edgeMargin)
            .clamp(minX, double.infinity);
    final minY = safePadding.top + _edgeMargin;
    final maxY =
        (screenSize.height - safePadding.bottom - _buttonSize - _edgeMargin)
            .clamp(minY, double.infinity);

    return Offset(
      raw.dx.clamp(minX, maxX).toDouble(),
      raw.dy.clamp(minY, maxY).toDouble(),
    );
  }

  Offset _snapToEdge(Offset current, Size screenSize, EdgeInsets safePadding) {
    final minX = safePadding.left + _edgeMargin;
    final maxX =
        (screenSize.width - safePadding.right - _buttonSize - _edgeMargin)
            .clamp(minX, double.infinity);
    final centerX = current.dx + _buttonSize / 2;
    final snappedX = centerX < screenSize.width / 2 ? minX : maxX;
    return _clampPosition(
      Offset(snappedX, current.dy),
      screenSize,
      safePadding,
    );
  }

  @override
  void dispose() {
    _consoleLogsSub?.cancel();
    _networkLogsSub?.cancel();
    _configSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenSize = mediaQuery.size;
    final safePadding = mediaQuery.padding;
    final theme = _theme;
    final totalErrors = _consoleErrorCount + _networkErrorCount;

    final currentPos = _clampPosition(
      _position ?? _resolveInitialPosition(screenSize, safePadding),
      screenSize,
      safePadding,
    );

    return Positioned(
      left: currentPos.dx,
      top: currentPos.dy,
      child: ensureInspectorLocalizations(
        context,
        InAppWebViewInspectorPointerBarrier(
          overlayWrapper: _overlayWrapper,
          child: Material(
            color: Colors.transparent,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onLongPressStart: (_) {},
              onTap: () {
                final callback = widget.onPressed;
                if (callback != null) {
                  callback();
                } else {
                  InAppWebViewInspector.toggle();
                }
              },
              onPanStart: (_) {
                setState(() {
                  _isDragging = true;
                  _position = currentPos;
                });
              },
              onPanUpdate: (details) {
                setState(() {
                  _position = _clampPosition(
                    (_position ?? currentPos) + details.delta,
                    screenSize,
                    safePadding,
                  );
                });
              },
              onPanEnd: (_) {
                setState(() {
                  _isDragging = false;
                  _position = _snapToEdge(
                    _position ?? currentPos,
                    screenSize,
                    safePadding,
                  );
                });
              },
              child: AnimatedScale(
                scale: _isDragging ? 1.08 : 1.0,
                duration: const Duration(milliseconds: 120),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: _buttonSize,
                      height: _buttonSize,
                      decoration: BoxDecoration(
                        color: theme.surfaceElevated.withValues(alpha: 0.96),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color:
                              totalErrors > 0 ? theme.errorColor : theme.accent,
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.28),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.bug_report,
                        color:
                            totalErrors > 0 ? theme.errorColor : theme.accent,
                        size: 22,
                      ),
                    ),
                    if (totalErrors > 0)
                      Positioned(
                        right: -3,
                        top: -3,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1.5,
                          ),
                          constraints: const BoxConstraints(minWidth: 18),
                          decoration: BoxDecoration(
                            color: theme.errorColor,
                            borderRadius: BorderRadius.circular(10),
                            border:
                                Border.all(color: theme.surface, width: 1.2),
                          ),
                          child: Text(
                            totalErrors > 99 ? '99+' : '$totalErrors',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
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
    );
  }
}

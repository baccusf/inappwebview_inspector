import 'dart:async';
import 'dart:math' as math;
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import '../core/inappwebview_inspector_factory.dart';
import '../core/inappwebview_inspector_interface.dart';
import '../utils/inappwebview_inspector_constants.dart';
import 'inappwebview_inspector_header_widget.dart';
import 'inappwebview_inspector_localization_wrapper.dart';
import 'inappwebview_inspector_minimal_view.dart';
import 'inappwebview_inspector_overlay_manager.dart';
import 'inappwebview_inspector_panel.dart';
import 'inappwebview_inspector_pick_banner.dart';
import 'inappwebview_inspector_pointer_barrier.dart';
import 'inappwebview_inspector_theme.dart';

/// Size calculation helper extension for inspector size modes.
extension InAppWebViewInspectorSizeModeExtension
    on InAppWebViewInspectorSizeMode {
  /// Get the size for this mode clamped safely to available screen bounds.
  Size getSize(Size? maximizedSize, double screenWidth) {
    final maxAllowedWidth = screenWidth > 0
        ? screenWidth
        : InAppWebViewInspectorConstants.defaultWidgetWidth;
    final minWidth = math.min(
      InAppWebViewInspectorConstants.defaultWidgetWidth,
      maxAllowedWidth,
    );
    final preferredWidth =
        screenWidth * InAppWebViewInspectorConstants.widgetScreenRatio;
    final width = preferredWidth.clamp(minWidth, maxAllowedWidth).toDouble();

    final maxAllowedHeight = maximizedSize != null && maximizedSize.height > 0
        ? maximizedSize.height
        : InAppWebViewInspectorConstants.defaultWidgetHeight;
    final mediumHeight = math.min(
      InAppWebViewInspectorConstants.defaultWidgetHeight,
      maxAllowedHeight,
    );

    switch (this) {
      case InAppWebViewInspectorSizeMode.minimal:
        return Size(
          math.min(72.0, maxAllowedWidth),
          math.min(36.0, maxAllowedHeight),
        );
      case InAppWebViewInspectorSizeMode.medium:
        return Size(width, mediumHeight);
      case InAppWebViewInspectorSizeMode.maximized:
        return maximizedSize != null &&
                maximizedSize.width > 0 &&
                maximizedSize.height > 0
            ? maximizedSize
            : Size(width, mediumHeight);
    }
  }
}

/// Draggable, resizable floating WebView inspector overlay widget wrapping
/// [InAppWebViewInspectorPanel].
class InAppWebViewInspectorWidget extends StatefulWidget {
  final InAppWebViewInspectorInterface? inspector;
  final InAppWebViewInspectorConfig? config;
  final InAppWebViewInspectorTheme? theme;
  final InAppWebViewInspectorOverlayWrapper? overlayWrapper;

  const InAppWebViewInspectorWidget({
    super.key,
    this.inspector,
    this.config,
    this.theme,
    this.overlayWrapper,
  });

  @override
  State<InAppWebViewInspectorWidget> createState() =>
      _InAppWebViewInspectorWidgetState();
}

class _InAppWebViewInspectorWidgetState
    extends State<InAppWebViewInspectorWidget> {
  late InAppWebViewInspectorInterface _inspector;
  late InAppWebViewInspectorConfig _config;

  final GlobalKey<InAppWebViewInspectorPanelState> _panelKey =
      GlobalKey<InAppWebViewInspectorPanelState>();

  Offset _position = const Offset(
    InAppWebViewInspectorConstants.defaultPositionX,
    InAppWebViewInspectorConstants.defaultPositionY,
  );
  Size _size = const Size(
    InAppWebViewInspectorConstants.defaultWidgetWidth,
    InAppWebViewInspectorConstants.defaultWidgetHeight,
  );
  bool _isDragging = false;
  InAppWebViewInspectorSizeMode _sizeMode =
      InAppWebViewInspectorSizeMode.medium;
  InAppWebViewInspectorSizeMode _previousSizeMode =
      InAppWebViewInspectorSizeMode.medium;
  Size _maximizedSize = Size.zero;
  Size _safeAreaSize = Size.zero;

  StreamSubscription<List<InAppWebViewInspectorConsoleMessage>>?
      _consoleLogsSubscription;
  StreamSubscription<bool>? _visibilitySubscription;
  StreamSubscription<Map<String, InAppWebViewInspectorInstance>>?
      _webViewsSubscription;
  StreamSubscription<bool>? _elementPickerActiveSubscription;
  StreamSubscription<InAppWebViewInspectorConfig>? _configSubscription;

  bool _isInspectorVisible = false;
  bool _isElementPickerActive = false;
  int _errorCount = 0;
  bool _hasActiveWebViews = false;
  bool _isManualWidget = false;

  InAppWebViewInspectorTheme get _theme => widget.theme ?? _config.theme;

  InAppWebViewInspectorOverlayWrapper? get _overlayWrapper =>
      widget.overlayWrapper ?? _config.overlayWrapper;

  @override
  void initState() {
    super.initState();
    _isManualWidget = !InAppWebViewInspectorOverlayManager.isOverlayManagedKey(
      widget.key,
    );
    if (_isManualWidget) {
      InAppWebViewInspectorOverlayManager.registerManualWidget();
    }
    _initializeInspector();
    _subscribeToStreams();
  }

  @override
  void didUpdateWidget(covariant InAppWebViewInspectorWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config != widget.config) {
      _config = widget.config ?? _inspector.config;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final screenSize = MediaQuery.of(context).size;
    final safeArea = MediaQuery.of(context).padding;

    final availableWidth = screenSize.width;
    final availableHeight = screenSize.height - safeArea.top - safeArea.bottom;

    _maximizedSize = Size(availableWidth, availableHeight);
    _size = _sizeMode.getSize(_maximizedSize, screenSize.width);
  }

  void _initializeInspector() {
    if (widget.inspector != null) {
      _inspector = widget.inspector!;
      _config = widget.config ?? _inspector.config;
    } else if (InAppWebViewInspectorService.isRegistered) {
      _inspector = InAppWebViewInspectorService.inspector;
      _config = widget.config ?? _inspector.config;
    } else {
      if (widget.config != null) {
        InAppWebViewInspectorFactory.initialize(config: widget.config);
        _config = widget.config!;
      } else {
        _config = InAppWebViewInspectorConfig.defaultConfig;
      }
      _inspector = InAppWebViewInspectorFactory.getInstance();
      InAppWebViewInspectorService.register(_inspector);
    }
  }

  void _subscribeToStreams() {
    _consoleLogsSubscription = _inspector.consoleLogsStream.listen((logs) {
      if (mounted) {
        setState(() {
          _errorCount = logs
              .where((log) => log.level == ConsoleMessageLevel.ERROR)
              .length;
        });
      }
    });

    _visibilitySubscription = _inspector.isInspectorVisibleStream.listen((
      visible,
    ) {
      if (mounted) {
        setState(() {
          _isInspectorVisible = visible;
        });
      }
    });

    _webViewsSubscription = _inspector.webViewsStream.listen((webViews) {
      if (mounted) {
        setState(() {
          _hasActiveWebViews = webViews.isNotEmpty;
        });
      }
    });

    _elementPickerActiveSubscription =
        _inspector.isElementPickerActiveStream.listen((active) {
      if (!mounted) {
        return;
      }
      final wasActive = _isElementPickerActive;
      setState(() {
        _isElementPickerActive = active;
        if (wasActive &&
            !active &&
            _inspector.selectedElement != null &&
            _sizeMode == InAppWebViewInspectorSizeMode.minimal) {
          _sizeMode = _previousSizeMode;
        }
      });
      if (wasActive && !active && _inspector.selectedElement != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _panelKey.currentState?.selectTab(InAppWebViewInspectorTab.elements);
        });
      }
    });

    _configSubscription = _inspector.configStream.listen((config) {
      if (mounted && widget.config == null) {
        setState(() {
          _config = config;
        });
      }
    });

    _isInspectorVisible = _inspector.isInspectorVisible;
    _isElementPickerActive = _inspector.isElementPickerActive;
    _errorCount = _inspector.consoleLogs
        .where((log) => log.level == ConsoleMessageLevel.ERROR)
        .length;
    _hasActiveWebViews = _inspector.webViews.isNotEmpty;
  }

  void _setSizeMode(InAppWebViewInspectorSizeMode mode) {
    setState(() {
      if (_sizeMode != InAppWebViewInspectorSizeMode.minimal) {
        _previousSizeMode = _sizeMode;
      }

      _sizeMode = mode;
      _size = mode.getSize(_maximizedSize, _safeAreaSize.width);

      if (mode == InAppWebViewInspectorSizeMode.maximized) {
        _position = Offset.zero;
      } else {
        _position = _clampPosition(_position, _size, _safeAreaSize);
      }

      if (mode == InAppWebViewInspectorSizeMode.minimal) {
        _panelKey.currentState?.dismissPopups();
        FocusScope.of(context).unfocus();
      }
    });
  }

  Offset _clampPosition(Offset position, Size widgetSize, Size bounds) {
    final maxX = math.max(0.0, bounds.width - widgetSize.width);
    final maxY = math.max(0.0, bounds.height - widgetSize.height);
    return Offset(
      position.dx.clamp(0.0, maxX).toDouble(),
      position.dy.clamp(0.0, maxY).toDouble(),
    );
  }

  @override
  void dispose() {
    if (_isManualWidget) {
      InAppWebViewInspectorOverlayManager.unregisterManualWidget();
    }
    _consoleLogsSubscription?.cancel();
    _visibilitySubscription?.cancel();
    _webViewsSubscription?.cancel();
    _elementPickerActiveSubscription?.cancel();
    _configSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInspectorVisible) {
      return const SizedBox.shrink();
    }

    final theme = _theme;

    return ensureInspectorLocalizations(
      context,
      SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final safeAreaSize = Size(
              constraints.maxWidth,
              constraints.maxHeight,
            );
            _safeAreaSize = safeAreaSize;

            final targetSize = _sizeMode.getSize(
              safeAreaSize,
              constraints.maxWidth,
            );
            final targetPosition =
                _sizeMode == InAppWebViewInspectorSizeMode.maximized
                    ? Offset.zero
                    : _clampPosition(_position, targetSize, safeAreaSize);

            if (_maximizedSize != safeAreaSize ||
                _size != targetSize ||
                _position != targetPosition) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) {
                  return;
                }
                if (_maximizedSize != safeAreaSize ||
                    _size != targetSize ||
                    _position != targetPosition) {
                  setState(() {
                    _maximizedSize = safeAreaSize;
                    _size = targetSize;
                    _position = targetPosition;
                  });
                }
              });
            }

            if (_isElementPickerActive) {
              return InAppWebViewInspectorPickBanner(
                localizations: _config.localizations,
                theme: theme,
                overlayWrapper: _overlayWrapper,
                onCancel: () {
                  unawaited(
                    _inspector.stopElementPicker(clearHighlight: true),
                  );
                },
              );
            }

            if (_sizeMode == InAppWebViewInspectorSizeMode.minimal) {
              return InAppWebViewInspectorMinimalView(
                position: targetPosition,
                size: targetSize,
                hasActiveWebViews: _hasActiveWebViews,
                hasConsoleErrors: _errorCount > 0,
                errorCount: _errorCount,
                theme: theme,
                overlayWrapper: _overlayWrapper,
                onPanStart: (_) {
                  setState(() {
                    _isDragging = true;
                  });
                },
                onPanUpdate: (details) {
                  if (_isDragging) {
                    setState(() {
                      _position = _clampPosition(
                        _position + details.delta,
                        targetSize,
                        safeAreaSize,
                      );
                    });
                  }
                },
                onPanEnd: (_) {
                  setState(() {
                    _isDragging = false;
                  });
                },
                onRestore: () => _setSizeMode(_previousSizeMode),
              );
            }

            return Stack(
              children: [
                Positioned(
                  left: targetPosition.dx,
                  top: targetPosition.dy,
                  child: SizedBox(
                    width: targetSize.width,
                    height: targetSize.height,
                    child: InAppWebViewInspectorPointerBarrier(
                      overlayWrapper: _overlayWrapper,
                      child: Container(
                        width: targetSize.width,
                        height: targetSize.height,
                        decoration: BoxDecoration(
                          color: theme.surface.withValues(alpha: theme.opacity),
                          borderRadius:
                              BorderRadius.circular(theme.borderRadius),
                          border: Border.all(color: theme.border, width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.32),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.14),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            theme.borderRadius - 1,
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: Column(
                              children: [
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onLongPressStart: (_) {},
                                  onPanStart: (_) {
                                    setState(() {
                                      _isDragging = true;
                                    });
                                    _panelKey.currentState?.dismissPopups();
                                    FocusScope.of(context).unfocus();
                                  },
                                  onPanUpdate: (details) {
                                    if (_isDragging) {
                                      setState(() {
                                        _position = _clampPosition(
                                          _position + details.delta,
                                          targetSize,
                                          safeAreaSize,
                                        );
                                      });
                                    }
                                  },
                                  onPanEnd: (_) {
                                    setState(() {
                                      _isDragging = false;
                                    });
                                  },
                                  child: InAppWebViewInspectorHeaderWidget(
                                    currentSizeMode: _sizeMode,
                                    localizations: _config.localizations,
                                    theme: theme,
                                    onMinimize: () => _setSizeMode(
                                      InAppWebViewInspectorSizeMode.minimal,
                                    ),
                                    onMedium: () => _setSizeMode(
                                      InAppWebViewInspectorSizeMode.medium,
                                    ),
                                    onMaximize: () => _setSizeMode(
                                      InAppWebViewInspectorSizeMode.maximized,
                                    ),
                                    onClose: _inspector.hideInspector,
                                    isElementPickerActive:
                                        _isElementPickerActive,
                                    onInspectElement: _hasActiveWebViews
                                        ? () {
                                            _panelKey.currentState
                                                ?.dismissPopups();
                                            FocusScope.of(context).unfocus();
                                            unawaited(
                                              _inspector.startElementPicker(),
                                            );
                                          }
                                        : null,
                                  ),
                                ),
                                Expanded(
                                  child: Listener(
                                    behavior: HitTestBehavior.opaque,
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () {
                                        FocusScope.of(context).unfocus();
                                      },
                                      onLongPressStart: (_) {},
                                      onVerticalDragStart: (_) {},
                                      onHorizontalDragStart: (_) {},
                                      child: RepaintBoundary(
                                        child: InAppWebViewInspectorPanel(
                                          key: _panelKey,
                                          inspector: _inspector,
                                          config: _config,
                                          theme: theme,
                                          isDragging: _isDragging,
                                          showSurfaceBackground: false,
                                        ),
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
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

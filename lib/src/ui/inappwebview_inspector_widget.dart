import 'dart:async';
import 'dart:math' as math;
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import '../core/inappwebview_inspector_factory.dart';
import '../core/inappwebview_inspector_interface.dart';
import '../services/inappwebview_inspector_script_history.dart';
import '../services/inappwebview_inspector_script_history_manager.dart';
import '../utils/inappwebview_inspector_constants.dart';
import '../utils/inappwebview_inspector_localizations.dart';
import 'inappwebview_inspector_console_input.dart';
import 'inappwebview_inspector_console_output.dart';
import 'inappwebview_inspector_focus_controller.dart';
import 'inappwebview_inspector_header_widget.dart';
import 'inappwebview_inspector_history_popup.dart';
import 'inappwebview_inspector_minimal_view.dart';
import 'inappwebview_inspector_overlay_manager.dart';
import 'inappwebview_inspector_script_history_controller.dart';
import 'inappwebview_inspector_webview_selector.dart';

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
          math.min(60.0, maxAllowedWidth),
          math.min(40.0, maxAllowedHeight),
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

/// Draggable, resizable WebView inspector UI widget.
class InAppWebViewInspectorWidget extends StatefulWidget {
  final InAppWebViewInspectorInterface? inspector;
  final InAppWebViewInspectorConfig? config;

  const InAppWebViewInspectorWidget({
    super.key,
    this.inspector,
    this.config,
  });

  @override
  State<InAppWebViewInspectorWidget> createState() =>
      _InAppWebViewInspectorWidgetState();
}

class _InAppWebViewInspectorWidgetState
    extends State<InAppWebViewInspectorWidget> {
  late InAppWebViewInspectorInterface _inspector;
  late InAppWebViewInspectorConfig _config;

  final TextEditingController _scriptController = TextEditingController();
  final ScrollController _consoleScrollController = ScrollController();
  final FocusNode _scriptFocusNode = FocusNode();
  final GlobalKey _inputFieldKey = GlobalKey();

  /// Current localizations resolved from configuration.
  InAppWebViewInspectorLocalizations get _localizations =>
      _config.localizations;

  // Script history & focus controllers
  InAppWebViewInspectorScriptHistoryManager? _historyManager;
  InAppWebViewInspectorScriptHistoryController? _historyController;
  InAppWebViewInspectorFocusController? _focusController;

  // Layout state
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
  double _inputFieldHeight =
      InAppWebViewInspectorConstants.defaultInputFieldHeight;

  // Stream subscriptions
  StreamSubscription<List<InAppWebViewInspectorConsoleMessage>>?
      _consoleLogsSubscription;
  StreamSubscription<String>? _activeWebViewSubscription;
  StreamSubscription<bool>? _visibilitySubscription;
  StreamSubscription<Map<String, InAppWebViewInspectorInstance>>?
      _webViewsSubscription;

  // Reactive inspector state
  List<InAppWebViewInspectorConsoleMessage> _consoleLogs = [];
  bool _hasConsoleErrors = false;
  String _activeWebViewId = '';
  bool _isInspectorVisible = false;
  Map<String, InAppWebViewInspectorInstance> _webViews = {};

  // Popup state
  List<InAppWebViewInspectorScriptHistory> _scriptHistory = [];
  bool _isHistoryPopupOpen = false;
  String _lastTextValue = '';
  bool _isDropdownOpen = false;
  bool _isManualWidget = false;

  @override
  void initState() {
    super.initState();
    _isManualWidget =
        !InAppWebViewInspectorOverlayManager.isOverlayManagedKey(widget.key);
    if (_isManualWidget) {
      InAppWebViewInspectorOverlayManager.registerManualWidget();
    }
    _initializeInspector();
    _subscribeToStreams();
    _initializeScriptHistory();
    _setupFocusListener();
    _setupTextChangeListener();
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
          _updateConsoleLogs(logs);
        });
      }
    });

    _activeWebViewSubscription = _inspector.activeWebViewIdStream.listen((id) {
      if (mounted) {
        setState(() {
          _activeWebViewId = id;
        });
      }
    });

    _visibilitySubscription =
        _inspector.isInspectorVisibleStream.listen((visible) {
      if (mounted) {
        setState(() {
          _isInspectorVisible = visible;
        });
      }
    });

    _webViewsSubscription = _inspector.webViewsStream.listen((webViews) {
      if (mounted) {
        setState(() {
          _webViews = webViews;
        });
      }
    });

    _updateConsoleLogs(_inspector.consoleLogs);
    _activeWebViewId = _inspector.activeWebViewId;
    _isInspectorVisible = _inspector.isInspectorVisible;
    _webViews = _inspector.webViews;
  }

  void _updateConsoleLogs(List<InAppWebViewInspectorConsoleMessage> logs) {
    _consoleLogs = logs;
    _hasConsoleErrors =
        logs.any((log) => log.level == ConsoleMessageLevel.ERROR);
  }

  void _initializeScriptHistory() {
    if (!_config.enableScriptHistory) {
      return;
    }

    try {
      _historyManager = InAppWebViewInspectorScriptHistoryManager(
        maxHistoryCount: _config.maxScriptHistoryCount,
      );
      final historyManager = _historyManager;
      if (mounted && historyManager != null) {
        _historyController =
            InAppWebViewInspectorScriptHistoryController(historyManager);
        _scriptHistory = _historyController?.history ?? [];
        _historyController?.addListener(() {
          if (mounted) {
            setState(() {
              _scriptHistory = _historyController?.history ?? _scriptHistory;
            });
          }
        });
      }
    } catch (_) {
      // Ignore script history initialization failure
    }
  }

  void _setupFocusListener() {
    _focusController = InAppWebViewInspectorFocusController(
      focusNode: _scriptFocusNode,
      onFocusGained: () {
        _focusController?.setManuallyClosedByX(false);
        _updateInputFieldHeight();
        _showHistoryPopup();
      },
      onFocusLost: () {
        _closeHistoryPopup();
      },
    );
    _focusController?.initialize();
  }

  void _setupTextChangeListener() {
    _scriptController.addListener(() {
      _focusController?.handleTextChanged(_scriptController.text);
    });
  }

  void _handleTextChange() {
    final currentText = _scriptController.text;
    if (currentText != _lastTextValue) {
      _lastTextValue = currentText;
      if (_config.enableScriptHistory &&
          _scriptFocusNode.hasFocus &&
          !_isHistoryPopupOpen) {
        _focusController?.setManuallyClosedByX(false);
        _showHistoryPopup();
      }
    }
  }

  void _updateInputFieldHeight() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final renderBox =
          _inputFieldKey.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox == null) {
        return;
      }

      final newHeight = renderBox.size.height;
      if (newHeight != _inputFieldHeight) {
        setState(() {
          _inputFieldHeight = newHeight;
        });
      }
    });
  }

  void _closeHistoryPopup() {
    if (!_isHistoryPopupOpen) {
      return;
    }
    setState(() {
      _isHistoryPopupOpen = false;
    });
  }

  void _closeHistoryPopupByX() {
    _focusController?.setManuallyClosedByX(true);
    _closeHistoryPopup();
  }

  void _showHistoryPopup() {
    if (!_config.enableScriptHistory ||
        _isHistoryPopupOpen ||
        (_focusController?.isManuallyClosedByX ?? false)) {
      return;
    }

    final history = _historyController?.history ?? _scriptHistory;
    setState(() {
      _isDropdownOpen = false;
      _isHistoryPopupOpen = true;
      _scriptHistory = history;
    });
  }

  void _toggleCustomDropdown() {
    if (_isDropdownOpen) {
      _closeCustomDropdown();
    } else if (_webViews.isNotEmpty) {
      setState(() {
        _isHistoryPopupOpen = false;
        _isDropdownOpen = true;
      });
    }
  }

  void _closeCustomDropdown() {
    if (!_isDropdownOpen) {
      return;
    }
    setState(() {
      _isDropdownOpen = false;
    });
  }

  void _selectHistoryItem(InAppWebViewInspectorScriptHistory historyItem) {
    _scriptController.text = historyItem.script;
    _scriptController.selection = TextSelection.fromPosition(
      TextPosition(offset: historyItem.script.length),
    );
    _historyController?.addScript(historyItem.script);
  }

  void _executeScript(String script) {
    final trimmedScript = script.trim();
    if (trimmedScript.isEmpty) {
      return;
    }

    if (_config.enableScriptHistory) {
      _historyController?.addScript(trimmedScript);
    }

    // Record input log before executing so input always precedes output/error
    _inspector.addCustomConsoleLog(InAppWebViewInspectorConsoleMessage(
      webViewId: _activeWebViewId,
      level: ConsoleMessageLevel.LOG,
      message: '> $script',
      source: null,
      line: null,
      timestamp: DateTime.now(),
    ));

    _inspector.executeScript(script);
    _scriptController.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_consoleScrollController.hasClients) {
        _consoleScrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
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
        _isHistoryPopupOpen = false;
        _isDropdownOpen = false;
        _scriptFocusNode.unfocus();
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

  Offset _calculateHistoryPopupPosition() {
    final popupWidth =
        _size.width * InAppWebViewInspectorConstants.historyPopupWidthRatio;
    final popupLeft = _position.dx +
        (_size.width - popupWidth) /
            InAppWebViewInspectorConstants.centerDivider;

    final inputViewHeight = _inputFieldHeight.clamp(
      InAppWebViewInspectorConstants.defaultInputFieldHeight,
      InAppWebViewInspectorConstants.maxInputFieldHeight,
    );
    final inputViewBottom = _position.dy +
        InAppWebViewInspectorConstants.headerHeight +
        InAppWebViewInspectorConstants.webViewSelectorHeight +
        16.0 +
        inputViewHeight +
        InAppWebViewInspectorConstants.defaultPadding;

    final popupTop =
        inputViewBottom + InAppWebViewInspectorConstants.historyPopupSpacing;

    return Offset(popupLeft, popupTop);
  }

  @override
  void dispose() {
    if (_isManualWidget) {
      InAppWebViewInspectorOverlayManager.unregisterManualWidget();
    }
    _scriptController.dispose();
    _consoleScrollController.dispose();
    _scriptFocusNode.dispose();
    _consoleLogsSubscription?.cancel();
    _activeWebViewSubscription?.cancel();
    _visibilitySubscription?.cancel();
    _webViewsSubscription?.cancel();
    _focusController?.dispose();
    _historyController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInspectorVisible) {
      return const SizedBox.shrink();
    }

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final safeAreaSize =
              Size(constraints.maxWidth, constraints.maxHeight);
          _safeAreaSize = safeAreaSize;

          final targetSize =
              _sizeMode.getSize(safeAreaSize, constraints.maxWidth);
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

          if (_sizeMode == InAppWebViewInspectorSizeMode.minimal) {
            return InAppWebViewInspectorMinimalView(
              position: targetPosition,
              size: targetSize,
              hasActiveWebViews: _webViews.isNotEmpty,
              hasConsoleErrors: _hasConsoleErrors,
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
                  child: GestureDetector(
                    onPanStart: (_) {
                      setState(() {
                        _isDragging = true;
                      });
                      _scriptFocusNode.unfocus();
                      FocusScope.of(context).unfocus();
                      _closeCustomDropdown();
                      _closeHistoryPopup();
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
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        _scriptFocusNode.unfocus();
                        FocusScope.of(context).unfocus();
                      },
                      child: Material(
                        elevation:
                            InAppWebViewInspectorConstants.defaultElevation,
                        borderRadius: BorderRadius.circular(
                          InAppWebViewInspectorConstants.defaultBorderRadius,
                        ),
                        child: Container(
                          width: targetSize.width,
                          height: targetSize.height,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(
                              alpha: InAppWebViewInspectorConstants
                                  .backgroundAlpha,
                            ),
                            borderRadius: BorderRadius.circular(
                              InAppWebViewInspectorConstants
                                  .defaultBorderRadius,
                            ),
                            border: Border.all(color: Colors.grey.shade600),
                          ),
                          child: Column(
                            children: [
                              InAppWebViewInspectorHeaderWidget(
                                currentSizeMode: _sizeMode,
                                localizations: _localizations,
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
                              ),
                              InAppWebViewInspectorWebViewSelector(
                                activeWebViewId: _activeWebViewId,
                                webViews: _webViews,
                                isDropdownOpen: _isDropdownOpen,
                                isDragging: _isDragging,
                                onToggleDropdown: _toggleCustomDropdown,
                                localizations: _localizations,
                              ),
                              InAppWebViewInspectorConsoleInput(
                                controller: _scriptController,
                                focusNode: _scriptFocusNode,
                                inputFieldKey: _inputFieldKey,
                                localizations: _localizations,
                                onChanged: (_) {
                                  _updateInputFieldHeight();
                                  _handleTextChange();
                                },
                                onExecute: () {
                                  _scriptFocusNode.unfocus();
                                  FocusScope.of(context).unfocus();
                                  _executeScript(_scriptController.text);
                                },
                              ),
                              InAppWebViewInspectorConsoleOutput(
                                consoleLogs: _consoleLogs,
                                scrollController: _consoleScrollController,
                                onClear: _inspector.clearConsoleLogs,
                                localizations: _localizations,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (_isHistoryPopupOpen) _buildHistoryPopupPositioned(),
              if (_isDropdownOpen) _buildDropdownPositioned(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHistoryPopupPositioned() {
    final position = _calculateHistoryPopupPosition();
    final safeAreaSize = _safeAreaSize;

    final availableWidth = math.max(0.0, safeAreaSize.width - 40.0);
    final minWidth = math.min(200.0, availableWidth);
    final maxWidth =
        (_size.width * InAppWebViewInspectorConstants.historyPopupWidthRatio)
            .clamp(minWidth, availableWidth)
            .toDouble();

    final availableHeight = math.max(0.0, safeAreaSize.height - 100.0);
    final minHeight = math.min(120.0, availableHeight);
    final maxHeight = InAppWebViewInspectorConstants.historyPopupHeight
        .clamp(minHeight, availableHeight)
        .toDouble();
    final size = Size(maxWidth, maxHeight);

    final minLeft =
        math.min(20.0, math.max(0.0, safeAreaSize.width - size.width));
    final maxLeft = math.max(minLeft, safeAreaSize.width - size.width - 20.0);
    final minTop =
        math.min(20.0, math.max(0.0, safeAreaSize.height - size.height));
    final maxTop = math.max(minTop, safeAreaSize.height - size.height - 20.0);

    final adjustedLeft = position.dx.clamp(minLeft, maxLeft).toDouble();
    final adjustedTop = position.dy.clamp(minTop, maxTop).toDouble();

    return Positioned(
      left: adjustedLeft,
      top: adjustedTop,
      width: size.width,
      height: size.height,
      child: Material(
        elevation: InAppWebViewInspectorConstants.defaultElevation,
        borderRadius: BorderRadius.circular(
          InAppWebViewInspectorConstants.defaultBorderRadius,
        ),
        color: Colors.grey.shade700,
        child: InAppWebViewInspectorHistoryPopup(
          history: _historyController?.history ?? _scriptHistory,
          onSelectItem: _selectHistoryItem,
          onClose: _closeHistoryPopupByX,
          localizations: _localizations,
        ),
      ),
    );
  }

  Widget _buildDropdownPositioned() {
    final selectorBottom = _position.dy +
        InAppWebViewInspectorConstants.headerHeight +
        InAppWebViewInspectorConstants.webViewSelectorHeight;
    final position = Offset(
      _position.dx + InAppWebViewInspectorConstants.dropdownXOffset,
      selectorBottom,
    );
    final safeAreaSize = _safeAreaSize;

    final availableWidth = math.max(0.0, safeAreaSize.width - 40.0);
    final minWidth = math.min(200.0, availableWidth);
    final maxWidth = math
        .max(
          0.0,
          _size.width - InAppWebViewInspectorConstants.dropdownWidthOffset,
        )
        .clamp(minWidth, availableWidth)
        .toDouble();

    final availableHeight = math.max(0.0, safeAreaSize.height - 200.0);
    final minHeight = math.min(120.0, availableHeight);
    final maxHeight = InAppWebViewInspectorConstants.dropdownMaxHeight
        .clamp(minHeight, availableHeight)
        .toDouble();
    final size = Size(maxWidth, maxHeight);

    final minLeft =
        math.min(20.0, math.max(0.0, safeAreaSize.width - size.width));
    final maxLeft = math.max(minLeft, safeAreaSize.width - size.width - 20.0);
    final minTop =
        math.min(20.0, math.max(0.0, safeAreaSize.height - size.height));
    final maxTop = math.max(minTop, safeAreaSize.height - size.height - 20.0);

    final adjustedLeft = position.dx.clamp(minLeft, maxLeft).toDouble();
    final adjustedTop = position.dy.clamp(minTop, maxTop).toDouble();

    return Positioned(
      left: adjustedLeft,
      top: adjustedTop,
      width: size.width,
      height: size.height,
      child: Material(
        elevation: InAppWebViewInspectorConstants.defaultElevation,
        borderRadius: BorderRadius.circular(
          InAppWebViewInspectorConstants.smallBorderRadius,
        ),
        color: Colors.grey.shade800,
        child: InAppWebViewInspectorWebViewDropdown(
          activeWebViewId: _activeWebViewId,
          webViews: _webViews,
          localizations: _localizations,
          onSelectWebView: (id) {
            _inspector.setActiveWebView(id);
            _closeCustomDropdown();
          },
        ),
      ),
    );
  }
}

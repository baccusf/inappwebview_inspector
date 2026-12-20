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
import 'inappwebview_inspector_history_popup.dart';
import 'inappwebview_inspector_theme.dart';
import 'inappwebview_inspector_script_history_controller.dart';
import 'inappwebview_inspector_webview_selector.dart';

/// Embeddable WebView Inspector panel containing the WebView selector,
/// JavaScript console input, script history, and rich console output (level
/// filters, search, bookmarks, copy, and JSON tree viewer).
///
/// Can be embedded directly inside bottom sheets, dedicated debug pages, or
/// third-party debuggers such as `flutter_inspector_kit`'s `customTab`.
class InAppWebViewInspectorPanel extends StatefulWidget {
  /// Optional custom inspector instance. Uses the global registered inspector
  /// when omitted.
  final InAppWebViewInspectorInterface? inspector;

  /// Optional configuration override. Inherits the active inspector's config
  /// when omitted.
  final InAppWebViewInspectorConfig? config;

  /// Optional visual theme override. Defaults to `config.theme`.
  final InAppWebViewInspectorTheme? theme;

  /// Whether the surrounding container is currently being dragged.
  final bool isDragging;

  /// Optional surface background override. When `true` (default), paints
  /// `theme.surface` behind the panel.
  final bool showSurfaceBackground;

  const InAppWebViewInspectorPanel({
    super.key,
    this.inspector,
    this.config,
    this.theme,
    this.isDragging = false,
    this.showSurfaceBackground = true,
  });

  @override
  State<InAppWebViewInspectorPanel> createState() =>
      InAppWebViewInspectorPanelState();
}

/// Public state class for [InAppWebViewInspectorPanel], exposing
/// [dismissPopups] for parent containers such as [InAppWebViewInspectorWidget].
class InAppWebViewInspectorPanelState
    extends State<InAppWebViewInspectorPanel> {
  late InAppWebViewInspectorInterface _inspector;
  late InAppWebViewInspectorConfig _config;

  final TextEditingController _scriptController = TextEditingController();
  final ScrollController _consoleScrollController = ScrollController();
  final FocusNode _scriptFocusNode = FocusNode();
  final GlobalKey _inputFieldKey = GlobalKey();

  InAppWebViewInspectorScriptHistoryManager? _historyManager;
  InAppWebViewInspectorScriptHistoryController? _historyController;
  InAppWebViewInspectorFocusController? _focusController;

  StreamSubscription<List<InAppWebViewInspectorConsoleMessage>>?
      _consoleLogsSubscription;
  StreamSubscription<String>? _activeWebViewSubscription;
  StreamSubscription<Map<String, InAppWebViewInspectorInstance>>?
      _webViewsSubscription;

  List<InAppWebViewInspectorConsoleMessage> _consoleLogs = [];
  String _activeWebViewId = '';
  Map<String, InAppWebViewInspectorInstance> _webViews = {};

  List<InAppWebViewInspectorScriptHistory> _scriptHistory = [];
  bool _isHistoryPopupOpen = false;
  bool _isDropdownOpen = false;
  String _lastTextValue = '';
  double _inputFieldHeight = 34.0;

  InAppWebViewInspectorLocalizations get _localizations =>
      _config.localizations;

  InAppWebViewInspectorTheme get _theme => widget.theme ?? _config.theme;

  @override
  void initState() {
    super.initState();
    _initializeInspector();
    _subscribeToStreams();
    _initializeScriptHistory();
    _setupFocusListener();
    _setupTextChangeListener();
  }

  @override
  void didUpdateWidget(covariant InAppWebViewInspectorPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config != widget.config) {
      _config = widget.config ?? _inspector.config;
    }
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
          _consoleLogs = logs;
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

    _webViewsSubscription = _inspector.webViewsStream.listen((webViews) {
      if (mounted) {
        setState(() {
          _webViews = webViews;
        });
      }
    });

    _consoleLogs = _inspector.consoleLogs;
    _activeWebViewId = _inspector.activeWebViewId;
    _webViews = _inspector.webViews;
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

  /// Dismisses any open dropdown or script history popup and unfocuses input.
  void dismissPopups() {
    _scriptFocusNode.unfocus();
    if (_isDropdownOpen || _isHistoryPopupOpen) {
      setState(() {
        _isDropdownOpen = false;
        _isHistoryPopupOpen = false;
      });
    }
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

  @override
  void dispose() {
    _scriptController.dispose();
    _consoleScrollController.dispose();
    _scriptFocusNode.dispose();
    _consoleLogsSubscription?.cancel();
    _activeWebViewSubscription?.cancel();
    _webViewsSubscription?.cancel();
    _focusController?.dispose();
    _historyController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = _theme;

    return Container(
      color: widget.showSurfaceBackground ? theme.surface : Colors.transparent,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final panelSize = Size(constraints.maxWidth, constraints.maxHeight);

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                children: [
                  InAppWebViewInspectorWebViewSelector(
                    activeWebViewId: _activeWebViewId,
                    webViews: _webViews,
                    isDropdownOpen: _isDropdownOpen,
                    isDragging: widget.isDragging,
                    onToggleDropdown: _toggleCustomDropdown,
                    localizations: _localizations,
                    theme: theme,
                  ),
                  InAppWebViewInspectorConsoleInput(
                    controller: _scriptController,
                    focusNode: _scriptFocusNode,
                    inputFieldKey: _inputFieldKey,
                    localizations: _localizations,
                    theme: theme,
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
                    theme: theme,
                  ),
                ],
              ),
              if (_isHistoryPopupOpen) _buildHistoryPopup(panelSize, theme),
              if (_isDropdownOpen) _buildDropdown(panelSize, theme),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHistoryPopup(
    Size panelSize,
    InAppWebViewInspectorTheme theme,
  ) {
    final availableWidth = math.max(0.0, panelSize.width - 16.0);
    final availableHeight = math.max(0.0, panelSize.height - 96.0);
    final popupHeight = math.min(
      InAppWebViewInspectorConstants.historyPopupHeight,
      math.max(80.0, availableHeight),
    );
    final clampedHeight =
        math.min(popupHeight, math.max(0.0, panelSize.height - 16.0));
    final desiredTop = 44.0 + _inputFieldHeight.clamp(34.0, 140.0) + 4.0;
    final maxTop = math.max(8.0, panelSize.height - clampedHeight - 8.0);
    final top = desiredTop.clamp(8.0, maxTop).toDouble();

    return Positioned(
      left: 8,
      top: top,
      width: availableWidth,
      height: clampedHeight,
      child: Material(
        elevation: 8,
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InAppWebViewInspectorHistoryPopup(
          history: _historyController?.history ?? _scriptHistory,
          onSelectItem: _selectHistoryItem,
          onClose: _closeHistoryPopupByX,
          localizations: _localizations,
          theme: theme,
        ),
      ),
    );
  }

  Widget _buildDropdown(
    Size panelSize,
    InAppWebViewInspectorTheme theme,
  ) {
    final availableWidth = math.max(0.0, panelSize.width - 16.0);
    final availableHeight = math.max(0.0, panelSize.height - 52.0);
    final maxHeight = math.min(
      InAppWebViewInspectorConstants.dropdownMaxHeight,
      availableHeight,
    );

    return Positioned(
      left: 8,
      top: 42,
      width: availableWidth,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: math.max(0.0, maxHeight)),
        child: Material(
          elevation: 8,
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          child: InAppWebViewInspectorWebViewDropdown(
            activeWebViewId: _activeWebViewId,
            webViews: _webViews,
            localizations: _localizations,
            theme: theme,
            onSelectWebView: (id) {
              _inspector.setActiveWebView(id);
              _closeCustomDropdown();
            },
          ),
        ),
      ),
    );
  }
}

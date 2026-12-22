import 'dart:async';
import 'dart:math' as math;
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import '../core/inappwebview_inspector_element_info.dart';
import '../core/inappwebview_inspector_factory.dart';
import '../core/inappwebview_inspector_interface.dart';
import '../core/inappwebview_inspector_network_log.dart';
import '../services/inappwebview_inspector_script_history.dart';
import '../services/inappwebview_inspector_script_history_manager.dart';
import '../utils/inappwebview_inspector_constants.dart';
import '../utils/inappwebview_inspector_localizations.dart';
import 'inappwebview_inspector_console_input.dart';
import 'inappwebview_inspector_console_output.dart';
import 'inappwebview_inspector_elements_tab.dart';
import 'inappwebview_inspector_focus_controller.dart';
import 'inappwebview_inspector_history_popup.dart';
import 'inappwebview_inspector_info_tab.dart';
import 'inappwebview_inspector_localization_wrapper.dart';
import 'inappwebview_inspector_network_tab.dart';
import 'inappwebview_inspector_script_history_controller.dart';
import 'inappwebview_inspector_storage_tab.dart';
import 'inappwebview_inspector_theme.dart';
import 'inappwebview_inspector_webview_selector.dart';

/// Available DevTools tabs inside [InAppWebViewInspectorPanel].
enum InAppWebViewInspectorTab { console, elements, network, storage, info }

/// Embeddable WebView Inspector panel containing the WebView selector,
/// DevTools tab bar (`Console`, `Storage`, `Info`), JavaScript console,
/// storage/cookies editor, and navigation/page diagnostics.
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

  /// Initial DevTools tab displayed when the panel mounts.
  final InAppWebViewInspectorTab initialTab;

  /// Optional callback invoked whenever the user switches tabs.
  final ValueChanged<InAppWebViewInspectorTab>? onTabChanged;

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
    this.initialTab = InAppWebViewInspectorTab.console,
    this.onTabChanged,
    this.isDragging = false,
    this.showSurfaceBackground = true,
  });

  /// Presents an embeddable [InAppWebViewInspectorPanel] inside a rounded modal
  /// bottom sheet with an optional drag handle and theme-matched surface.
  static Future<void> showBottomSheet(
    BuildContext context, {
    InAppWebViewInspectorInterface? inspector,
    InAppWebViewInspectorConfig? config,
    InAppWebViewInspectorTheme? theme,
    InAppWebViewInspectorTab initialTab = InAppWebViewInspectorTab.console,
    double heightFactor = 0.65,
    bool showDragHandle = true,
  }) {
    final effectiveTheme = theme ??
        config?.theme ??
        inspector?.config.theme ??
        (InAppWebViewInspectorService.isRegistered
            ? InAppWebViewInspectorService.inspector.config.theme
            : InAppWebViewInspectorTheme.of(context));

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: effectiveTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        final clampedFactor = heightFactor.clamp(0.25, 0.95);
        return SizedBox(
          height: MediaQuery.of(sheetContext).size.height * clampedFactor,
          child: Column(
            children: [
              if (showDragHandle) ...[
                const SizedBox(height: 8),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: effectiveTheme.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 4),
              ],
              Expanded(
                child: InAppWebViewInspectorPanel(
                  inspector: inspector,
                  config: config,
                  theme: theme,
                  initialTab: initialTab,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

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
  late InAppWebViewInspectorTab _activeTab;

  final TextEditingController _scriptController = TextEditingController();
  final ScrollController _consoleScrollController = ScrollController();
  final FocusNode _scriptFocusNode = FocusNode();
  final GlobalKey _inputFieldKey = GlobalKey();

  InAppWebViewInspectorScriptHistoryManager? _historyManager;
  InAppWebViewInspectorScriptHistoryController? _historyController;
  InAppWebViewInspectorFocusController? _focusController;

  StreamSubscription<List<InAppWebViewInspectorConsoleMessage>>?
      _consoleLogsSubscription;
  StreamSubscription<List<InAppWebViewInspectorNetworkLog>>?
      _networkLogsSubscription;
  StreamSubscription<bool>? _networkAutoStartSubscription;
  StreamSubscription<String>? _activeWebViewSubscription;
  StreamSubscription<Map<String, InAppWebViewInspectorInstance>>?
      _webViewsSubscription;
  StreamSubscription<bool>? _elementPickerActiveSubscription;
  StreamSubscription<InAppWebViewInspectorElementInfo?>?
      _selectedElementSubscription;
  StreamSubscription<InAppWebViewInspectorConfig>? _configSubscription;

  List<InAppWebViewInspectorConsoleMessage> _consoleLogs = [];
  List<InAppWebViewInspectorNetworkLog> _networkLogs = [];
  bool _isNetworkAutoStartEnabled = false;
  bool _isElementPickerActive = false;
  InAppWebViewInspectorElementInfo? _selectedElement;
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

  InAppWebViewInspectorInstance? get _activeWebView =>
      _webViews[_activeWebViewId];

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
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

    _networkLogsSubscription = _inspector.networkLogsStream.listen((logs) {
      if (mounted) {
        setState(() {
          _networkLogs = logs;
        });
      }
    });

    _networkAutoStartSubscription =
        _inspector.isNetworkAutoStartEnabledStream.listen((enabled) {
      if (mounted) {
        setState(() {
          _isNetworkAutoStartEnabled = enabled;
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

    _elementPickerActiveSubscription =
        _inspector.isElementPickerActiveStream.listen((active) {
      if (mounted) {
        setState(() {
          _isElementPickerActive = active;
        });
      }
    });

    _selectedElementSubscription =
        _inspector.selectedElementStream.listen((element) {
      if (mounted) {
        setState(() {
          _selectedElement = element;
          if (element != null &&
              _activeTab != InAppWebViewInspectorTab.elements) {
            _activeTab = InAppWebViewInspectorTab.elements;
            _isHistoryPopupOpen = false;
            _isDropdownOpen = false;
          }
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

    _consoleLogs = _inspector.consoleLogs;
    _networkLogs = _inspector.networkLogs;
    _isNetworkAutoStartEnabled = _inspector.isNetworkAutoStartEnabled;
    _isElementPickerActive = _inspector.isElementPickerActive;
    _selectedElement = _inspector.selectedElement;
    _activeWebViewId = _inspector.activeWebViewId;
    _webViews = _inspector.webViews;
  }

  /// Programmatically switches the active DevTools tab.
  void selectTab(InAppWebViewInspectorTab tab) {
    _selectTab(tab);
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
        _historyController = InAppWebViewInspectorScriptHistoryController(
          historyManager,
        );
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

  void _selectTab(InAppWebViewInspectorTab tab) {
    if (_activeTab == tab) {
      return;
    }
    dismissPopups();
    setState(() {
      _activeTab = tab;
    });
    widget.onTabChanged?.call(tab);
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
        _activeTab != InAppWebViewInspectorTab.console ||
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

    _inspector.addCustomConsoleLog(
      InAppWebViewInspectorConsoleMessage(
        webViewId: _activeWebViewId,
        level: ConsoleMessageLevel.LOG,
        message: '> $script',
        source: null,
        line: null,
        timestamp: DateTime.now(),
      ),
    );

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
    _networkLogsSubscription?.cancel();
    _networkAutoStartSubscription?.cancel();
    _activeWebViewSubscription?.cancel();
    _webViewsSubscription?.cancel();
    _elementPickerActiveSubscription?.cancel();
    _selectedElementSubscription?.cancel();
    _configSubscription?.cancel();
    _focusController?.dispose();
    _historyController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = _theme;
    final errorCount = _consoleLogs
        .where((log) => log.level == ConsoleMessageLevel.ERROR)
        .length;
    final networkErrorCount = _networkLogs.where((log) => log.isError).length;

    return ensureInspectorLocalizations(
      context,
      Material(
        color:
            widget.showSurfaceBackground ? theme.surface : Colors.transparent,
        type: widget.showSurfaceBackground
            ? MaterialType.canvas
            : MaterialType.transparency,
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
                    _buildTabBar(theme, errorCount, networkErrorCount),
                    ..._buildActiveTabBody(context, theme),
                  ],
                ),
                if (_isHistoryPopupOpen &&
                    _activeTab == InAppWebViewInspectorTab.console)
                  _buildHistoryPopup(panelSize, theme),
                if (_isDropdownOpen) _buildDropdown(panelSize, theme),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTabBar(
    InAppWebViewInspectorTheme theme,
    int errorCount,
    int networkErrorCount,
  ) {
    return Container(
      height: 30,
      margin: const EdgeInsets.fromLTRB(8, 0, 8, 2),
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: theme.surfaceSubtle,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: theme.border, width: 0.8),
      ),
      child: Row(
        children: [
          _buildTabItem(
            tab: InAppWebViewInspectorTab.console,
            icon: Icons.terminal,
            label: _localizations.tabConsole,
            badgeCount: errorCount,
            badgeColor: theme.errorColor,
            theme: theme,
          ),
          const SizedBox(width: 2),
          _buildTabItem(
            tab: InAppWebViewInspectorTab.elements,
            icon: Icons.ads_click,
            label: _localizations.tabElements,
            theme: theme,
          ),
          const SizedBox(width: 2),
          _buildTabItem(
            tab: InAppWebViewInspectorTab.network,
            icon: Icons.swap_horiz,
            label: _localizations.tabNetwork,
            badgeCount: networkErrorCount,
            badgeColor: theme.errorColor,
            theme: theme,
          ),
          const SizedBox(width: 2),
          _buildTabItem(
            tab: InAppWebViewInspectorTab.storage,
            icon: Icons.storage_outlined,
            label: _localizations.tabStorage,
            theme: theme,
          ),
          const SizedBox(width: 2),
          _buildTabItem(
            tab: InAppWebViewInspectorTab.info,
            icon: Icons.explore_outlined,
            label: _localizations.tabInfo,
            theme: theme,
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem({
    required InAppWebViewInspectorTab tab,
    required IconData icon,
    required String label,
    required InAppWebViewInspectorTheme theme,
    int badgeCount = 0,
    Color? badgeColor,
  }) {
    final isSelected = _activeTab == tab;

    return Expanded(
      child: GestureDetector(
        onTap: () => _selectTab(tab),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 1.5),
          decoration: BoxDecoration(
            color: isSelected ? theme.surfaceElevated : Colors.transparent,
            borderRadius: BorderRadius.circular(5),
            border: isSelected
                ? Border.all(
                    color: theme.accent.withValues(alpha: 0.45),
                    width: 0.8,
                  )
                : null,
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 10.5,
                  color: isSelected ? theme.accent : theme.textSecondary,
                ),
                const SizedBox(width: 2),
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      color:
                          isSelected ? theme.textPrimary : theme.textSecondary,
                      fontSize: 9.0,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (badgeCount > 0) ...[
                  const SizedBox(width: 2.5),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 3.5,
                      vertical: 0.5,
                    ),
                    decoration: BoxDecoration(
                      color: (badgeColor ?? theme.errorColor).withValues(
                        alpha: 0.2,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badgeCount > 99 ? '99+' : '$badgeCount',
                      style: TextStyle(
                        color: badgeColor ?? theme.errorColor,
                        fontSize: 8,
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
    );
  }

  List<Widget> _buildActiveTabBody(
    BuildContext context,
    InAppWebViewInspectorTheme theme,
  ) {
    switch (_activeTab) {
      case InAppWebViewInspectorTab.console:
        return [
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
        ];
      case InAppWebViewInspectorTab.elements:
        return [
          InAppWebViewInspectorElementsTab(
            activeWebView: _activeWebView,
            selectedElement: _selectedElement,
            isPickerActive: _isElementPickerActive,
            onStartPicker: () {
              unawaited(_inspector.startElementPicker());
            },
            onClearHighlight: () {
              unawaited(_inspector.clearElementHighlight());
            },
            onNavigateNode: (direction, {childIndex}) {
              unawaited(
                _inspector.selectRelativeElement(
                  direction,
                  childIndex: childIndex,
                ),
              );
            },
            onUseInConsole: () {
              _selectTab(InAppWebViewInspectorTab.console);
              _scriptController.text = r'$0';
              _scriptController.selection = TextSelection.fromPosition(
                TextPosition(offset: _scriptController.text.length),
              );
              _scriptFocusNode.requestFocus();
            },
            onToggleVisibility: () {
              unawaited(_inspector.toggleSelectedElementVisibility());
            },
            onDeleteElement: () {
              unawaited(_inspector.deleteSelectedElement());
            },
            onUndoDelete: () {
              unawaited(_inspector.undoElementDelete());
            },
            onDuplicateElement: () {
              unawaited(_inspector.duplicateSelectedElement());
            },
            onSetText: (text) {
              unawaited(_inspector.setSelectedElementText(text));
            },
            onSetAttribute: (name, value) {
              unawaited(_inspector.setSelectedElementAttribute(name, value));
            },
            onRemoveAttribute: (name) {
              unawaited(_inspector.removeSelectedElementAttribute(name));
            },
            onSetStyle: (property, value) {
              unawaited(_inspector.setSelectedElementStyle(property, value));
            },
            onInsertChildHtml: (html) {
              unawaited(_inspector.insertChildHtmlIntoSelectedElement(html));
            },
            localizations: _localizations,
            theme: theme,
          ),
        ];
      case InAppWebViewInspectorTab.network:
        return [
          InAppWebViewInspectorNetworkTab(
            networkLogs: _networkLogs,
            isMonitoringEnabled: _inspector.isNetworkMonitoringEnabledFor(
              _activeWebViewId,
            ),
            hasActiveWebView: _activeWebView != null,
            slowRequestThreshold: _config.slowRequestThreshold,
            isAutoStartEnabled: _isNetworkAutoStartEnabled,
            onAutoStartChanged: (enabled) {
              _inspector.setNetworkAutoStart(enabled);
              if (mounted) {
                setState(() {
                  _isNetworkAutoStartEnabled =
                      _inspector.isNetworkAutoStartEnabled;
                });
              }
            },
            onStartMonitoring: () async {
              if (_activeWebViewId.isNotEmpty) {
                await _inspector.enableNetworkMonitoringForWebView(
                  _activeWebViewId,
                );
                if (mounted) {
                  setState(() {});
                }
              }
            },
            onStopMonitoring: () async {
              if (_activeWebViewId.isNotEmpty) {
                await _inspector.disableNetworkMonitoringForWebView(
                  _activeWebViewId,
                );
                if (mounted) {
                  setState(() {});
                }
              }
            },
            onClear: _inspector.clearNetworkLogs,
            localizations: _localizations,
            theme: theme,
          ),
        ];
      case InAppWebViewInspectorTab.storage:
        return [
          InAppWebViewInspectorStorageTab(
            activeWebView: _activeWebView,
            localizations: _localizations,
            theme: theme,
          ),
        ];
      case InAppWebViewInspectorTab.info:
        return [
          InAppWebViewInspectorInfoTab(
            activeWebView: _activeWebView,
            localizations: _localizations,
            theme: theme,
            onNavigate: (url) {
              if (_activeWebViewId.isNotEmpty) {
                _inspector.updateWebViewUrl(_activeWebViewId, url);
              }
            },
          ),
        ];
    }
  }

  Widget _buildHistoryPopup(Size panelSize, InAppWebViewInspectorTheme theme) {
    final availableWidth = math.max(0.0, panelSize.width - 16.0);
    final availableHeight = math.max(0.0, panelSize.height - 128.0);
    final popupHeight = math.min(
      InAppWebViewInspectorConstants.historyPopupHeight,
      math.max(80.0, availableHeight),
    );
    final clampedHeight = math.min(
      popupHeight,
      math.max(0.0, panelSize.height - 16.0),
    );
    final desiredTop = 76.0 + _inputFieldHeight.clamp(34.0, 140.0) + 4.0;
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

  Widget _buildDropdown(Size panelSize, InAppWebViewInspectorTheme theme) {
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

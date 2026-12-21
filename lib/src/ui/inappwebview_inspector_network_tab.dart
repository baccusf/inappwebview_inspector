import 'dart:async';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/inappwebview_inspector_network_log.dart';
import '../utils/inappwebview_inspector_localizations.dart';
import 'inappwebview_inspector_json_tree_view.dart';
import 'inappwebview_inspector_theme.dart';

/// DevTools Network tab for inspecting opt-in WebView `fetch` & `XHR` traffic,
/// with Start/Stop and Auto-start controls, method/error/slow filters, cached
/// JSON payload viewer, and cURL copy.
class InAppWebViewInspectorNetworkTab extends StatefulWidget {
  final List<InAppWebViewInspectorNetworkLog> networkLogs;
  final bool isMonitoringEnabled;
  final bool hasActiveWebView;
  final Duration slowRequestThreshold;
  final Future<void> Function() onStartMonitoring;
  final Future<void> Function()? onStopMonitoring;
  final bool isAutoStartEnabled;
  final ValueChanged<bool>? onAutoStartChanged;
  final VoidCallback onClear;
  final InAppWebViewInspectorLocalizations localizations;
  final InAppWebViewInspectorTheme theme;

  const InAppWebViewInspectorNetworkTab({
    super.key,
    required this.networkLogs,
    required this.isMonitoringEnabled,
    required this.hasActiveWebView,
    required this.slowRequestThreshold,
    required this.onStartMonitoring,
    this.onStopMonitoring,
    this.isAutoStartEnabled = false,
    this.onAutoStartChanged,
    required this.onClear,
    required this.localizations,
    this.theme = InAppWebViewInspectorTheme.dark,
  });

  @override
  State<InAppWebViewInspectorNetworkTab> createState() =>
      _InAppWebViewInspectorNetworkTabState();
}

class _InAppWebViewInspectorNetworkTabState
    extends State<InAppWebViewInspectorNetworkTab> {
  String? _selectedMethod;
  bool _errorsOnly = false;
  bool _slowOnly = false;
  bool _isSearchOpen = false;
  String _searchQuery = '';
  bool _isTogglingMonitoring = false;
  String? _copiedBadgeText;
  Timer? _copiedTimer;

  final Set<String> _expandedIds = <String>{};
  final Set<String> _manuallyParsedBodyKeys = <String>{};
  final Map<String, Object?> _parsedBodyCache = <String, Object?>{};
  final TextEditingController _searchController = TextEditingController();

  // Memoized derived state to avoid scanning all logs on every scroll frame.
  List<InAppWebViewInspectorNetworkLog> _filteredLogs = const [];
  int _errorCount = 0;
  int _slowCount = 0;

  @override
  void initState() {
    super.initState();
    _recomputeDerivedState();
  }

  @override
  void didUpdateWidget(covariant InAppWebViewInspectorNetworkTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.networkLogs, widget.networkLogs) ||
        oldWidget.networkLogs.length != widget.networkLogs.length ||
        oldWidget.slowRequestThreshold != widget.slowRequestThreshold) {
      _recomputeDerivedState();
    }
  }

  @override
  void dispose() {
    _copiedTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _recomputeDerivedState() {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = <InAppWebViewInspectorNetworkLog>[];
    var errorCount = 0;
    var slowCount = 0;

    for (final log in widget.networkLogs) {
      final isSlow = log.isSlow(widget.slowRequestThreshold);
      if (log.isError) {
        errorCount++;
      }
      if (isSlow) {
        slowCount++;
      }

      if (_errorsOnly && !log.isError) {
        continue;
      }
      if (_slowOnly && !isSlow) {
        continue;
      }
      if (_selectedMethod != null &&
          log.method.toUpperCase() != _selectedMethod) {
        continue;
      }
      if (query.isNotEmpty) {
        final matchesUrl = log.url.toLowerCase().contains(query);
        final matchesMethod = log.method.toLowerCase().contains(query);
        final matchesStatus =
            (log.statusCode?.toString() ?? 'err').toLowerCase().contains(query);
        if (!matchesUrl && !matchesMethod && !matchesStatus) {
          continue;
        }
      }
      filtered.add(log);
    }

    _filteredLogs = filtered;
    _errorCount = errorCount;
    _slowCount = slowCount;
  }

  void _showCopiedFeedback() {
    _copiedTimer?.cancel();
    setState(() {
      _copiedBadgeText = widget.localizations.copied;
    });
    _copiedTimer = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) {
        setState(() {
          _copiedBadgeText = null;
        });
      }
    });
  }

  void _copyText(String text) {
    Clipboard.setData(ClipboardData(text: text));
    _showCopiedFeedback();
  }

  Future<void> _handleStartMonitoring() async {
    if (_isTogglingMonitoring || !widget.hasActiveWebView) {
      return;
    }
    setState(() {
      _isTogglingMonitoring = true;
    });
    try {
      await widget.onStartMonitoring();
    } finally {
      if (mounted) {
        setState(() {
          _isTogglingMonitoring = false;
        });
      }
    }
  }

  Future<void> _handleStopMonitoring() async {
    final stopCallback = widget.onStopMonitoring;
    if (_isTogglingMonitoring ||
        !widget.hasActiveWebView ||
        stopCallback == null) {
      return;
    }
    setState(() {
      _isTogglingMonitoring = true;
    });
    try {
      await stopCallback();
    } finally {
      if (mounted) {
        setState(() {
          _isTogglingMonitoring = false;
        });
      }
    }
  }

  Object? _getCachedParsedBody(String cacheKey, String body) {
    if (_parsedBodyCache.containsKey(cacheKey)) {
      return _parsedBodyCache[cacheKey];
    }
    final parsed = InAppWebViewInspectorJsonTreeView.tryParseJsonPayload(body);
    _parsedBodyCache[cacheKey] = parsed;
    return parsed;
  }

  Color _methodColor(String method, InAppWebViewInspectorTheme theme) {
    switch (method.toUpperCase()) {
      case 'GET':
        return theme.debugColor;
      case 'POST':
        return theme.logColor;
      case 'PUT':
      case 'PATCH':
        return theme.warnColor;
      case 'DELETE':
        return theme.errorColor;
      default:
        return theme.textSecondary;
    }
  }

  Color _statusColor(
    InAppWebViewInspectorNetworkLog log,
    InAppWebViewInspectorTheme theme,
  ) {
    if (log.isError) {
      return theme.errorColor;
    }
    final status = log.statusCode;
    if (status == null) {
      return theme.textMuted;
    }
    if (status >= 200 && status < 300) {
      return theme.logColor;
    }
    if (status >= 300 && status < 400) {
      return theme.debugColor;
    }
    return theme.warnColor;
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final showOptInPrompt =
        !widget.isMonitoringEnabled && widget.networkLogs.isEmpty;

    return Expanded(
      child: Container(
        margin: const EdgeInsets.fromLTRB(8, 4, 8, 8),
        decoration: BoxDecoration(
          color: theme.consoleBackground,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: theme.border, width: 1),
        ),
        child: Column(
          children: [
            _buildToolbar(theme, _filteredLogs.length, showOptInPrompt),
            if (_isSearchOpen) _buildSearchBar(theme),
            if (!showOptInPrompt)
              _buildFilterChips(theme, _errorCount, _slowCount),
            if (_errorCount > 0 && !showOptInPrompt)
              _buildErrorSummaryBanner(theme, _errorCount),
            Divider(height: 1, thickness: 1, color: theme.border),
            Expanded(
              child: showOptInPrompt
                  ? _buildOptInPrompt(theme)
                  : _filteredLogs.isEmpty
                      ? _buildEmptyState(theme)
                      : RepaintBoundary(
                          child: ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            addAutomaticKeepAlives: false,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            itemCount: _filteredLogs.length,
                            separatorBuilder: (_, __) => Divider(
                              height: 1,
                              thickness: 0.5,
                              color: theme.border.withValues(alpha: 0.6),
                            ),
                            itemBuilder: (context, index) =>
                                _buildLogRow(_filteredLogs[index], theme),
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolbar(
    InAppWebViewInspectorTheme theme,
    int visibleCount,
    bool showOptInPrompt,
  ) {
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: theme.surfaceElevated,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(7),
          topRight: Radius.circular(7),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.localizations.tabNetwork,
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: theme.surfaceSubtle,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$visibleCount',
                      style: TextStyle(
                        color: theme.textSecondary,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  if (widget.isMonitoringEnabled) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: theme.logColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: theme.logColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            widget.localizations.monitoringActive,
                            style: TextStyle(
                              color: theme.logColor,
                              fontSize: 8.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (widget.onStopMonitoring != null &&
                        widget.hasActiveWebView) ...[
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: _handleStopMonitoring,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: theme.errorColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: theme.errorColor.withValues(alpha: 0.7),
                              width: 0.7,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.stop_circle_outlined,
                                size: 10,
                                color: theme.errorColor,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                widget.localizations.stopMonitoring,
                                style: TextStyle(
                                  color: theme.errorColor,
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ] else if (widget.hasActiveWebView &&
                      widget.networkLogs.isNotEmpty) ...[
                    GestureDetector(
                      onTap: _handleStartMonitoring,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: theme.accentSoft,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: theme.accent, width: 0.7),
                        ),
                        child: Text(
                          widget.localizations.startMonitoring,
                          style: TextStyle(
                            color: theme.accent,
                            fontSize: 8.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (!showOptInPrompt &&
                      widget.onAutoStartChanged != null) ...[
                    const SizedBox(width: 4),
                    _buildAutoStartPill(theme, compact: true),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 4),
          if (_copiedBadgeText != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: theme.logColor.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                _copiedBadgeText!,
                style: TextStyle(
                  color: theme.logColor,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 4),
          ],
          Tooltip(
            message: widget.localizations.searchTooltip,
            child: InkWell(
              borderRadius: BorderRadius.circular(4),
              onTap: () {
                setState(() {
                  _isSearchOpen = !_isSearchOpen;
                  if (!_isSearchOpen) {
                    _searchController.clear();
                    _searchQuery = '';
                    _recomputeDerivedState();
                  }
                });
              },
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: Icon(
                  Icons.search,
                  color: _isSearchOpen ? theme.accent : theme.textSecondary,
                  size: 15,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Tooltip(
            message: widget.localizations.clearNetworkTooltip,
            child: InkWell(
              borderRadius: BorderRadius.circular(4),
              onTap: () {
                _expandedIds.clear();
                _manuallyParsedBodyKeys.clear();
                _parsedBodyCache.clear();
                widget.onClear();
              },
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: Icon(
                  Icons.delete_outline,
                  color: theme.textSecondary,
                  size: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAutoStartPill(
    InAppWebViewInspectorTheme theme, {
    required bool compact,
  }) {
    final isActive = widget.isAutoStartEnabled;
    final callback = widget.onAutoStartChanged;

    return Tooltip(
      message: widget.localizations.autoStartTooltip,
      child: GestureDetector(
        onTap: callback == null ? null : () => callback(!isActive),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 5 : 10,
            vertical: compact ? 1.5 : 5,
          ),
          decoration: BoxDecoration(
            color: isActive ? theme.accentSoft : theme.surfaceSubtle,
            borderRadius: BorderRadius.circular(compact ? 10 : 7),
            border: Border.all(
              color: isActive ? theme.accent : theme.border,
              width: 0.8,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isActive ? Icons.autorenew : Icons.sync_disabled,
                size: compact ? 10 : 12,
                color: isActive ? theme.accent : theme.textSecondary,
              ),
              const SizedBox(width: 3),
              Text(
                widget.localizations.autoStartLabel,
                style: TextStyle(
                  color: isActive ? theme.accent : theme.textSecondary,
                  fontSize: compact ? 8.5 : 10,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(InAppWebViewInspectorTheme theme) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 3, 8, 4),
      color: theme.surfaceElevated,
      child: Container(
        height: 28,
        decoration: BoxDecoration(
          color: theme.surfaceSubtle,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: theme.border, width: 0.8),
        ),
        child: Row(
          children: [
            const SizedBox(width: 6),
            Icon(Icons.search, size: 13, color: theme.textMuted),
            const SizedBox(width: 4),
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                    _recomputeDerivedState();
                  });
                },
                style: TextStyle(color: theme.textPrimary, fontSize: 11),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: widget.localizations.networkSearchPlaceholder,
                  hintStyle: TextStyle(color: theme.textMuted, fontSize: 11),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 6),
                ),
              ),
            ),
            if (_searchQuery.isNotEmpty)
              GestureDetector(
                onTap: () {
                  _searchController.clear();
                  setState(() {
                    _searchQuery = '';
                    _recomputeDerivedState();
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(Icons.close, size: 13, color: theme.textMuted),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips(
    InAppWebViewInspectorTheme theme,
    int errorCount,
    int slowCount,
  ) {
    const methods = ['GET', 'POST', 'PUT', 'PATCH', 'DELETE'];
    return Container(
      height: 30,
      color: theme.surfaceElevated,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        children: [
          _buildChip(
            label: widget.localizations.filterAll,
            isActive: _selectedMethod == null && !_errorsOnly && !_slowOnly,
            activeColor: theme.accent,
            theme: theme,
            onTap: () {
              setState(() {
                _selectedMethod = null;
                _errorsOnly = false;
                _slowOnly = false;
                _recomputeDerivedState();
              });
            },
          ),
          const SizedBox(width: 4),
          _buildChip(
            label: errorCount > 0 ? 'ERR ($errorCount)' : 'ERR',
            isActive: _errorsOnly,
            activeColor: theme.errorColor,
            theme: theme,
            onTap: () {
              setState(() {
                _errorsOnly = !_errorsOnly;
                _recomputeDerivedState();
              });
            },
          ),
          const SizedBox(width: 4),
          _buildChip(
            label: slowCount > 0
                ? '${widget.localizations.slowBadge} ($slowCount)'
                : widget.localizations.slowBadge,
            isActive: _slowOnly,
            activeColor: theme.warnColor,
            theme: theme,
            onTap: () {
              setState(() {
                _slowOnly = !_slowOnly;
                _recomputeDerivedState();
              });
            },
          ),
          for (final method in methods) ...[
            const SizedBox(width: 4),
            _buildChip(
              label: method,
              isActive: _selectedMethod == method,
              activeColor: _methodColor(method, theme),
              theme: theme,
              onTap: () {
                setState(() {
                  _selectedMethod = _selectedMethod == method ? null : method;
                  _recomputeDerivedState();
                });
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildChip({
    required String label,
    required bool isActive,
    required Color activeColor,
    required InAppWebViewInspectorTheme theme,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: isActive
              ? activeColor.withValues(alpha: 0.16)
              : theme.surfaceSubtle,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? activeColor : theme.border,
            width: 0.8,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isActive ? activeColor : theme.textSecondary,
              fontSize: 9.5,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorSummaryBanner(
    InAppWebViewInspectorTheme theme,
    int errorCount,
  ) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _errorsOnly = !_errorsOnly;
          _recomputeDerivedState();
        });
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        color: theme.errorColor.withValues(alpha: 0.12),
        child: Row(
          children: [
            Icon(Icons.error_outline, size: 13, color: theme.errorColor),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                '$errorCount ${widget.localizations.failedRequestsSummary}',
                style: TextStyle(
                  color: theme.errorColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              _errorsOnly ? Icons.filter_alt : Icons.filter_alt_outlined,
              size: 13,
              color: theme.errorColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptInPrompt(InAppWebViewInspectorTheme theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_tethering_off, size: 26, color: theme.textMuted),
            const SizedBox(height: 8),
            Text(
              widget.localizations.networkMonitoringDisabledTitle,
              style: TextStyle(
                color: theme.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              widget.localizations.networkMonitoringDisabledDescription,
              style: TextStyle(color: theme.textMuted, fontSize: 10.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                GestureDetector(
                  onTap:
                      widget.hasActiveWebView ? _handleStartMonitoring : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: widget.hasActiveWebView
                          ? theme.accent
                          : theme.accent.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      widget.localizations.startMonitoring,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                if (widget.onAutoStartChanged != null)
                  _buildAutoStartPill(theme, compact: false),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(InAppWebViewInspectorTheme theme) {
    final hasFilter = _selectedMethod != null ||
        _errorsOnly ||
        _slowOnly ||
        _searchQuery.trim().isNotEmpty;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasFilter ? Icons.filter_list_off : Icons.swap_horiz,
              size: 24,
              color: theme.textMuted,
            ),
            const SizedBox(height: 6),
            Text(
              hasFilter
                  ? widget.localizations.noMatchingRequests
                  : widget.localizations.noNetworkLogs,
              style: TextStyle(color: theme.textMuted, fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogRow(
    InAppWebViewInspectorNetworkLog log,
    InAppWebViewInspectorTheme theme,
  ) {
    final isExpanded = _expandedIds.contains(log.id);
    final isSlow = log.isSlow(widget.slowRequestThreshold);
    final methodColor = _methodColor(log.method, theme);
    final statusColor = _statusColor(log, theme);
    final statusLabel = log.statusCode?.toString() ?? 'ERR';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        color: log.isError
            ? theme.errorColor.withValues(alpha: 0.08)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
        border: Border(left: BorderSide(color: statusColor, width: 2.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () {
              setState(() {
                if (isExpanded) {
                  _expandedIds.remove(log.id);
                } else {
                  _expandedIds.add(log.id);
                }
              });
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 5, 4, 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _buildMiniPill(log.method, methodColor),
                      const SizedBox(width: 4),
                      _buildMiniPill(statusLabel, statusColor),
                      if (isSlow) ...[
                        const SizedBox(width: 4),
                        _buildMiniPill(
                          widget.localizations.slowBadge,
                          theme.warnColor,
                        ),
                      ],
                      const SizedBox(width: 5),
                      Text(
                        '${log.durationMs}ms',
                        style: TextStyle(
                          color: isSlow ? theme.warnColor : theme.textMuted,
                          fontSize: 9.5,
                          fontFamily: 'monospace',
                          fontWeight:
                              isSlow ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      Tooltip(
                        message: widget.localizations.copyCurlTooltip,
                        child: GestureDetector(
                          onTap: () => _copyText(log.toCurlCommand()),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: Icon(
                              Icons.terminal,
                              size: 13,
                              color: theme.textMuted,
                            ),
                          ),
                        ),
                      ),
                      Icon(
                        isExpanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        size: 14,
                        color: theme.textMuted,
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    log.displayUrl,
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 11,
                      fontFamily: 'monospace',
                    ),
                    maxLines: isExpanded ? null : 1,
                    overflow: isExpanded ? null : TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) _buildExpandedDetails(log, theme),
        ],
      ),
    );
  }

  Widget _buildMiniPill(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 8.5,
          fontWeight: FontWeight.w700,
          fontFamily: 'monospace',
        ),
      ),
    );
  }

  Widget _buildExpandedDetails(
    InAppWebViewInspectorNetworkLog log,
    InAppWebViewInspectorTheme theme,
  ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(6, 0, 6, 6),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: theme.surfaceSubtle,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: theme.border, width: 0.7),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  log.url,
                  style: TextStyle(
                    color: theme.textSecondary,
                    fontSize: 10,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => _copyText(log.toCurlCommand()),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: theme.accentSoft,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    widget.localizations.copyCurlTooltip,
                    style: TextStyle(
                      color: theme.accent,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (log.error != null) ...[
            const SizedBox(height: 6),
            Text(
              log.error!,
              style: TextStyle(
                color: theme.errorColor,
                fontSize: 10.5,
                fontFamily: 'monospace',
              ),
            ),
          ],
          if (log.requestHeaders.isNotEmpty) ...[
            const SizedBox(height: 6),
            _buildHeadersBlock(
              widget.localizations.requestHeadersLabel,
              log.requestHeaders,
              theme,
            ),
          ],
          if (log.requestBody != null) ...[
            const SizedBox(height: 6),
            _buildBodyBlock(
              cacheKey: '${log.id}:req',
              title: widget.localizations.requestBodyLabel,
              body: log.requestBody!,
              theme: theme,
            ),
          ],
          if (log.responseHeaders.isNotEmpty) ...[
            const SizedBox(height: 6),
            _buildHeadersBlock(
              widget.localizations.responseHeadersLabel,
              log.responseHeaders,
              theme,
            ),
          ],
          if (log.responseBody != null) ...[
            const SizedBox(height: 6),
            _buildBodyBlock(
              cacheKey: '${log.id}:res',
              title: widget.localizations.responseBodyLabel,
              body: log.responseBody!,
              theme: theme,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeadersBlock(
    String title,
    Map<String, String> headers,
    InAppWebViewInspectorTheme theme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: theme.textMuted,
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        for (final entry in headers.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 1),
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 10, fontFamily: 'monospace'),
                children: [
                  TextSpan(
                    text: '${entry.key}: ',
                    style: TextStyle(
                      color: theme.jsonKey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextSpan(
                    text: entry.value,
                    style: TextStyle(color: theme.textPrimary),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBodyBlock({
    required String cacheKey,
    required String title,
    required String body,
    required InAppWebViewInspectorTheme theme,
  }) {
    final isManuallyParsed = _manuallyParsedBodyKeys.contains(cacheKey);
    final isDeferredLargeJson = !isManuallyParsed &&
        InAppWebViewInspectorJsonTreeView.isLargeJsonPayload(body);
    final parsedJson =
        isDeferredLargeJson ? null : _getCachedParsedBody(cacheKey, body);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: TextStyle(
                color: theme.textMuted,
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => _copyText(body),
              child: Icon(Icons.copy, size: 11.5, color: theme.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 3),
        if (parsedJson != null)
          InAppWebViewInspectorJsonTreeView(
            data: parsedJson,
            rawText: body,
            theme: theme,
            localizations: widget.localizations,
            initialExpandedDepth: 1,
            onCopied: (_) => _showCopiedFeedback(),
          )
        else if (isDeferredLargeJson)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () {
                  setState(() {
                    _manuallyParsedBodyKeys.add(cacheKey);
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: theme.accentSoft,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: theme.accent, width: 0.8),
                  ),
                  child: Text(
                    '${widget.localizations.parseLargeJsonLabel} (${(body.length / 1024).toStringAsFixed(1)}KB)',
                    style: TextStyle(
                      color: theme.accent,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                body.length > 160 ? '${body.substring(0, 160)}...' : body,
                style: TextStyle(
                  color: theme.textSecondary,
                  fontSize: 10,
                  fontFamily: 'monospace',
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          )
        else
          Text(
            body,
            style: TextStyle(
              color: theme.textPrimary,
              fontSize: 10.5,
              fontFamily: 'monospace',
            ),
          ),
      ],
    );
  }
}

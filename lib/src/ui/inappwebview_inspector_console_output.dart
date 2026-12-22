import 'dart:async';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import '../core/inappwebview_inspector_interface.dart';
import '../utils/inappwebview_inspector_localizations.dart';
import 'inappwebview_inspector_json_tree_view.dart';
import 'inappwebview_inspector_theme.dart';

/// Console output panel with level filter chips, keyword search, bookmarking,
/// clipboard copy, and cached collapsible JSON tree rendering.
class InAppWebViewInspectorConsoleOutput extends StatefulWidget {
  final List<InAppWebViewInspectorConsoleMessage> consoleLogs;
  final ScrollController scrollController;
  final VoidCallback onClear;
  final InAppWebViewInspectorLocalizations localizations;
  final InAppWebViewInspectorTheme theme;

  const InAppWebViewInspectorConsoleOutput({
    super.key,
    required this.consoleLogs,
    required this.scrollController,
    required this.onClear,
    required this.localizations,
    this.theme = InAppWebViewInspectorTheme.dark,
  });

  @override
  State<InAppWebViewInspectorConsoleOutput> createState() =>
      _InAppWebViewInspectorConsoleOutputState();
}

class _InAppWebViewInspectorConsoleOutputState
    extends State<InAppWebViewInspectorConsoleOutput> {
  ConsoleMessageLevel? _selectedLevel;
  bool _bookmarksOnly = false;
  bool _isSearchOpen = false;
  String _searchQuery = '';
  String? _copiedBadgeText;
  Timer? _copiedTimer;

  final TextEditingController _searchController = TextEditingController();
  final Set<int> _bookmarkedLogIds = <int>{};
  final Set<int> _manuallyParsedLargeIds = <int>{};

  // Memoized derived state to avoid scanning all logs on every scroll frame.
  List<InAppWebViewInspectorConsoleMessage> _filteredLogs = const [];
  int _errorCount = 0;
  int _bookmarkCount = 0;

  @override
  void initState() {
    super.initState();
    _recomputeDerivedState();
  }

  @override
  void didUpdateWidget(covariant InAppWebViewInspectorConsoleOutput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.consoleLogs, widget.consoleLogs) ||
        oldWidget.consoleLogs.length != widget.consoleLogs.length) {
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
    final filtered = <InAppWebViewInspectorConsoleMessage>[];
    var errorCount = 0;
    var bookmarkCount = 0;

    for (final log in widget.consoleLogs) {
      if (log.level == ConsoleMessageLevel.ERROR) {
        errorCount++;
      }
      final isBookmarked = _bookmarkedLogIds.contains(identityHashCode(log));
      if (isBookmarked) {
        bookmarkCount++;
      }

      if (_bookmarksOnly && !isBookmarked) {
        continue;
      }
      if (_selectedLevel != null && log.level != _selectedLevel) {
        continue;
      }
      if (query.isNotEmpty) {
        final matchesMessage = log.message.toLowerCase().contains(query);
        final matchesWebView = log.webViewId.toLowerCase().contains(query);
        if (!matchesMessage && !matchesWebView) {
          continue;
        }
      }
      filtered.add(log);
    }

    _filteredLogs = filtered;
    _errorCount = errorCount;
    _bookmarkCount = bookmarkCount;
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

  void _copyLog(InAppWebViewInspectorConsoleMessage log) {
    Clipboard.setData(ClipboardData(text: log.message));
    _showCopiedFeedback();
  }

  void _toggleBookmark(InAppWebViewInspectorConsoleMessage log) {
    final id = identityHashCode(log);
    setState(() {
      if (_bookmarkedLogIds.contains(id)) {
        _bookmarkedLogIds.remove(id);
      } else {
        _bookmarkedLogIds.add(id);
      }
      _recomputeDerivedState();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;

    return Expanded(
      child: Container(
        margin: const EdgeInsets.fromLTRB(8, 6, 8, 8),
        decoration: BoxDecoration(
          color: theme.consoleBackground,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: theme.border, width: 1),
        ),
        child: Column(
          children: [
            _buildToolbar(theme, _filteredLogs.length),
            if (_isSearchOpen) _buildSearchBar(theme),
            _buildFilterChips(theme, _errorCount, _bookmarkCount),
            Divider(height: 1, thickness: 1, color: theme.border),
            Expanded(
              child: _filteredLogs.isEmpty
                  ? _buildEmptyState(theme)
                  : RepaintBoundary(
                      child: ListView.separated(
                        controller: widget.scrollController,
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
                        itemBuilder: (context, index) {
                          return _buildConsoleLogItem(
                            _filteredLogs[index],
                            theme,
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolbar(InAppWebViewInspectorTheme theme, int visibleCount) {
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
          Text(
            widget.localizations.consoleOutput,
            style: TextStyle(
              color: theme.textPrimary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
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
          const Spacer(),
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
            const SizedBox(width: 6),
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
            message: widget.localizations.clearConsoleTooltip,
            child: InkWell(
              borderRadius: BorderRadius.circular(4),
              onTap: () {
                _bookmarkedLogIds.clear();
                _manuallyParsedLargeIds.clear();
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

  Widget _buildSearchBar(InAppWebViewInspectorTheme theme) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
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
                  hintText: widget.localizations.searchPlaceholder,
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
    int bookmarkCount,
  ) {
    return Container(
      height: 30,
      color: theme.surfaceElevated,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        children: [
          _buildChip(
            label: widget.localizations.filterAll,
            isActive: _selectedLevel == null && !_bookmarksOnly,
            activeColor: theme.accent,
            theme: theme,
            onTap: () {
              setState(() {
                _selectedLevel = null;
                _bookmarksOnly = false;
                _recomputeDerivedState();
              });
            },
          ),
          const SizedBox(width: 4),
          _buildChip(
            label: 'LOG',
            isActive: _selectedLevel == ConsoleMessageLevel.LOG,
            activeColor: theme.logColor,
            theme: theme,
            onTap: () => _toggleLevel(ConsoleMessageLevel.LOG),
          ),
          const SizedBox(width: 4),
          _buildChip(
            label: 'WARN',
            isActive: _selectedLevel == ConsoleMessageLevel.WARNING,
            activeColor: theme.warnColor,
            theme: theme,
            onTap: () => _toggleLevel(ConsoleMessageLevel.WARNING),
          ),
          const SizedBox(width: 4),
          _buildChip(
            label: errorCount > 0 ? 'ERR ($errorCount)' : 'ERR',
            isActive: _selectedLevel == ConsoleMessageLevel.ERROR,
            activeColor: theme.errorColor,
            theme: theme,
            onTap: () => _toggleLevel(ConsoleMessageLevel.ERROR),
          ),
          const SizedBox(width: 4),
          _buildChip(
            label: 'DBG',
            isActive: _selectedLevel == ConsoleMessageLevel.DEBUG,
            activeColor: theme.debugColor,
            theme: theme,
            onTap: () => _toggleLevel(ConsoleMessageLevel.DEBUG),
          ),
          const SizedBox(width: 4),
          _buildChip(
            label: 'INFO',
            isActive: _selectedLevel == ConsoleMessageLevel.TIP,
            activeColor: theme.infoColor,
            theme: theme,
            onTap: () => _toggleLevel(ConsoleMessageLevel.TIP),
          ),
          const SizedBox(width: 4),
          _buildChip(
            label: bookmarkCount > 0
                ? '★ ${widget.localizations.filterBookmarks} ($bookmarkCount)'
                : '★ ${widget.localizations.filterBookmarks}',
            isActive: _bookmarksOnly,
            activeColor: theme.bookmarkColor,
            theme: theme,
            onTap: () {
              setState(() {
                _bookmarksOnly = !_bookmarksOnly;
                _recomputeDerivedState();
              });
            },
          ),
        ],
      ),
    );
  }

  void _toggleLevel(ConsoleMessageLevel level) {
    setState(() {
      _selectedLevel = _selectedLevel == level ? null : level;
      _recomputeDerivedState();
    });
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

  Widget _buildEmptyState(InAppWebViewInspectorTheme theme) {
    final hasActiveFilter = _selectedLevel != null ||
        _bookmarksOnly ||
        _searchQuery.trim().isNotEmpty;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasActiveFilter ? Icons.filter_list_off : Icons.terminal,
              size: 24,
              color: theme.textMuted,
            ),
            const SizedBox(height: 6),
            Text(
              hasActiveFilter
                  ? widget.localizations.noMatchingLogs
                  : widget.localizations.noLogs,
              style: TextStyle(color: theme.textMuted, fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConsoleLogItem(
    InAppWebViewInspectorConsoleMessage log,
    InAppWebViewInspectorTheme theme,
  ) {
    final logId = identityHashCode(log);
    final isResultMessage = log.message.startsWith('>>');
    final isBookmarked = _bookmarkedLogIds.contains(logId);
    final levelColor = theme.colorForLevel(log.level);
    final isManuallyParsed = _manuallyParsedLargeIds.contains(logId);
    final isDeferredLargeJson = !isManuallyParsed &&
        InAppWebViewInspectorJsonTreeView.isLargeJsonPayload(log.message);
    final parsedJson = isDeferredLargeJson
        ? null
        : InAppWebViewInspectorJsonTreeView.tryParseJsonPayloadForObject(
            log,
            log.message,
            maxLength: isManuallyParsed
                ? null
                : InAppWebViewInspectorJsonTreeView.defaultAutoParseMaxLength,
          );

    Color rowBackground = Colors.transparent;
    if (log.level == ConsoleMessageLevel.ERROR) {
      rowBackground = theme.errorColor.withValues(alpha: 0.08);
    } else if (log.level == ConsoleMessageLevel.WARNING) {
      rowBackground = theme.warnColor.withValues(alpha: 0.07);
    } else if (isBookmarked) {
      rowBackground = theme.bookmarkColor.withValues(alpha: 0.07);
    } else if (isResultMessage) {
      rowBackground = theme.accent.withValues(alpha: 0.05);
    }

    return GestureDetector(
      onLongPress: () => _copyLog(log),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 2),
        decoration: BoxDecoration(
          color: rowBackground,
          borderRadius: BorderRadius.circular(4),
          border: Border(
            left: BorderSide(
              color: isBookmarked ? theme.bookmarkColor : levelColor,
              width: 2.5,
            ),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(6, 4, 4, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: levelColor.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(
                    log.levelText,
                    style: TextStyle(
                      color: levelColor,
                      fontSize: 8.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  '${log.timestamp.hour.toString().padLeft(2, '0')}:'
                  '${log.timestamp.minute.toString().padLeft(2, '0')}:'
                  '${log.timestamp.second.toString().padLeft(2, '0')}',
                  style: TextStyle(
                    color: theme.textMuted,
                    fontSize: 9,
                    fontFamily: 'monospace',
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    '[${log.webViewId}]',
                    style: TextStyle(color: theme.textMuted, fontSize: 9),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Tooltip(
                  message: widget.localizations.bookmarkTooltip,
                  child: GestureDetector(
                    onTap: () => _toggleBookmark(log),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Icon(
                        isBookmarked ? Icons.star : Icons.star_border,
                        size: 13,
                        color: isBookmarked
                            ? theme.bookmarkColor
                            : theme.textMuted,
                      ),
                    ),
                  ),
                ),
                Tooltip(
                  message: widget.localizations.copyTooltip,
                  child: GestureDetector(
                    onTap: () => _copyLog(log),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Icon(Icons.copy, size: 12, color: theme.textMuted),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            if (parsedJson != null)
              InAppWebViewInspectorJsonTreeView(
                data: parsedJson,
                rawText: log.message,
                theme: theme,
                localizations: widget.localizations,
                initialExpandedDepth: 0,
                onCopied: (_) => _showCopiedFeedback(),
              )
            else if (isDeferredLargeJson)
              _buildLargeJsonPlaceholder(log, logId, theme)
            else
              Text(
                log.message,
                style: TextStyle(
                  color: log.level == ConsoleMessageLevel.ERROR
                      ? theme.errorColor
                      : isResultMessage
                          ? theme.resultText
                          : theme.textPrimary,
                  fontSize: 11.5,
                  height: 1.4,
                  fontFamily: 'monospace',
                ),
                maxLines: null,
                softWrap: true,
              ),
            if (log.source != null && log.line != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  '${log.source}:${log.line}',
                  style: TextStyle(color: theme.textMuted, fontSize: 8.5),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLargeJsonPlaceholder(
    InAppWebViewInspectorConsoleMessage log,
    int logId,
    InAppWebViewInspectorTheme theme,
  ) {
    final sizeKb = (log.message.length / 1024).toStringAsFixed(1);
    final preview = log.message.length > 160
        ? '${log.message.substring(0, 160)}...'
        : log.message;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              _manuallyParsedLargeIds.add(logId);
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: theme.accentSoft,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: theme.accent, width: 0.8),
            ),
            child: Text(
              '${widget.localizations.parseLargeJsonLabel} (${sizeKb}KB)',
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
          preview,
          style: TextStyle(
            color: theme.textSecondary,
            fontSize: 10.5,
            height: 1.35,
            fontFamily: 'monospace',
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

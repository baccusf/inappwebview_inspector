import 'dart:async';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/inappwebview_inspector_interface.dart';
import '../services/inappwebview_inspector_storage_service.dart';
import '../utils/inappwebview_inspector_localizations.dart';
import 'inappwebview_inspector_json_tree_view.dart';
import 'inappwebview_inspector_theme.dart';

/// DevTools Storage & Cookies inspector tab supporting `localStorage`,
/// `sessionStorage`, and `document.cookie` CRUD operations.
class InAppWebViewInspectorStorageTab extends StatefulWidget {
  final InAppWebViewInspectorInstance? activeWebView;
  final InAppWebViewInspectorLocalizations localizations;
  final InAppWebViewInspectorTheme theme;

  const InAppWebViewInspectorStorageTab({
    super.key,
    required this.activeWebView,
    required this.localizations,
    this.theme = InAppWebViewInspectorTheme.dark,
  });

  @override
  State<InAppWebViewInspectorStorageTab> createState() =>
      _InAppWebViewInspectorStorageTabState();
}

class _InAppWebViewInspectorStorageTabState
    extends State<InAppWebViewInspectorStorageTab> {
  InAppWebViewInspectorStorageType _selectedType =
      InAppWebViewInspectorStorageType.localStorage;
  List<InAppWebViewInspectorStorageEntry> _entries = const [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  bool _isComposerOpen = false;
  String? _editingOriginalKey;

  String? _copiedBadgeText;
  Timer? _copiedTimer;

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _keyController = TextEditingController();
  final TextEditingController _valueController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  @override
  void didUpdateWidget(covariant InAppWebViewInspectorStorageTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldView = oldWidget.activeWebView;
    final newView = widget.activeWebView;
    if (oldView?.id != newView?.id || oldView?.url != newView?.url) {
      _closeComposer();
      _loadEntries();
    }
  }

  @override
  void dispose() {
    _copiedTimer?.cancel();
    _searchController.dispose();
    _keyController.dispose();
    _valueController.dispose();
    super.dispose();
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

  Future<void> _loadEntries() async {
    final activeWebView = widget.activeWebView;
    if (activeWebView == null) {
      if (mounted) {
        setState(() {
          _entries = const [];
          _errorMessage = null;
          _isLoading = false;
        });
      }
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await InAppWebViewInspectorStorageService.fetchEntries(
      activeWebView.controller,
      _selectedType,
      url: activeWebView.url,
    );

    if (!mounted) {
      return;
    }
    setState(() {
      _isLoading = false;
      if (result.hasError) {
        _errorMessage = result.error;
        _entries = const [];
      } else {
        _errorMessage = null;
        _entries = result.entries;
      }
    });
  }

  void _selectStorageType(InAppWebViewInspectorStorageType type) {
    if (_selectedType == type) {
      return;
    }
    setState(() {
      _selectedType = type;
      _isComposerOpen = false;
      _editingOriginalKey = null;
    });
    _loadEntries();
  }

  void _openAddComposer() {
    _keyController.clear();
    _valueController.clear();
    setState(() {
      _isComposerOpen = true;
      _editingOriginalKey = null;
    });
  }

  void _openEditComposer(InAppWebViewInspectorStorageEntry entry) {
    _keyController.text = entry.key;
    _valueController.text = entry.value;
    setState(() {
      _isComposerOpen = true;
      _editingOriginalKey = entry.key;
    });
  }

  void _closeComposer() {
    if (!_isComposerOpen && _editingOriginalKey == null) {
      return;
    }
    _keyController.clear();
    _valueController.clear();
    setState(() {
      _isComposerOpen = false;
      _editingOriginalKey = null;
    });
  }

  Future<void> _saveComposer() async {
    final activeWebView = widget.activeWebView;
    if (activeWebView == null) {
      return;
    }
    final key = _keyController.text.trim();
    if (key.isEmpty) {
      return;
    }
    final value = _valueController.text;

    if (_editingOriginalKey != null && _editingOriginalKey != key) {
      await InAppWebViewInspectorStorageService.removeEntry(
        activeWebView.controller,
        _selectedType,
        _editingOriginalKey!,
        url: activeWebView.url,
      );
    }

    final error = await InAppWebViewInspectorStorageService.setEntry(
      activeWebView.controller,
      _selectedType,
      key,
      value,
      url: activeWebView.url,
    );

    if (!mounted) {
      return;
    }

    if (error != null) {
      setState(() {
        _errorMessage = error;
      });
      return;
    }

    _closeComposer();
    await _loadEntries();
  }

  Future<void> _deleteEntry(InAppWebViewInspectorStorageEntry entry) async {
    final activeWebView = widget.activeWebView;
    if (activeWebView == null) {
      return;
    }

    final error = await InAppWebViewInspectorStorageService.removeEntry(
      activeWebView.controller,
      _selectedType,
      entry.key,
      url: activeWebView.url,
      domain: entry.domain,
      path: entry.path,
    );
    if (!mounted) {
      return;
    }
    if (error != null) {
      setState(() {
        _errorMessage = error;
      });
      return;
    }
    await _loadEntries();
  }

  Future<void> _clearAllEntries() async {
    final activeWebView = widget.activeWebView;
    if (activeWebView == null) {
      return;
    }

    final error = await InAppWebViewInspectorStorageService.clearAll(
      activeWebView.controller,
      _selectedType,
      url: activeWebView.url,
    );
    if (!mounted) {
      return;
    }
    if (error != null) {
      setState(() {
        _errorMessage = error;
      });
      return;
    }
    _closeComposer();
    await _loadEntries();
  }

  void _copyEntry(InAppWebViewInspectorStorageEntry entry) {
    Clipboard.setData(ClipboardData(text: '${entry.key}=${entry.value}'));
    _showCopiedFeedback();
  }

  List<InAppWebViewInspectorStorageEntry> _filteredEntries() {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return _entries;
    }
    return _entries.where((entry) {
      return entry.key.toLowerCase().contains(query) ||
          entry.value.toLowerCase().contains(query) ||
          (entry.domain?.toLowerCase().contains(query) ?? false) ||
          (entry.isHttpOnly && 'httponly'.contains(query)) ||
          (entry.isSecure && 'secure'.contains(query));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final filtered = _filteredEntries();
    final hasWebView = widget.activeWebView != null;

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
            _buildToolbar(theme, hasWebView),
            _buildSegmentBar(theme),
            if (hasWebView) _buildSearchBar(theme),
            if (_isComposerOpen && hasWebView) _buildComposer(theme),
            Divider(height: 1, thickness: 1, color: theme.border),
            Expanded(
              child: !hasWebView
                  ? _buildEmptyState(
                      theme,
                      Icons.web_asset_off,
                      widget.localizations.noWebViewAvailable,
                    )
                  : _isLoading
                      ? Center(
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: theme.accent,
                            ),
                          ),
                        )
                      : _errorMessage != null
                          ? _buildErrorState(theme)
                          : filtered.isEmpty
                              ? _buildEmptyState(
                                  theme,
                                  Icons.storage_outlined,
                                  widget.localizations.noStorageEntries,
                                )
                              : RepaintBoundary(
                                  child: ListView.separated(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    addAutomaticKeepAlives: false,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 4,
                                    ),
                                    itemCount: filtered.length,
                                    separatorBuilder: (_, __) => Divider(
                                      height: 1,
                                      thickness: 0.5,
                                      color:
                                          theme.border.withValues(alpha: 0.6),
                                    ),
                                    itemBuilder: (context, index) =>
                                        _buildEntryRow(filtered[index], theme),
                                  ),
                                ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolbar(InAppWebViewInspectorTheme theme, bool hasWebView) {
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
            _selectedType.label,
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
              '${_entries.length}',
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
            const SizedBox(width: 4),
          ],
          _buildActionIcon(
            icon: Icons.add,
            tooltip: widget.localizations.addEntryTooltip,
            color: _isComposerOpen ? theme.accent : theme.textSecondary,
            onTap: hasWebView
                ? () {
                    if (_isComposerOpen && _editingOriginalKey == null) {
                      _closeComposer();
                    } else {
                      _openAddComposer();
                    }
                  }
                : null,
          ),
          _buildActionIcon(
            icon: Icons.refresh,
            tooltip: widget.localizations.refreshTooltip,
            color: theme.textSecondary,
            onTap: hasWebView ? _loadEntries : null,
          ),
          _buildActionIcon(
            icon: Icons.delete_outline,
            tooltip: widget.localizations.clearAllTooltip,
            color: theme.textSecondary,
            onTap: hasWebView ? _clearAllEntries : null,
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentBar(InAppWebViewInspectorTheme theme) {
    return Container(
      height: 30,
      color: theme.surfaceElevated,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        children: InAppWebViewInspectorStorageType.values.map((type) {
          final isSelected = _selectedType == type;
          return Padding(
            padding: const EdgeInsets.only(right: 4),
            child: GestureDetector(
              onTap: () => _selectStorageType(type),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected ? theme.accentSoft : theme.surfaceSubtle,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? theme.accent : theme.border,
                    width: 0.8,
                  ),
                ),
                child: Center(
                  child: Text(
                    type.label,
                    style: TextStyle(
                      color: isSelected ? theme.accent : theme.textSecondary,
                      fontSize: 9.5,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildActionIcon({
    required IconData icon,
    required String tooltip,
    required Color color,
    required VoidCallback? onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(4),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Icon(
            icon,
            size: 15,
            color: onTap == null ? color.withValues(alpha: 0.4) : color,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(InAppWebViewInspectorTheme theme) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 2, 8, 5),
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
                  });
                },
                style: TextStyle(color: theme.textPrimary, fontSize: 11),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: widget.localizations.storageSearchPlaceholder,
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

  Widget _buildComposer(InAppWebViewInspectorTheme theme) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      decoration: BoxDecoration(
        color: theme.surfaceSubtle,
        border: Border(top: BorderSide(color: theme.border, width: 0.8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                flex: 2,
                child: _buildCompactTextField(
                  controller: _keyController,
                  hint: widget.localizations.keyPlaceholder,
                  theme: theme,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 3,
                child: _buildCompactTextField(
                  controller: _valueController,
                  hint: widget.localizations.valuePlaceholder,
                  theme: theme,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              GestureDetector(
                onTap: _closeComposer,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: theme.surfaceElevated,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: theme.border, width: 0.8),
                  ),
                  child: Text(
                    widget.localizations.cancel,
                    style: TextStyle(
                      color: theme.textSecondary,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: _saveComposer,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: theme.accent,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    widget.localizations.save,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompactTextField({
    required TextEditingController controller,
    required String hint,
    required InAppWebViewInspectorTheme theme,
  }) {
    return Container(
      height: 28,
      decoration: BoxDecoration(
        color: theme.consoleBackground,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: theme.border, width: 0.8),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: TextField(
        controller: controller,
        style: TextStyle(
          color: theme.textPrimary,
          fontSize: 11,
          fontFamily: 'monospace',
        ),
        decoration: InputDecoration(
          isDense: true,
          hintText: hint,
          hintStyle: TextStyle(color: theme.textMuted, fontSize: 10.5),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 6),
        ),
      ),
    );
  }

  Widget _buildEntryRow(
    InAppWebViewInspectorStorageEntry entry,
    InAppWebViewInspectorTheme theme,
  ) {
    final parsedJson =
        InAppWebViewInspectorJsonTreeView.tryParseJsonPayloadForObject(
      entry,
      entry.value,
      maxLength: InAppWebViewInspectorJsonTreeView.defaultAutoParseMaxLength,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        entry.key,
                        style: TextStyle(
                          color: theme.jsonKey,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'monospace',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (entry.isHttpOnly) ...[
                      const SizedBox(width: 4),
                      _buildCookieBadge(
                        label: 'HttpOnly',
                        color: theme.warnColor,
                      ),
                    ],
                    if (entry.isSecure) ...[
                      const SizedBox(width: 4),
                      _buildCookieBadge(
                        label: 'Secure',
                        color: theme.logColor,
                      ),
                    ],
                  ],
                ),
              ),
              Tooltip(
                message: widget.localizations.copyTooltip,
                child: GestureDetector(
                  onTap: () => _copyEntry(entry),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Icon(Icons.copy, size: 12, color: theme.textMuted),
                  ),
                ),
              ),
              Tooltip(
                message: widget.localizations.editTooltip,
                child: GestureDetector(
                  onTap: () => _openEditComposer(entry),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Icon(Icons.edit, size: 12, color: theme.textMuted),
                  ),
                ),
              ),
              Tooltip(
                message: widget.localizations.deleteTooltip,
                child: GestureDetector(
                  onTap: () => _deleteEntry(entry),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Icon(
                      Icons.close,
                      size: 13,
                      color: theme.errorColor.withValues(alpha: 0.85),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          if (parsedJson != null)
            InAppWebViewInspectorJsonTreeView(
              data: parsedJson,
              rawText: entry.value,
              theme: theme,
              localizations: widget.localizations,
              initialExpandedDepth: 0,
              onCopied: (_) => _showCopiedFeedback(),
            )
          else
            Text(
              entry.value.isEmpty ? '""' : entry.value,
              style: TextStyle(
                color:
                    entry.value.isEmpty ? theme.textMuted : theme.textPrimary,
                fontSize: 11,
                height: 1.35,
                fontFamily: 'monospace',
              ),
              softWrap: true,
            ),
        ],
      ),
    );
  }

  Widget _buildErrorState(InAppWebViewInspectorTheme theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 22, color: theme.errorColor),
            const SizedBox(height: 6),
            Text(
              widget.localizations.storageLoadFailed,
              style: TextStyle(
                color: theme.errorColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 4),
              Text(
                _errorMessage!,
                style: TextStyle(color: theme.textMuted, fontSize: 10),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCookieBadge({required String label, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: color.withValues(alpha: 0.45), width: 0.6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 8.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  Widget _buildEmptyState(
    InAppWebViewInspectorTheme theme,
    IconData icon,
    String message,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24, color: theme.textMuted),
            const SizedBox(height: 6),
            Text(
              message,
              style: TextStyle(color: theme.textMuted, fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

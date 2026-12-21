import 'dart:async';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import '../core/inappwebview_inspector_interface.dart';
import '../services/inappwebview_inspector_page_info_service.dart';
import '../utils/inappwebview_inspector_localizations.dart';
import 'inappwebview_inspector_theme.dart';

/// DevTools Navigation & Page Info tab providing browser navigation controls
/// (Back, Forward, Reload, URL bar) and live page/environment diagnostics.
class InAppWebViewInspectorInfoTab extends StatefulWidget {
  final InAppWebViewInspectorInstance? activeWebView;
  final ValueChanged<String>? onNavigate;
  final InAppWebViewInspectorLocalizations localizations;
  final InAppWebViewInspectorTheme theme;

  const InAppWebViewInspectorInfoTab({
    super.key,
    required this.activeWebView,
    this.onNavigate,
    required this.localizations,
    this.theme = InAppWebViewInspectorTheme.dark,
  });

  @override
  State<InAppWebViewInspectorInfoTab> createState() =>
      _InAppWebViewInspectorInfoTabState();
}

class _InAppWebViewInspectorInfoTabState
    extends State<InAppWebViewInspectorInfoTab> {
  final TextEditingController _urlController = TextEditingController();
  final FocusNode _urlFocusNode = FocusNode();

  InAppWebViewInspectorPageInfo? _pageInfo;
  bool _isLoading = false;
  String? _copiedBadgeText;
  Timer? _copiedTimer;

  @override
  void initState() {
    super.initState();
    _syncUrlField();
    _loadPageInfo();
  }

  @override
  void didUpdateWidget(covariant InAppWebViewInspectorInfoTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldView = oldWidget.activeWebView;
    final newView = widget.activeWebView;
    if (oldView?.id != newView?.id || oldView?.url != newView?.url) {
      if (!_urlFocusNode.hasFocus) {
        _syncUrlField();
      }
      _loadPageInfo();
    }
  }

  @override
  void dispose() {
    _copiedTimer?.cancel();
    _urlController.dispose();
    _urlFocusNode.dispose();
    super.dispose();
  }

  void _syncUrlField() {
    final url = widget.activeWebView?.url ?? '';
    _urlController.text = url;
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

  void _copyValue(String value) {
    if (value.isEmpty || value == '—') {
      return;
    }
    Clipboard.setData(ClipboardData(text: value));
    _showCopiedFeedback();
  }

  Future<void> _loadPageInfo() async {
    final activeWebView = widget.activeWebView;
    if (activeWebView == null) {
      if (mounted) {
        setState(() {
          _pageInfo = null;
          _isLoading = false;
        });
      }
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final info = await InAppWebViewInspectorPageInfoService.fetchPageInfo(
      activeWebView.controller,
    );

    if (!mounted) {
      return;
    }
    setState(() {
      _isLoading = false;
      _pageInfo = info;
      if (!_urlFocusNode.hasFocus && info.url.isNotEmpty) {
        _urlController.text = info.url;
      }
    });
  }

  Future<void> _navigateToUrl() async {
    final activeWebView = widget.activeWebView;
    if (activeWebView == null) {
      return;
    }
    final normalized = InAppWebViewInspectorPageInfoService.normalizeUrl(
      _urlController.text,
    );
    if (normalized.isEmpty) {
      return;
    }

    _urlFocusNode.unfocus();
    _urlController.text = normalized;

    try {
      await activeWebView.controller.loadUrl(
        urlRequest: URLRequest(url: WebUri(normalized)),
      );
      widget.onNavigate?.call(normalized);
      await _loadPageInfo();
    } catch (_) {
      // Ignore navigation exceptions on detached WebViews
    }
  }

  Future<void> _goBack() async {
    final activeWebView = widget.activeWebView;
    if (activeWebView == null) {
      return;
    }
    try {
      await activeWebView.controller.goBack();
      await _loadPageInfo();
    } catch (_) {
      // Ignore navigation errors
    }
  }

  Future<void> _goForward() async {
    final activeWebView = widget.activeWebView;
    if (activeWebView == null) {
      return;
    }
    try {
      await activeWebView.controller.goForward();
      await _loadPageInfo();
    } catch (_) {
      // Ignore navigation errors
    }
  }

  Future<void> _reload() async {
    final activeWebView = widget.activeWebView;
    if (activeWebView == null) {
      return;
    }
    try {
      await activeWebView.controller.reload();
      await _loadPageInfo();
    } catch (_) {
      // Ignore reload errors
    }
  }

  Color _readyStateColor(String readyState, InAppWebViewInspectorTheme theme) {
    switch (readyState.toLowerCase()) {
      case 'complete':
        return theme.logColor;
      case 'interactive':
        return theme.warnColor;
      case 'loading':
        return theme.debugColor;
      default:
        return theme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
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
            _buildNavigationBar(theme, hasWebView),
            Divider(height: 1, thickness: 1, color: theme.border),
            _buildSectionHeader(theme, hasWebView),
            Divider(height: 1, thickness: 0.6, color: theme.border),
            Expanded(
              child: !hasWebView
                  ? _buildEmptyState(theme)
                  : _isLoading && _pageInfo == null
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
                      : _buildPageInfoContent(theme),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationBar(
    InAppWebViewInspectorTheme theme,
    bool hasWebView,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 5, 6, 5),
      decoration: BoxDecoration(
        color: theme.surfaceElevated,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(7),
          topRight: Radius.circular(7),
        ),
      ),
      child: Row(
        children: [
          _buildNavIcon(
            icon: Icons.arrow_back_ios_new,
            tooltip: widget.localizations.backTooltip,
            theme: theme,
            onTap: hasWebView ? _goBack : null,
          ),
          _buildNavIcon(
            icon: Icons.arrow_forward_ios,
            tooltip: widget.localizations.forwardTooltip,
            theme: theme,
            onTap: hasWebView ? _goForward : null,
          ),
          _buildNavIcon(
            icon: Icons.refresh,
            tooltip: widget.localizations.reloadTooltip,
            theme: theme,
            onTap: hasWebView ? _reload : null,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Container(
              height: 28,
              decoration: BoxDecoration(
                color: theme.surfaceSubtle,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: theme.border, width: 0.8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: TextField(
                controller: _urlController,
                focusNode: _urlFocusNode,
                enabled: hasWebView,
                textInputAction: TextInputAction.go,
                onSubmitted: (_) => _navigateToUrl(),
                style: TextStyle(
                  color: theme.textPrimary,
                  fontSize: 11,
                  fontFamily: 'monospace',
                ),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: widget.localizations.urlPlaceholder,
                  hintStyle: TextStyle(color: theme.textMuted, fontSize: 10.5),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 6),
                ),
              ),
            ),
          ),
          const SizedBox(width: 5),
          GestureDetector(
            onTap: hasWebView ? _navigateToUrl : null,
            child: Container(
              height: 28,
              padding: const EdgeInsets.symmetric(horizontal: 9),
              decoration: BoxDecoration(
                color: hasWebView
                    ? theme.accent
                    : theme.accent.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Center(
                child: Text(
                  widget.localizations.goTooltip,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavIcon({
    required IconData icon,
    required String tooltip,
    required InAppWebViewInspectorTheme theme,
    required VoidCallback? onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(4),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(
            icon,
            size: 13.5,
            color: onTap == null
                ? theme.textSecondary.withValues(alpha: 0.4)
                : theme.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    InAppWebViewInspectorTheme theme,
    bool hasWebView,
  ) {
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      color: theme.surfaceElevated,
      child: Row(
        children: [
          Text(
            widget.localizations.pageInfoTitle,
            style: TextStyle(
              color: theme.textPrimary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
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
            message: widget.localizations.refreshTooltip,
            child: InkWell(
              borderRadius: BorderRadius.circular(4),
              onTap: hasWebView ? _loadPageInfo : null,
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: Icon(
                  Icons.sync,
                  size: 14,
                  color: hasWebView
                      ? theme.textSecondary
                      : theme.textSecondary.withValues(alpha: 0.4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageInfoContent(InAppWebViewInspectorTheme theme) {
    final info = _pageInfo ?? const InAppWebViewInspectorPageInfo();
    final effectiveUrl =
        info.url.isNotEmpty ? info.url : (widget.activeWebView?.url ?? '');
    final readyState = info.readyState.isEmpty ? '—' : info.readyState;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(8),
      children: [
        if (info.hasError) ...[
          Container(
            padding: const EdgeInsets.all(8),
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: theme.errorColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: theme.errorColor.withValues(alpha: 0.4),
              ),
            ),
            child: Text(
              info.error!,
              style: TextStyle(color: theme.errorColor, fontSize: 10.5),
            ),
          ),
        ],
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                label: widget.localizations.readyStateLabel,
                value: readyState,
                valueColor: _readyStateColor(readyState, theme),
                theme: theme,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _buildMetricTile(
                label: widget.localizations.loadTimeLabel,
                value: info.formattedLoadTime,
                theme: theme,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                label: widget.localizations.viewportLabel,
                value: info.formattedViewport,
                theme: theme,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _buildMetricTile(
                label: widget.localizations.domNodesLabel,
                value: info.domNodeCount > 0 ? '${info.domNodeCount}' : '—',
                theme: theme,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _buildDetailCard(
          label: widget.localizations.pageTitleLabel,
          value: info.title.isEmpty ? '—' : info.title,
          theme: theme,
        ),
        const SizedBox(height: 6),
        _buildDetailCard(
          label: widget.localizations.pageUrlLabel,
          value: effectiveUrl.isEmpty ? '—' : effectiveUrl,
          theme: theme,
        ),
        const SizedBox(height: 6),
        _buildDetailCard(
          label: widget.localizations.userAgentLabel,
          value: info.userAgent.isEmpty ? '—' : info.userAgent,
          theme: theme,
        ),
      ],
    );
  }

  Widget _buildMetricTile({
    required String label,
    required String value,
    required InAppWebViewInspectorTheme theme,
    Color? valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: theme.surfaceSubtle,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: theme.border, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: theme.textMuted,
              fontSize: 9.5,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? theme.textPrimary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              fontFamily: 'monospace',
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailCard({
    required String label,
    required String value,
    required InAppWebViewInspectorTheme theme,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: theme.surfaceSubtle,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: theme.border, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: theme.textMuted,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Tooltip(
                message: widget.localizations.copyTooltip,
                child: GestureDetector(
                  onTap: () => _copyValue(value),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Icon(Icons.copy, size: 12, color: theme.textMuted),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              color: value == '—' ? theme.textMuted : theme.textPrimary,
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

  Widget _buildEmptyState(InAppWebViewInspectorTheme theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.info_outline, size: 24, color: theme.textMuted),
            const SizedBox(height: 6),
            Text(
              widget.localizations.noWebViewAvailable,
              style: TextStyle(color: theme.textMuted, fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

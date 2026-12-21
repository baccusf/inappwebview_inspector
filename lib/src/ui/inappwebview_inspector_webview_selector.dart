// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../core/inappwebview_inspector_interface.dart';
import '../utils/inappwebview_inspector_constants.dart';
import '../utils/inappwebview_inspector_localizations.dart';
import 'inappwebview_inspector_theme.dart';

/// Formats a WebView identifier and URL into a compact display label.
String formatInAppWebViewDisplayText(
  String webViewId,
  String url,
  InAppWebViewInspectorLocalizations localizations,
) {
  try {
    if (url.isEmpty) {
      return '$webViewId (${localizations.loadingUrl})';
    }

    final uri = Uri.parse(url);
    String host = uri.host;

    if (host.isEmpty) {
      if (uri.scheme.isNotEmpty) {
        host = '${uri.scheme}://';
      } else {
        host = url;
      }
    }

    return '$webViewId ($host)';
  } catch (_) {
    final displayUrl = url.isEmpty ? localizations.noUrl : url;
    return '$webViewId ($displayUrl)';
  }
}

/// Compact single-row active WebView selector bar.
class InAppWebViewInspectorWebViewSelector extends StatelessWidget {
  final String activeWebViewId;
  final Map<String, InAppWebViewInspectorInstance> webViews;
  final bool isDropdownOpen;
  final bool isDragging;
  final VoidCallback onToggleDropdown;
  final InAppWebViewInspectorLocalizations localizations;
  final InAppWebViewInspectorTheme theme;

  const InAppWebViewInspectorWebViewSelector({
    super.key,
    required this.activeWebViewId,
    required this.webViews,
    required this.isDropdownOpen,
    required this.isDragging,
    required this.onToggleDropdown,
    required this.localizations,
    this.theme = InAppWebViewInspectorTheme.dark,
  });

  String _getDisplayText() {
    final webView = webViews[activeWebViewId];
    if (activeWebViewId.isEmpty || webView == null) {
      return localizations.noWebViewAvailable;
    }
    return formatInAppWebViewDisplayText(
      activeWebViewId,
      webView.url,
      localizations,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasActive =
        activeWebViewId.isNotEmpty && webViews.containsKey(activeWebViewId);

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
      child: GestureDetector(
        onTap: isDragging ? null : onToggleDropdown,
        child: Container(
          height: 32,
          decoration: BoxDecoration(
            color: theme.surfaceSubtle,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(
              color: isDropdownOpen ? theme.accent : theme.border,
              width: 1,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: hasActive ? theme.logColor : theme.textMuted,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                localizations.activeWebView,
                style: TextStyle(
                  color: theme.textMuted,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  _getDisplayText(),
                  style: TextStyle(
                    color: hasActive ? theme.textPrimary : theme.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(
                isDropdownOpen
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
                color: theme.textSecondary,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dropdown popup listing all registered WebViews.
class InAppWebViewInspectorWebViewDropdown extends StatelessWidget {
  final String activeWebViewId;
  final Map<String, InAppWebViewInspectorInstance> webViews;
  final ValueChanged<String> onSelectWebView;
  final InAppWebViewInspectorLocalizations localizations;
  final InAppWebViewInspectorTheme theme;

  const InAppWebViewInspectorWebViewDropdown({
    super.key,
    required this.activeWebViewId,
    required this.webViews,
    required this.onSelectWebView,
    required this.localizations,
    this.theme = InAppWebViewInspectorTheme.dark,
  });

  @override
  Widget build(BuildContext context) {
    if (webViews.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        child: Text(
          localizations.noWebViewAvailable,
          style: TextStyle(
            color: theme.textMuted,
            fontSize: 11.5,
          ),
        ),
      );
    }

    return Container(
      constraints: const BoxConstraints(
        maxHeight: InAppWebViewInspectorConstants.dropdownMaxHeight,
      ),
      decoration: BoxDecoration(
        color: theme.surfaceElevated,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.border, width: 1),
      ),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(4),
        children: webViews.entries.map((entry) {
          final isSelected = entry.key == activeWebViewId;
          return InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: () => onSelectWebView(entry.key),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: isSelected ? theme.accentSoft : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: entry.value.isVisible
                          ? theme.logColor
                          : theme.textMuted,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      formatInAppWebViewDisplayText(
                        entry.key,
                        entry.value.url,
                        localizations,
                      ),
                      style: TextStyle(
                        color: isSelected ? theme.accent : theme.textPrimary,
                        fontSize: 11.5,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (isSelected)
                    Icon(
                      Icons.check,
                      color: theme.accent,
                      size: 15,
                    ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

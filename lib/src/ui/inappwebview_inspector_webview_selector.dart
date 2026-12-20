// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../core/inappwebview_inspector_interface.dart';
import '../utils/inappwebview_inspector_constants.dart';
import '../utils/inappwebview_inspector_localizations.dart';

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

/// Active WebView selector bar inside the inspector.
class InAppWebViewInspectorWebViewSelector extends StatelessWidget {
  final String activeWebViewId;
  final Map<String, InAppWebViewInspectorInstance> webViews;
  final bool isDropdownOpen;
  final bool isDragging;
  final VoidCallback onToggleDropdown;
  final InAppWebViewInspectorLocalizations localizations;

  const InAppWebViewInspectorWebViewSelector({
    super.key,
    required this.activeWebViewId,
    required this.webViews,
    required this.isDropdownOpen,
    required this.isDragging,
    required this.onToggleDropdown,
    required this.localizations,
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
    return Container(
      padding: const EdgeInsets.all(
        InAppWebViewInspectorConstants.defaultPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localizations.activeWebView,
            style: const TextStyle(
              color: Colors.white,
              fontSize: InAppWebViewInspectorConstants.defaultFontSize,
            ),
          ),
          const SizedBox(height: InAppWebViewInspectorConstants.smallPadding),
          GestureDetector(
            onTap: isDragging ? null : onToggleDropdown,
            child: Container(
              height: InAppWebViewInspectorConstants.defaultInputFieldHeight,
              decoration: BoxDecoration(
                color: Colors.grey.shade700,
                borderRadius: BorderRadius.circular(
                  InAppWebViewInspectorConstants.smallBorderRadius,
                ),
                border: Border.all(
                  color: isDropdownOpen ? Colors.blue : Colors.transparent,
                  width: InAppWebViewInspectorConstants.defaultBorderWidth,
                ),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: InAppWebViewInspectorConstants.defaultPadding,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _getDisplayText(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize:
                            InAppWebViewInspectorConstants.defaultFontSize,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.fade,
                    ),
                  ),
                  Icon(
                    isDropdownOpen
                        ? Icons.arrow_drop_up
                        : Icons.arrow_drop_down,
                    color: Colors.white,
                    size: InAppWebViewInspectorConstants.defaultIconSize,
                  ),
                ],
              ),
            ),
          ),
        ],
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

  const InAppWebViewInspectorWebViewDropdown({
    super.key,
    required this.activeWebViewId,
    required this.webViews,
    required this.onSelectWebView,
    required this.localizations,
  });

  @override
  Widget build(BuildContext context) {
    if (webViews.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(
          InAppWebViewInspectorConstants.largePadding,
        ),
        child: Text(
          localizations.noWebViewAvailable,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: InAppWebViewInspectorConstants.defaultFontSize,
          ),
        ),
      );
    }

    return Container(
      constraints: const BoxConstraints(
        maxHeight: InAppWebViewInspectorConstants.dropdownMaxHeight,
      ),
      child: ListView(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        children: webViews.entries.map((entry) {
          final isSelected = entry.key == activeWebViewId;
          return InkWell(
            onTap: () => onSelectWebView(entry.key),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: InAppWebViewInspectorConstants.largePadding,
                vertical: InAppWebViewInspectorConstants.defaultPadding,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.blue.withValues(
                        alpha: InAppWebViewInspectorConstants.selectedItemAlpha,
                      )
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(
                  InAppWebViewInspectorConstants.smallBorderRadius,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: InAppWebViewInspectorConstants.statusDotSize,
                    height: InAppWebViewInspectorConstants.statusDotSize,
                    decoration: BoxDecoration(
                      color: entry.value.isVisible ? Colors.green : Colors.grey,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(
                    width: InAppWebViewInspectorConstants.defaultPadding,
                  ),
                  Expanded(
                    child: Text(
                      formatInAppWebViewDisplayText(
                        entry.key,
                        entry.value.url,
                        localizations,
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize:
                            InAppWebViewInspectorConstants.defaultFontSize,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.fade,
                    ),
                  ),
                  if (isSelected)
                    const Icon(
                      Icons.check,
                      color: Colors.blue,
                      size: InAppWebViewInspectorConstants.defaultIconSize,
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

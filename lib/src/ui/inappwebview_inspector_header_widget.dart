// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../utils/inappwebview_inspector_localizations.dart';
import 'inappwebview_inspector_theme.dart';

/// Size modes for WebView inspector overlay window.
enum InAppWebViewInspectorSizeMode {
  minimal,
  medium,
  maximized,
}

/// Header widget for InAppWebView Inspector.
/// Handles drag grip, title display, and window control buttons.
class InAppWebViewInspectorHeaderWidget extends StatelessWidget {
  final InAppWebViewInspectorSizeMode currentSizeMode;
  final VoidCallback onMinimize;
  final VoidCallback onMedium;
  final VoidCallback onMaximize;
  final VoidCallback onClose;
  final VoidCallback? onInspectElement;
  final bool isElementPickerActive;
  final InAppWebViewInspectorLocalizations localizations;
  final InAppWebViewInspectorTheme theme;

  const InAppWebViewInspectorHeaderWidget({
    super.key,
    required this.currentSizeMode,
    required this.onMinimize,
    required this.onMedium,
    required this.onMaximize,
    required this.onClose,
    this.onInspectElement,
    this.isElementPickerActive = false,
    this.localizations = InAppWebViewInspectorLocalizations.english,
    this.theme = InAppWebViewInspectorTheme.dark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: theme.surfaceElevated,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(theme.borderRadius - 1),
          topRight: Radius.circular(theme.borderRadius - 1),
        ),
        border: Border(
          bottom: BorderSide(color: theme.border, width: 1),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.drag_indicator,
            color: theme.textMuted,
            size: 16,
          ),
          const SizedBox(width: 4),
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: theme.accentSoft,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              Icons.web,
              color: theme.accent,
              size: 14,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              localizations.title,
              style: TextStyle(
                color: theme.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
                letterSpacing: -0.1,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (onInspectElement != null) ...[
                _buildHeaderButton(
                  onPressed: onInspectElement!,
                  icon: Icons.ads_click,
                  isActive: isElementPickerActive,
                  tooltip: localizations.inspectElementTooltip,
                ),
                const SizedBox(width: 2),
              ],
              _buildHeaderButton(
                onPressed: onMinimize,
                icon: Icons.minimize,
                isActive: false,
                tooltip: localizations.minimizeTooltip,
              ),
              const SizedBox(width: 2),
              _buildHeaderButton(
                onPressed: onMedium,
                icon: Icons.crop_square,
                isActive:
                    currentSizeMode == InAppWebViewInspectorSizeMode.medium,
                tooltip: localizations.mediumTooltip,
              ),
              const SizedBox(width: 2),
              _buildHeaderButton(
                onPressed: onMaximize,
                icon: Icons.maximize,
                isActive:
                    currentSizeMode == InAppWebViewInspectorSizeMode.maximized,
                tooltip: localizations.maximizeTooltip,
              ),
              const SizedBox(width: 2),
              _buildHeaderButton(
                onPressed: onClose,
                icon: Icons.close,
                isActive: false,
                tooltip: localizations.closeTooltip,
                iconSize: 16,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderButton({
    required VoidCallback onPressed,
    required IconData icon,
    required bool isActive,
    required String tooltip,
    double iconSize = 15,
  }) {
    return SizedBox(
      width: 28,
      height: 28,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: isActive ? theme.accentSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          child: InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: onPressed,
            child: Center(
              child: Icon(
                icon,
                color: isActive ? theme.accent : theme.textSecondary,
                size: iconSize,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

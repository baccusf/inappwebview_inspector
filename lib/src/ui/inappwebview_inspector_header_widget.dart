// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../utils/inappwebview_inspector_constants.dart';
import '../utils/inappwebview_inspector_localizations.dart';

// Size modes for WebView inspector
enum InAppWebViewInspectorSizeMode {
  minimal,
  medium,
  maximized,
}

/// Header widget for InAppWebView Inspector
/// Handles title display and control buttons (minimize, medium, maximize, close)
class InAppWebViewInspectorHeaderWidget extends StatelessWidget {
  final InAppWebViewInspectorSizeMode currentSizeMode;
  final VoidCallback onMinimize;
  final VoidCallback onMedium;
  final VoidCallback onMaximize;
  final VoidCallback onClose;
  final InAppWebViewInspectorLocalizations localizations;

  const InAppWebViewInspectorHeaderWidget({
    super.key,
    required this.currentSizeMode,
    required this.onMinimize,
    required this.onMedium,
    required this.onMaximize,
    required this.onClose,
    this.localizations = InAppWebViewInspectorLocalizations.english,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: InAppWebViewInspectorConstants.headerHeight,
      padding: const EdgeInsets.symmetric(
        horizontal: InAppWebViewInspectorConstants.largePadding,
      ),
      decoration: BoxDecoration(
        color: Colors.grey.shade800,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(
            InAppWebViewInspectorConstants.defaultBorderRadius,
          ),
          topRight: Radius.circular(
            InAppWebViewInspectorConstants.defaultBorderRadius,
          ),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.web,
            color: Colors.white,
            size: InAppWebViewInspectorConstants.webIconSize,
          ),
          const SizedBox(width: InAppWebViewInspectorConstants.defaultPadding),
          Expanded(
            child: Text(
              localizations.title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: InAppWebViewInspectorConstants.defaultFontSize,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          // Compact button group with reduced spacing
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeaderButton(
                onPressed: onMinimize,
                icon: Icons.minimize,
                color: Colors.white,
                size: InAppWebViewInspectorConstants.defaultIconSize,
                tooltip: localizations.minimizeTooltip,
              ),
              _buildHeaderButton(
                onPressed: onMedium,
                icon: Icons.crop_square,
                color: currentSizeMode == InAppWebViewInspectorSizeMode.medium
                    ? Colors.blue
                    : Colors.white,
                size: InAppWebViewInspectorConstants.defaultIconSize,
                tooltip: localizations.mediumTooltip,
              ),
              _buildHeaderButton(
                onPressed: onMaximize,
                icon: Icons.maximize,
                color:
                    currentSizeMode == InAppWebViewInspectorSizeMode.maximized
                        ? Colors.blue
                        : Colors.white,
                size: InAppWebViewInspectorConstants.defaultIconSize,
                tooltip: localizations.maximizeTooltip,
              ),
              _buildHeaderButton(
                onPressed: onClose,
                icon: Icons.close,
                color: Colors.white,
                size: InAppWebViewInspectorConstants.largeIconSize,
                tooltip: localizations.closeTooltip,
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
    required Color color,
    required double size,
    required String tooltip,
  }) {
    return SizedBox(
      width: 32,
      height: 32,
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(
          icon,
          color: color,
          size: size,
        ),
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
        splashRadius: 16,
      ),
    );
  }
}

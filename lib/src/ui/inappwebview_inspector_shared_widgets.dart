// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'inappwebview_inspector_theme.dart';

/// Compact pill-shaped action chip shared across inspector DevTools tabs.
class InAppWebViewInspectorActionChip extends StatelessWidget {
  final InAppWebViewInspectorTheme theme;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlight;
  final bool danger;

  const InAppWebViewInspectorActionChip({
    super.key,
    required this.theme,
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlight = false,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final fg = danger
        ? theme.errorColor
        : highlight
            ? theme.accent
            : theme.textPrimary;
    final bg = danger
        ? theme.errorColor.withValues(alpha: 0.14)
        : highlight
            ? theme.accentSoft
            : theme.surfaceSubtle;
    final border = danger
        ? theme.errorColor.withValues(alpha: 0.45)
        : highlight
            ? theme.accent.withValues(alpha: 0.5)
            : theme.border;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: border, width: 0.7),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 11,
              color: danger
                  ? theme.errorColor
                  : highlight
                      ? theme.accent
                      : theme.textSecondary,
            ),
            const SizedBox(width: 3),
            Text(
              label,
              style: TextStyle(
                color: fg,
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact transient badge displayed after copying text to the clipboard.
class InAppWebViewInspectorCopiedBadge extends StatelessWidget {
  final String text;
  final InAppWebViewInspectorTheme theme;

  const InAppWebViewInspectorCopiedBadge({
    super.key,
    required this.text,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: theme.logColor.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: theme.logColor,
          fontSize: 9.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Compact monospace text input styled for inspector toolbars and composers.
class InAppWebViewInspectorCompactInput extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final InAppWebViewInspectorTheme theme;
  final double height;
  final ValueChanged<String>? onChanged;

  const InAppWebViewInspectorCompactInput({
    super.key,
    required this.controller,
    required this.hint,
    required this.theme,
    this.height = 28,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: theme.consoleBackground,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: theme.border, width: 0.8),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: TextStyle(
          color: theme.textPrimary,
          fontSize: 10.5,
          fontFamily: 'monospace',
        ),
        decoration: InputDecoration(
          isDense: true,
          hintText: hint,
          hintStyle: TextStyle(color: theme.textMuted, fontSize: 10),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            vertical: height <= 26 ? 5 : 6,
          ),
        ),
      ),
    );
  }
}

/// Elevated bordered card container shared across DevTools inspector sections.
class InAppWebViewInspectorSectionCard extends StatelessWidget {
  final InAppWebViewInspectorTheme theme;
  final Widget child;
  final EdgeInsetsGeometry padding;

  const InAppWebViewInspectorSectionCard({
    super.key,
    required this.theme,
    required this.child,
    this.padding = const EdgeInsets.all(8),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: theme.surfaceElevated,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: theme.border, width: 0.8),
      ),
      child: child,
    );
  }
}

/// Centered icon + caption empty state shared across inspector tabs.
class InAppWebViewInspectorEmptyState extends StatelessWidget {
  final InAppWebViewInspectorTheme theme;
  final IconData icon;
  final String message;
  final Color? iconColor;
  final double iconSize;

  const InAppWebViewInspectorEmptyState({
    super.key,
    required this.theme,
    required this.icon,
    required this.message,
    this.iconColor,
    this.iconSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: iconSize, color: iconColor ?? theme.textMuted),
            const SizedBox(height: 6),
            Text(
              message,
              style: TextStyle(
                color:
                    iconColor != null ? theme.textSecondary : theme.textMuted,
                fontSize: iconColor != null ? 11.5 : 11,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

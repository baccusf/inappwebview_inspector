// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../core/inappwebview_inspector_element_info.dart';
import 'inappwebview_inspector_shared_widgets.dart';
import 'inappwebview_inspector_theme.dart';

/// Chrome DevTools-style nested CSS Box Model diagram displaying margin,
/// border, padding, and inner content dimensions.
class InAppWebViewInspectorBoxModelWidget extends StatelessWidget {
  final InAppWebViewInspectorBoxModel box;
  final String title;
  final InAppWebViewInspectorTheme theme;

  const InAppWebViewInspectorBoxModelWidget({
    super.key,
    required this.box,
    required this.title,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final marginColor = const Color(0xFFF6B26B).withValues(alpha: 0.20);
    final borderColor = const Color(0xFFFFD966).withValues(alpha: 0.22);
    final paddingColor = const Color(0xFF93C47D).withValues(alpha: 0.22);
    final contentColor = theme.accent.withValues(alpha: 0.22);

    return InAppWebViewInspectorSectionCard(
      theme: theme,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: theme.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          _buildBoxLayer(
            label: 'margin',
            background: marginColor,
            borderColor: const Color(0xFFF6B26B).withValues(alpha: 0.55),
            top: InAppWebViewInspectorBoxModel.formatEdge(box.marginTop),
            right: InAppWebViewInspectorBoxModel.formatEdge(box.marginRight),
            bottom: InAppWebViewInspectorBoxModel.formatEdge(box.marginBottom),
            left: InAppWebViewInspectorBoxModel.formatEdge(box.marginLeft),
            child: _buildBoxLayer(
              label: 'border',
              background: borderColor,
              borderColor: const Color(0xFFFFD966).withValues(alpha: 0.55),
              top: InAppWebViewInspectorBoxModel.formatEdge(box.borderTop),
              right: InAppWebViewInspectorBoxModel.formatEdge(box.borderRight),
              bottom:
                  InAppWebViewInspectorBoxModel.formatEdge(box.borderBottom),
              left: InAppWebViewInspectorBoxModel.formatEdge(box.borderLeft),
              child: _buildBoxLayer(
                label: 'padding',
                background: paddingColor,
                borderColor: const Color(0xFF93C47D).withValues(alpha: 0.55),
                top: InAppWebViewInspectorBoxModel.formatEdge(box.paddingTop),
                right:
                    InAppWebViewInspectorBoxModel.formatEdge(box.paddingRight),
                bottom:
                    InAppWebViewInspectorBoxModel.formatEdge(box.paddingBottom),
                left: InAppWebViewInspectorBoxModel.formatEdge(box.paddingLeft),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: contentColor,
                    border: Border.all(
                      color: theme.accent.withValues(alpha: 0.7),
                      width: 0.8,
                    ),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Center(
                    child: Text(
                      box.dimensionsLabel,
                      style: TextStyle(
                        color: theme.textPrimary,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBoxLayer({
    required String label,
    required Color background,
    required Color borderColor,
    required String top,
    required String right,
    required String bottom,
    required String left,
    required Widget child,
  }) {
    final edgeStyle = TextStyle(
      color: theme.textPrimary,
      fontSize: 9,
      fontFamily: 'monospace',
    );
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: background,
        border: Border.all(color: borderColor, width: 0.8),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  color: theme.textMuted,
                  fontSize: 8,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Expanded(
                child: Center(child: Text(top, style: edgeStyle)),
              ),
              const SizedBox(width: 24),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              SizedBox(
                width: 24,
                child: Center(child: Text(left, style: edgeStyle)),
              ),
              Expanded(child: child),
              SizedBox(
                width: 24,
                child: Center(child: Text(right, style: edgeStyle)),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Center(child: Text(bottom, style: edgeStyle)),
        ],
      ),
    );
  }
}

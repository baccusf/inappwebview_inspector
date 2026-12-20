import 'dart:convert';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/inappwebview_inspector_localizations.dart';
import 'inappwebview_inspector_theme.dart';

/// Collapsible, syntax-highlighted JSON tree viewer for structured console
/// outputs and script evaluation results.
class InAppWebViewInspectorJsonTreeView extends StatefulWidget {
  /// Parsed JSON object (`Map`) or array (`List`).
  final Object data;

  /// Optional raw text shown when the user toggles to Raw mode.
  final String? rawText;

  /// Visual theme applied to keys, values, and controls.
  final InAppWebViewInspectorTheme theme;

  /// Localized labels for Tree / Raw toggle.
  final InAppWebViewInspectorLocalizations localizations;

  /// Maximum nesting depth expanded by default.
  final int initialExpandedDepth;

  /// Optional callback invoked after copying a node's `path: value`.
  final ValueChanged<String>? onCopied;

  const InAppWebViewInspectorJsonTreeView({
    super.key,
    required this.data,
    required this.theme,
    this.rawText,
    this.localizations = InAppWebViewInspectorLocalizations.english,
    this.initialExpandedDepth = 2,
    this.onCopied,
  });

  /// Attempts to parse a console message as a JSON object (`Map`) or array
  /// (`List`), stripping a leading `>> ` result prefix if present.
  static Object? tryParseJsonPayload(String message) {
    var trimmed = message.trim();
    if (trimmed.startsWith('>> ')) {
      trimmed = trimmed.substring(3).trim();
    }
    if (trimmed.length < 2) {
      return null;
    }
    final first = trimmed[0];
    if (first != '{' && first != '[') {
      return null;
    }
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is Map || decoded is List) {
        return decoded;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  @override
  State<InAppWebViewInspectorJsonTreeView> createState() =>
      _InAppWebViewInspectorJsonTreeViewState();
}

class _InAppWebViewInspectorJsonTreeViewState
    extends State<InAppWebViewInspectorJsonTreeView> {
  bool _showRaw = false;
  final Map<String, bool> _expandedState = <String, bool>{};

  bool _isExpanded(String path, int depth) {
    return _expandedState[path] ?? (depth < widget.initialExpandedDepth);
  }

  void _toggleExpanded(String path, int depth) {
    setState(() {
      _expandedState[path] = !_isExpanded(path, depth);
    });
  }

  void _copyNode(String path, Object? value) {
    final formattedValue =
        value is Map || value is List ? jsonEncode(value) : '$value';
    final copyText = path.isEmpty ? formattedValue : '$path: $formattedValue';
    Clipboard.setData(ClipboardData(text: copyText));
    widget.onCopied?.call(copyText);
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final rawText = widget.rawText ??
        const JsonEncoder.withIndent('  ').convert(widget.data);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildModePill(
              label: widget.localizations.treeViewLabel,
              isActive: !_showRaw,
              onTap: () {
                if (_showRaw) {
                  setState(() {
                    _showRaw = false;
                  });
                }
              },
            ),
            const SizedBox(width: 4),
            _buildModePill(
              label: widget.localizations.rawViewLabel,
              isActive: _showRaw,
              onTap: () {
                if (!_showRaw) {
                  setState(() {
                    _showRaw = true;
                  });
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (_showRaw)
          GestureDetector(
            onLongPress: () => _copyNode('', rawText),
            child: Text(
              rawText,
              style: TextStyle(
                color: theme.resultText,
                fontSize: 11,
                height: 1.4,
                fontFamily: 'monospace',
              ),
            ),
          )
        else
          _buildNode(
            keyLabel: null,
            value: widget.data,
            path: '',
            depth: 0,
          ),
      ],
    );
  }

  Widget _buildModePill({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    final theme = widget.theme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: isActive ? theme.accentSoft : theme.surfaceSubtle,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isActive ? theme.accent : theme.border,
            width: 0.8,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? theme.accent : theme.textSecondary,
            fontSize: 9,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildNode({
    required String? keyLabel,
    required Object? value,
    required String path,
    required int depth,
  }) {
    final theme = widget.theme;
    final indent = depth * 12.0;

    if (value is Map) {
      final entries = value.entries.toList();
      final isExpanded = _isExpanded(path, depth);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => _toggleExpanded(path, depth),
            onLongPress: () => _copyNode(path, value),
            child: Padding(
              padding: EdgeInsets.only(left: indent, top: 1, bottom: 1),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_down
                        : Icons.keyboard_arrow_right,
                    size: 13,
                    color: theme.textMuted,
                  ),
                  if (keyLabel != null) ...[
                    Text(
                      '$keyLabel: ',
                      style: TextStyle(
                        color: theme.jsonKey,
                        fontSize: 11,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                  Text(
                    '{${entries.length} ${entries.length == 1 ? 'key' : 'keys'}}',
                    style: TextStyle(
                      color: theme.textSecondary,
                      fontSize: 10.5,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            ...entries.map((entry) {
              final childKey = entry.key.toString();
              final childPath = path.isEmpty ? childKey : '$path.$childKey';
              return _buildNode(
                keyLabel: childKey,
                value: entry.value,
                path: childPath,
                depth: depth + 1,
              );
            }),
        ],
      );
    }

    if (value is List) {
      final isExpanded = _isExpanded(path, depth);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => _toggleExpanded(path, depth),
            onLongPress: () => _copyNode(path, value),
            child: Padding(
              padding: EdgeInsets.only(left: indent, top: 1, bottom: 1),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_down
                        : Icons.keyboard_arrow_right,
                    size: 13,
                    color: theme.textMuted,
                  ),
                  if (keyLabel != null) ...[
                    Text(
                      '$keyLabel: ',
                      style: TextStyle(
                        color: theme.jsonKey,
                        fontSize: 11,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                  Text(
                    '[${value.length} ${value.length == 1 ? 'item' : 'items'}]',
                    style: TextStyle(
                      color: theme.textSecondary,
                      fontSize: 10.5,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            for (int i = 0; i < value.length; i++)
              _buildNode(
                keyLabel: '[$i]',
                value: value[i],
                path: path.isEmpty ? '[$i]' : '$path[$i]',
                depth: depth + 1,
              ),
        ],
      );
    }

    // Primitive leaf node
    return GestureDetector(
      onLongPress: () => _copyNode(path, value),
      child: Padding(
        padding: EdgeInsets.only(left: indent + 14, top: 1, bottom: 1),
        child: RichText(
          text: TextSpan(
            style: const TextStyle(
              fontSize: 11,
              height: 1.4,
              fontFamily: 'monospace',
            ),
            children: [
              if (keyLabel != null)
                TextSpan(
                  text: '$keyLabel: ',
                  style: TextStyle(color: theme.jsonKey),
                ),
              _buildPrimitiveSpan(value, theme),
            ],
          ),
        ),
      ),
    );
  }

  TextSpan _buildPrimitiveSpan(
      Object? value, InAppWebViewInspectorTheme theme) {
    if (value == null) {
      return TextSpan(
        text: 'null',
        style: TextStyle(color: theme.jsonNull, fontStyle: FontStyle.italic),
      );
    }
    if (value is String) {
      return TextSpan(
        text: '"$value"',
        style: TextStyle(color: theme.jsonString),
      );
    }
    if (value is num) {
      return TextSpan(
        text: value.toString(),
        style: TextStyle(color: theme.jsonNumber),
      );
    }
    if (value is bool) {
      return TextSpan(
        text: value.toString(),
        style: TextStyle(color: theme.jsonBool),
      );
    }
    return TextSpan(
      text: value.toString(),
      style: TextStyle(color: theme.textPrimary),
    );
  }
}

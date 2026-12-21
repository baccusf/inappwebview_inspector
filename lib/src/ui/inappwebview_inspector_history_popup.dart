// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../services/inappwebview_inspector_script_history.dart';
import '../utils/inappwebview_inspector_constants.dart';
import '../utils/inappwebview_inspector_localizations.dart';
import 'inappwebview_inspector_theme.dart';

/// Popup displaying frequency-sorted JavaScript script history.
class InAppWebViewInspectorHistoryPopup extends StatelessWidget {
  final List<InAppWebViewInspectorScriptHistory> history;
  final ValueChanged<InAppWebViewInspectorScriptHistory> onSelectItem;
  final VoidCallback onClose;
  final InAppWebViewInspectorLocalizations localizations;
  final InAppWebViewInspectorTheme theme;

  const InAppWebViewInspectorHistoryPopup({
    super.key,
    required this.history,
    required this.onSelectItem,
    required this.onClose,
    required this.localizations,
    this.theme = InAppWebViewInspectorTheme.dark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: theme.surfaceElevated,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.border, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(),
          _buildBody(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: theme.surfaceSubtle,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(7),
          topRight: Radius.circular(7),
        ),
        border: Border(
          bottom: BorderSide(color: theme.border, width: 1),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.history, size: 14, color: theme.accent),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              localizations.history,
              style: TextStyle(
                color: theme.textPrimary,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          GestureDetector(
            onTap: onClose,
            child: Icon(
              Icons.close,
              color: theme.textSecondary,
              size: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (history.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          localizations.noHistory,
          style: TextStyle(
            color: theme.textMuted,
            fontSize: 11.5,
          ),
        ),
      );
    }

    return Flexible(
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: history.length,
        separatorBuilder: (_, __) => Divider(
          height: 1,
          thickness: 0.5,
          color: theme.border,
        ),
        itemBuilder: (context, index) => _buildHistoryItem(history[index]),
      ),
    );
  }

  Widget _buildHistoryItem(InAppWebViewInspectorScriptHistory item) {
    return InkWell(
      onTap: () => onSelectItem(item),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                _truncateScript(
                  item.script,
                  InAppWebViewInspectorConstants.scriptMaxDisplayLength,
                ),
                style: TextStyle(
                  color: theme.textPrimary,
                  fontSize: 11,
                  fontFamily: 'monospace',
                ),
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: theme.surfaceSubtle,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    localizations.formatUsageCount(item.usageCount),
                    style: TextStyle(
                      color: theme.textSecondary,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  localizations.formatTimeAgo(item.timestamp),
                  style: TextStyle(
                    color: theme.textMuted,
                    fontSize: 8.5,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _truncateScript(String script, int maxLength) {
    return script.length > maxLength
        ? '${script.substring(0, maxLength)}...'
        : script;
  }
}

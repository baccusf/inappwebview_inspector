// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../services/inappwebview_inspector_script_history.dart';
import '../utils/inappwebview_inspector_constants.dart';
import '../utils/inappwebview_inspector_localizations.dart';

/// Popup displaying frequency-sorted JavaScript script history.
class InAppWebViewInspectorHistoryPopup extends StatelessWidget {
  final List<InAppWebViewInspectorScriptHistory> history;
  final ValueChanged<InAppWebViewInspectorScriptHistory> onSelectItem;
  final VoidCallback onClose;
  final InAppWebViewInspectorLocalizations localizations;

  const InAppWebViewInspectorHistoryPopup({
    super.key,
    required this.history,
    required this.onSelectItem,
    required this.onClose,
    required this.localizations,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildHeader(),
        _buildBody(),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(
        InAppWebViewInspectorConstants.defaultPadding,
      ),
      decoration: BoxDecoration(
        color: Colors.grey[InAppWebViewInspectorConstants.greyColorIndex700],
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
          Expanded(
            child: Text(
              localizations.history,
              style: const TextStyle(
                color: Colors.white,
                fontSize: InAppWebViewInspectorConstants.defaultFontSize,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          GestureDetector(
            onTap: onClose,
            child: const Icon(
              Icons.close,
              color: Colors.white,
              size: InAppWebViewInspectorConstants.defaultIconSize,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (history.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: InAppWebViewInspectorConstants.defaultPadding,
          vertical: InAppWebViewInspectorConstants.defaultPadding,
        ),
        child: Text(
          localizations.noHistory,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: InAppWebViewInspectorConstants.defaultFontSize,
          ),
        ),
      );
    }

    return Flexible(
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: history.length,
        itemBuilder: (context, index) => _buildHistoryItem(history[index]),
      ),
    );
  }

  Widget _buildHistoryItem(InAppWebViewInspectorScriptHistory item) {
    return GestureDetector(
      onTap: () => onSelectItem(item),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: InAppWebViewInspectorConstants.defaultPadding,
          vertical: InAppWebViewInspectorConstants.smallPadding,
        ),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: Colors.grey[700] ?? Colors.grey,
              width: InAppWebViewInspectorConstants.thinBorderWidth,
            ),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                _truncateScript(
                  item.script,
                  InAppWebViewInspectorConstants.scriptMaxDisplayLength,
                ),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: InAppWebViewInspectorConstants.smallFontSize11,
                ),
              ),
            ),
            const SizedBox(
              width: InAppWebViewInspectorConstants.defaultPadding,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  localizations.formatUsageCount(item.usageCount),
                  style: TextStyle(
                    color: Colors
                        .grey[InAppWebViewInspectorConstants.greyColorIndex400],
                    fontSize: InAppWebViewInspectorConstants.smallFontSize,
                  ),
                ),
                Text(
                  localizations.formatTimeAgo(item.timestamp),
                  style: TextStyle(
                    color: Colors
                        .grey[InAppWebViewInspectorConstants.greyColorIndex500],
                    fontSize: InAppWebViewInspectorConstants.verySmallFontSize,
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

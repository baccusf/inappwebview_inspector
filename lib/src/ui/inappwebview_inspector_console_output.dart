// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import '../core/inappwebview_inspector_interface.dart';
import '../utils/inappwebview_inspector_constants.dart';
import '../utils/inappwebview_inspector_localizations.dart';

/// Console output panel displaying timestamped, level-coded logs.
class InAppWebViewInspectorConsoleOutput extends StatelessWidget {
  final List<InAppWebViewInspectorConsoleMessage> consoleLogs;
  final ScrollController scrollController;
  final VoidCallback onClear;
  final InAppWebViewInspectorLocalizations localizations;

  const InAppWebViewInspectorConsoleOutput({
    super.key,
    required this.consoleLogs,
    required this.scrollController,
    required this.onClear,
    required this.localizations,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(
          InAppWebViewInspectorConstants.defaultPadding,
        ),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(
            InAppWebViewInspectorConstants.smallBorderRadius,
          ),
          border: Border.all(color: Colors.grey.shade600),
        ),
        child: Column(
          children: [
            Container(
              height: InAppWebViewInspectorConstants.consoleHeaderHeight,
              padding: const EdgeInsets.symmetric(
                horizontal: InAppWebViewInspectorConstants.defaultPadding,
              ),
              decoration: BoxDecoration(
                color: Colors.grey.shade800,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(
                    InAppWebViewInspectorConstants.smallBorderRadius,
                  ),
                  topRight: Radius.circular(
                    InAppWebViewInspectorConstants.smallBorderRadius,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    localizations.consoleOutput,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: InAppWebViewInspectorConstants.smallFontSize,
                    ),
                  ),
                  const Spacer(),
                  Tooltip(
                    message: localizations.clearConsoleTooltip,
                    child: GestureDetector(
                      onTap: onClear,
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(
                  InAppWebViewInspectorConstants.smallPadding,
                ),
                itemCount: consoleLogs.length,
                itemBuilder: (context, index) {
                  return _buildConsoleLogItem(consoleLogs[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConsoleLogItem(InAppWebViewInspectorConsoleMessage log) {
    final isResultMessage = log.message.startsWith('>>');

    return Container(
      margin: const EdgeInsets.only(
        bottom: InAppWebViewInspectorConstants.consoleItemBottomMargin,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: log.level == ConsoleMessageLevel.ERROR
            ? Colors.red.withValues(alpha: 0.1)
            : isResultMessage
                ? Colors.blue.withValues(alpha: 0.05)
                : Colors.transparent,
        borderRadius: BorderRadius.circular(2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: log.levelColor,
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Text(
                  log.levelText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '${log.timestamp.hour.toString().padLeft(2, '0')}:'
                '${log.timestamp.minute.toString().padLeft(2, '0')}:'
                '${log.timestamp.second.toString().padLeft(2, '0')}',
                style: TextStyle(
                  color: Colors.grey.shade400,
                  fontSize: 8,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '[${log.webViewId}]',
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 8,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            log.message,
            style: TextStyle(
              color: log.level == ConsoleMessageLevel.ERROR
                  ? Colors.red.shade300
                  : isResultMessage
                      ? Colors.blue.shade200
                      : Colors.white,
              fontSize: InAppWebViewInspectorConstants.smallFontSize,
              fontFamily: 'monospace',
            ),
            maxLines: null,
            softWrap: true,
          ),
          if (log.source != null && log.line != null)
            Text(
              '${log.source}:${log.line}',
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 8,
              ),
            ),
        ],
      ),
    );
  }
}

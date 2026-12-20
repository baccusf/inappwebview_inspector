// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../utils/inappwebview_inspector_constants.dart';
import '../utils/inappwebview_inspector_localizations.dart';

/// JavaScript console input bar with expandable text field and Execute button.
class InAppWebViewInspectorConsoleInput extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final GlobalKey inputFieldKey;
  final ValueChanged<String> onChanged;
  final VoidCallback onExecute;
  final InAppWebViewInspectorLocalizations localizations;

  const InAppWebViewInspectorConsoleInput({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.inputFieldKey,
    required this.onChanged,
    required this.onExecute,
    required this.localizations,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: InAppWebViewInspectorConstants.defaultPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localizations.consoleLabel,
            style: const TextStyle(
              color: Colors.white,
              fontSize: InAppWebViewInspectorConstants.defaultFontSize,
            ),
          ),
          const SizedBox(height: InAppWebViewInspectorConstants.smallPadding),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  key: inputFieldKey,
                  constraints: const BoxConstraints(
                    minHeight:
                        InAppWebViewInspectorConstants.defaultInputFieldHeight,
                    maxHeight:
                        InAppWebViewInspectorConstants.maxInputFieldHeight,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade800,
                    borderRadius: BorderRadius.circular(
                      InAppWebViewInspectorConstants.smallBorderRadius,
                    ),
                  ),
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    maxLines: null,
                    minLines: InAppWebViewInspectorConstants.inputFieldMinLines,
                    keyboardType: TextInputType.multiline,
                    textInputAction: TextInputAction.newline,
                    onChanged: onChanged,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: InAppWebViewInspectorConstants.defaultFontSize,
                      fontFamily: 'monospace',
                    ),
                    decoration: InputDecoration(
                      hintText: localizations.javascriptPlaceholder,
                      hintStyle: const TextStyle(color: Colors.grey),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal:
                            InAppWebViewInspectorConstants.inputFieldPadding,
                        vertical:
                            InAppWebViewInspectorConstants.inputFieldPadding,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(
                width: InAppWebViewInspectorConstants.smallPadding,
              ),
              Container(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  height:
                      InAppWebViewInspectorConstants.defaultInputFieldHeight,
                  child: ElevatedButton(
                    onPressed: onExecute,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(
                        horizontal:
                            InAppWebViewInspectorConstants.defaultPadding,
                      ),
                      minimumSize: Size.zero,
                    ),
                    child: Text(
                      localizations.execute,
                      style: const TextStyle(
                        fontSize: InAppWebViewInspectorConstants.smallFontSize,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

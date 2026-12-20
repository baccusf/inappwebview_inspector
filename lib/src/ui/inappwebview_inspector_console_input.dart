// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../utils/inappwebview_inspector_constants.dart';
import '../utils/inappwebview_inspector_localizations.dart';
import 'inappwebview_inspector_theme.dart';

/// DevTools-style JavaScript console input bar with `>` prompt prefix and
/// compact Execute button.
class InAppWebViewInspectorConsoleInput extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final GlobalKey inputFieldKey;
  final ValueChanged<String> onChanged;
  final VoidCallback onExecute;
  final InAppWebViewInspectorLocalizations localizations;
  final InAppWebViewInspectorTheme theme;

  const InAppWebViewInspectorConsoleInput({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.inputFieldKey,
    required this.onChanged,
    required this.onExecute,
    required this.localizations,
    this.theme = InAppWebViewInspectorTheme.dark,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 2, 8, 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              key: inputFieldKey,
              constraints: const BoxConstraints(
                minHeight: 34,
                maxHeight: InAppWebViewInspectorConstants.maxInputFieldHeight,
              ),
              decoration: BoxDecoration(
                color: theme.surfaceSubtle,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: focusNode.hasFocus ? theme.accent : theme.border,
                  width: 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 2, 0),
                    child: Text(
                      '>',
                      style: TextStyle(
                        color: theme.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      focusNode: focusNode,
                      maxLines: null,
                      minLines:
                          InAppWebViewInspectorConstants.inputFieldMinLines,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                      onChanged: onChanged,
                      style: TextStyle(
                        color: theme.textPrimary,
                        fontSize: 11.5,
                        fontFamily: 'monospace',
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: localizations.javascriptPlaceholder,
                        hintStyle: TextStyle(
                          color: theme.textMuted,
                          fontSize: 11.5,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 8,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            height: 34,
            child: ElevatedButton(
              onPressed: onExecute,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.accent,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                minimumSize: Size.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
              child: Text(
                localizations.execute,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

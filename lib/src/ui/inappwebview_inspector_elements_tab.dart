import 'dart:async';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/inappwebview_inspector_element_info.dart';
import '../core/inappwebview_inspector_interface.dart';
import '../utils/inappwebview_inspector_localizations.dart';
import 'inappwebview_inspector_box_model_widget.dart';
import 'inappwebview_inspector_shared_widgets.dart';
import 'inappwebview_inspector_theme.dart';

enum _ElementComposerMode { text, attribute, style, childHtml }

/// DevTools Elements inspector tab showing the selected HTML element's
/// selector/XPath, quick DOM mutations (Hide/Show, Delete+Undo, Duplicate,
/// Edit Text, Attributes, Inline Styles, Insert Child HTML), parent/sibling/
/// child navigation, Chrome-style Box Model diagram, and `window.$0` console
/// integration.
class InAppWebViewInspectorElementsTab extends StatefulWidget {
  final InAppWebViewInspectorInstance? activeWebView;
  final InAppWebViewInspectorElementInfo? selectedElement;
  final bool isPickerActive;
  final VoidCallback onStartPicker;
  final VoidCallback onClearHighlight;
  final void Function(
    InAppWebViewInspectorElementDirection direction, {
    int? childIndex,
  }) onNavigateNode;
  final VoidCallback? onUseInConsole;
  final VoidCallback? onToggleVisibility;
  final VoidCallback? onDeleteElement;
  final VoidCallback? onUndoDelete;
  final VoidCallback? onDuplicateElement;
  final ValueChanged<String>? onSetText;
  final void Function(String name, String value)? onSetAttribute;
  final ValueChanged<String>? onRemoveAttribute;
  final void Function(String property, String value)? onSetStyle;
  final ValueChanged<String>? onInsertChildHtml;
  final InAppWebViewInspectorLocalizations localizations;
  final InAppWebViewInspectorTheme theme;

  const InAppWebViewInspectorElementsTab({
    super.key,
    required this.activeWebView,
    required this.selectedElement,
    required this.isPickerActive,
    required this.onStartPicker,
    required this.onClearHighlight,
    required this.onNavigateNode,
    this.onUseInConsole,
    this.onToggleVisibility,
    this.onDeleteElement,
    this.onUndoDelete,
    this.onDuplicateElement,
    this.onSetText,
    this.onSetAttribute,
    this.onRemoveAttribute,
    this.onSetStyle,
    this.onInsertChildHtml,
    required this.localizations,
    this.theme = InAppWebViewInspectorTheme.dark,
  });

  @override
  State<InAppWebViewInspectorElementsTab> createState() =>
      _InAppWebViewInspectorElementsTabState();
}

class _InAppWebViewInspectorElementsTabState
    extends State<InAppWebViewInspectorElementsTab> {
  final TextEditingController _styleSearchController = TextEditingController();
  final TextEditingController _primaryInputController = TextEditingController();
  final TextEditingController _secondaryInputController =
      TextEditingController();

  String _styleQuery = '';
  String? _copiedBadgeText;
  Timer? _copiedTimer;
  _ElementComposerMode? _composerMode;

  @override
  void dispose() {
    _copiedTimer?.cancel();
    _styleSearchController.dispose();
    _primaryInputController.dispose();
    _secondaryInputController.dispose();
    super.dispose();
  }

  void _copy(String text) {
    Clipboard.setData(ClipboardData(text: text));
    _copiedTimer?.cancel();
    setState(() {
      _copiedBadgeText = widget.localizations.copied;
    });
    _copiedTimer = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) {
        setState(() {
          _copiedBadgeText = null;
        });
      }
    });
  }

  void _openComposer(
    _ElementComposerMode mode, {
    String primary = '',
    String secondary = '',
  }) {
    _primaryInputController.text = primary;
    _secondaryInputController.text = secondary;
    setState(() {
      _composerMode = mode;
    });
  }

  void _closeComposer() {
    _primaryInputController.clear();
    _secondaryInputController.clear();
    setState(() {
      _composerMode = null;
    });
  }

  void _submitComposer() {
    final mode = _composerMode;
    if (mode == null) {
      return;
    }
    final primary = _primaryInputController.text.trim();
    final secondary = _secondaryInputController.text;

    switch (mode) {
      case _ElementComposerMode.text:
        widget.onSetText?.call(_primaryInputController.text);
      case _ElementComposerMode.attribute:
        if (primary.isEmpty) return;
        widget.onSetAttribute?.call(primary, secondary);
      case _ElementComposerMode.style:
        if (primary.isEmpty) return;
        widget.onSetStyle?.call(primary, secondary.trim());
      case _ElementComposerMode.childHtml:
        if (primary.isEmpty) return;
        widget.onInsertChildHtml?.call(_primaryInputController.text);
    }
    _closeComposer();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final hasWebView = widget.activeWebView != null;
    final element = widget.selectedElement;

    return Expanded(
      child: Container(
        margin: const EdgeInsets.fromLTRB(8, 4, 8, 8),
        decoration: BoxDecoration(
          color: theme.consoleBackground,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: theme.border, width: 1),
        ),
        child: Column(
          children: [
            _buildToolbar(theme, hasWebView, element),
            if (_composerMode != null && element != null)
              _buildComposerBar(theme, _composerMode!),
            Expanded(
              child: !hasWebView
                  ? InAppWebViewInspectorEmptyState(
                      theme: theme,
                      icon: Icons.web_asset_off,
                      message: widget.localizations.noWebViewAvailable,
                    )
                  : element == null
                      ? InAppWebViewInspectorEmptyState(
                          theme: theme,
                          icon: Icons.ads_click,
                          iconColor: theme.accent,
                          iconSize: 28,
                          message: widget.localizations.noElementSelected,
                        )
                      : _buildElementDetails(theme, element),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolbar(
    InAppWebViewInspectorTheme theme,
    bool hasWebView,
    InAppWebViewInspectorElementInfo? element,
  ) {
    final hasSelection = element != null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: theme.surfaceElevated,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(7),
          topRight: Radius.circular(7),
        ),
        border: Border(
          bottom: BorderSide(color: theme.border, width: 0.8),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: hasWebView ? widget.onStartPicker : null,
            child: Opacity(
              opacity: hasWebView ? 1.0 : 0.45,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.accent,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.ads_click, size: 12, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(
                      widget.localizations.pickElement,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (element != null &&
              element.canUndoDelete &&
              widget.onUndoDelete != null) ...[
            const SizedBox(width: 6),
            InAppWebViewInspectorActionChip(
              theme: theme,
              icon: Icons.undo,
              label: widget.localizations.undoDelete,
              onTap: widget.onUndoDelete!,
              highlight: true,
            ),
          ],
          if (_copiedBadgeText != null) ...[
            const SizedBox(width: 6),
            InAppWebViewInspectorCopiedBadge(
              text: _copiedBadgeText!,
              theme: theme,
            ),
          ],
          const Spacer(),
          if (hasSelection && widget.onUseInConsole != null)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: GestureDetector(
                onTap: widget.onUseInConsole,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: theme.accentSoft,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: theme.accent.withValues(alpha: 0.45),
                      width: 0.7,
                    ),
                  ),
                  child: Text(
                    r'$0',
                    style: TextStyle(
                      color: theme.accent,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ),
            ),
          if (hasSelection)
            Tooltip(
              message: widget.localizations.clearHighlightTooltip,
              child: GestureDetector(
                onTap: widget.onClearHighlight,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: theme.surfaceSubtle,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: theme.border, width: 0.7),
                  ),
                  child: Icon(
                    Icons.layers_clear,
                    size: 13,
                    color: theme.textSecondary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildComposerBar(
    InAppWebViewInspectorTheme theme,
    _ElementComposerMode mode,
  ) {
    final isTwoField = mode == _ElementComposerMode.attribute ||
        mode == _ElementComposerMode.style;

    final primaryHint = switch (mode) {
      _ElementComposerMode.text => 'New textContent...',
      _ElementComposerMode.attribute => 'Attribute (e.g. class, disabled)',
      _ElementComposerMode.style => 'Property (e.g. color, padding)',
      _ElementComposerMode.childHtml => 'HTML (e.g. <div>Hello</div>)',
    };
    final secondaryHint = switch (mode) {
      _ElementComposerMode.attribute => 'Value',
      _ElementComposerMode.style => 'Value (empty to remove)',
      _ => '',
    };

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: theme.surfaceSubtle,
        border: Border(bottom: BorderSide(color: theme.border, width: 0.8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: InAppWebViewInspectorCompactInput(
                  controller: _primaryInputController,
                  hint: primaryHint,
                  theme: theme,
                ),
              ),
              if (isTwoField) ...[
                const SizedBox(width: 6),
                Expanded(
                  child: InAppWebViewInspectorCompactInput(
                    controller: _secondaryInputController,
                    hint: secondaryHint,
                    theme: theme,
                  ),
                ),
              ],
            ],
          ),
          if (mode == _ElementComposerMode.childHtml) ...[
            const SizedBox(height: 5),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                InAppWebViewInspectorActionChip(
                  theme: theme,
                  icon: Icons.code,
                  label: '<div>',
                  onTap: () => _primaryInputController.text =
                      '<div style="padding:8px;background:#dbeafe;border-radius:6px;">Inserted div</div>',
                ),
                InAppWebViewInspectorActionChip(
                  theme: theme,
                  icon: Icons.code,
                  label: '<p>',
                  onTap: () => _primaryInputController.text =
                      '<p style="margin:6px 0;">Inserted paragraph</p>',
                ),
                InAppWebViewInspectorActionChip(
                  theme: theme,
                  icon: Icons.code,
                  label: '<button>',
                  onTap: () => _primaryInputController.text =
                      '<button style="padding:6px 12px;border-radius:6px;">Test Button</button>',
                ),
              ],
            ),
          ],
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              GestureDetector(
                onTap: _closeComposer,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: theme.surfaceElevated,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: theme.border, width: 0.8),
                  ),
                  child: Text(
                    widget.localizations.cancel,
                    style: TextStyle(
                      color: theme.textSecondary,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: _submitComposer,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: theme.accent,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    widget.localizations.save,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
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

  Widget _buildElementDetails(
    InAppWebViewInspectorTheme theme,
    InAppWebViewInspectorElementInfo el,
  ) {
    final styleQuery = _styleQuery.trim().toLowerCase();
    final filteredStyles = el.computedStyles.entries.where((entry) {
      if (styleQuery.isEmpty) return true;
      return entry.key.toLowerCase().contains(styleQuery) ||
          entry.value.toLowerCase().contains(styleQuery);
    }).toList();

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(8),
      children: [
        _buildSummaryCard(theme, el),
        const SizedBox(height: 8),
        _buildDomNavigationBar(theme, el),
        const SizedBox(height: 8),
        InAppWebViewInspectorBoxModelWidget(
          box: el.boxModel,
          title: widget.localizations.boxModelTitle,
          theme: theme,
        ),
        const SizedBox(height: 8),
        _buildAttributesCard(theme, el.attributes),
        if (el.computedStyles.isNotEmpty) ...[
          const SizedBox(height: 8),
          _buildComputedStylesCard(theme, filteredStyles),
        ],
        if (el.outerHtmlPreview != null) ...[
          const SizedBox(height: 8),
          _buildOuterHtmlCard(theme, el.outerHtmlPreview!),
        ],
      ],
    );
  }

  Widget _buildSummaryCard(
    InAppWebViewInspectorTheme theme,
    InAppWebViewInspectorElementInfo el,
  ) {
    return InAppWebViewInspectorSectionCard(
      theme: theme,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  el.displayTag,
                  style: TextStyle(
                    color: theme.jsonKey,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'monospace',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (el.isHidden)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1.5,
                  ),
                  margin: const EdgeInsets.only(right: 4),
                  decoration: BoxDecoration(
                    color: theme.warnColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'HIDDEN',
                    style: TextStyle(
                      color: theme.warnColor,
                      fontSize: 8.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.surfaceSubtle,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  el.boxModel.dimensionsLabel,
                  style: TextStyle(
                    color: theme.textSecondary,
                    fontSize: 9.5,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
          ),
          if (el.isInsideShadowDom) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: theme.warnColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(3),
              ),
              child: Text(
                'Shadow DOM',
                style: TextStyle(
                  color: theme.warnColor,
                  fontSize: 8.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            el.cssSelector,
            style: TextStyle(
              color: theme.textSecondary,
              fontSize: 10,
              fontFamily: 'monospace',
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (el.textPreview != null) ...[
            const SizedBox(height: 4),
            Text(
              '"${el.textPreview!}"',
              style: TextStyle(
                color: theme.jsonString,
                fontSize: 10,
                fontFamily: 'monospace',
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: [
              if (widget.onToggleVisibility != null)
                InAppWebViewInspectorActionChip(
                  theme: theme,
                  icon: el.isHidden ? Icons.visibility : Icons.visibility_off,
                  label: el.isHidden
                      ? widget.localizations.showElement
                      : widget.localizations.hideElement,
                  onTap: widget.onToggleVisibility!,
                  highlight: el.isHidden,
                ),
              if (widget.onSetText != null)
                InAppWebViewInspectorActionChip(
                  theme: theme,
                  icon: Icons.text_fields,
                  label: widget.localizations.editText,
                  onTap: () => _openComposer(
                    _ElementComposerMode.text,
                    primary: el.textPreview ?? '',
                  ),
                ),
              if (widget.onDuplicateElement != null)
                InAppWebViewInspectorActionChip(
                  theme: theme,
                  icon: Icons.control_point_duplicate,
                  label: widget.localizations.duplicateElement,
                  onTap: widget.onDuplicateElement!,
                ),
              if (widget.onInsertChildHtml != null)
                InAppWebViewInspectorActionChip(
                  theme: theme,
                  icon: Icons.add_box_outlined,
                  label: widget.localizations.addChildHtml,
                  onTap: () => _openComposer(_ElementComposerMode.childHtml),
                ),
              if (widget.onDeleteElement != null)
                InAppWebViewInspectorActionChip(
                  theme: theme,
                  icon: Icons.delete_outline,
                  label: widget.localizations.deleteElement,
                  onTap: widget.onDeleteElement!,
                  danger: true,
                ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 5,
            runSpacing: 4,
            children: [
              InAppWebViewInspectorActionChip(
                theme: theme,
                icon: Icons.copy,
                label: 'CSS Selector',
                onTap: () => _copy(el.cssSelector),
              ),
              if (el.xpath.isNotEmpty)
                InAppWebViewInspectorActionChip(
                  theme: theme,
                  icon: Icons.copy,
                  label: 'XPath',
                  onTap: () => _copy(el.xpath),
                ),
              if (widget.onUseInConsole != null)
                InAppWebViewInspectorActionChip(
                  theme: theme,
                  icon: Icons.terminal,
                  label: widget.localizations.useInConsoleLabel,
                  onTap: widget.onUseInConsole!,
                  highlight: true,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDomNavigationBar(
    InAppWebViewInspectorTheme theme,
    InAppWebViewInspectorElementInfo el,
  ) {
    return InAppWebViewInspectorSectionCard(
      theme: theme,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              if (el.parent != null)
                InAppWebViewInspectorActionChip(
                  theme: theme,
                  icon: Icons.arrow_upward,
                  label:
                      '${widget.localizations.parentNodeLabel}: ${el.parent!.displayLabel}',
                  onTap: () => widget.onNavigateNode(
                    InAppWebViewInspectorElementDirection.parent,
                  ),
                ),
              if (el.hasPrevSibling)
                InAppWebViewInspectorActionChip(
                  theme: theme,
                  icon: Icons.arrow_back,
                  label: 'Prev',
                  onTap: () => widget.onNavigateNode(
                    InAppWebViewInspectorElementDirection.prevSibling,
                  ),
                ),
              if (el.hasNextSibling)
                InAppWebViewInspectorActionChip(
                  theme: theme,
                  icon: Icons.arrow_forward,
                  label: 'Next',
                  onTap: () => widget.onNavigateNode(
                    InAppWebViewInspectorElementDirection.nextSibling,
                  ),
                ),
            ],
          ),
          if (el.children.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              '${widget.localizations.childrenNodesLabel} (${el.children.length})',
              style: TextStyle(
                color: theme.textMuted,
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: el.children.take(12).map((child) {
                return InAppWebViewInspectorActionChip(
                  theme: theme,
                  icon: Icons.subdirectory_arrow_right,
                  label: child.displayLabel,
                  onTap: () => widget.onNavigateNode(
                    InAppWebViewInspectorElementDirection.child,
                    childIndex: child.childIndex ?? 0,
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAttributesCard(
    InAppWebViewInspectorTheme theme,
    Map<String, String> attributes,
  ) {
    return InAppWebViewInspectorSectionCard(
      theme: theme,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '${widget.localizations.attributesTitle} (${attributes.length})',
                style: TextStyle(
                  color: theme.textSecondary,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              if (widget.onSetAttribute != null)
                GestureDetector(
                  onTap: () => _openComposer(_ElementComposerMode.attribute),
                  child: Icon(Icons.add, size: 14, color: theme.accent),
                ),
            ],
          ),
          if (attributes.isNotEmpty) const SizedBox(height: 6),
          ...attributes.entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: widget.onSetAttribute != null
                          ? () => _openComposer(
                                _ElementComposerMode.attribute,
                                primary: entry.key,
                                secondary: entry.value,
                              )
                          : () => _copy('${entry.key}="${entry.value}"'),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${entry.key}: ',
                            style: TextStyle(
                              color: theme.jsonKey,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'monospace',
                            ),
                          ),
                          Expanded(
                            child: Text(
                              entry.value,
                              style: TextStyle(
                                color: theme.jsonString,
                                fontSize: 10,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (widget.onRemoveAttribute != null)
                    GestureDetector(
                      onTap: () => widget.onRemoveAttribute!(entry.key),
                      child: Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Icon(
                          Icons.close,
                          size: 12,
                          color: theme.errorColor.withValues(alpha: 0.8),
                        ),
                      ),
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildComputedStylesCard(
    InAppWebViewInspectorTheme theme,
    List<MapEntry<String, String>> styles,
  ) {
    return InAppWebViewInspectorSectionCard(
      theme: theme,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '${widget.localizations.computedStylesTitle} (${styles.length})',
                style: TextStyle(
                  color: theme.textSecondary,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              if (widget.onSetStyle != null)
                GestureDetector(
                  onTap: () => _openComposer(_ElementComposerMode.style),
                  child: Icon(Icons.add, size: 14, color: theme.accent),
                ),
            ],
          ),
          const SizedBox(height: 6),
          InAppWebViewInspectorCompactInput(
            controller: _styleSearchController,
            hint: widget.localizations.styleSearchPlaceholder,
            theme: theme,
            height: 26,
            onChanged: (value) => setState(() => _styleQuery = value),
          ),
          const SizedBox(height: 6),
          ...styles.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: GestureDetector(
                onTap: widget.onSetStyle != null
                    ? () => _openComposer(
                          _ElementComposerMode.style,
                          primary: entry.key,
                          secondary: entry.value,
                        )
                    : () => _copy('${entry.key}: ${entry.value};'),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${entry.key}: ',
                      style: TextStyle(
                        color: theme.textSecondary,
                        fontSize: 10,
                        fontFamily: 'monospace',
                      ),
                    ),
                    Expanded(
                      child: Text(
                        entry.value,
                        style: TextStyle(
                          color: theme.textPrimary,
                          fontSize: 10,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                    if (widget.onSetStyle != null)
                      Icon(
                        Icons.edit,
                        size: 10,
                        color: theme.textMuted.withValues(alpha: 0.7),
                      ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildOuterHtmlCard(
    InAppWebViewInspectorTheme theme,
    String outerHtml,
  ) {
    return InAppWebViewInspectorSectionCard(
      theme: theme,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'outerHTML',
                style: TextStyle(
                  color: theme.textSecondary,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => _copy(outerHtml),
                child: Icon(Icons.copy, size: 12, color: theme.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            outerHtml,
            style: TextStyle(
              color: theme.textMuted,
              fontSize: 9.5,
              fontFamily: 'monospace',
            ),
            maxLines: 6,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

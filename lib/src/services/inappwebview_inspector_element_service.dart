import 'dart:convert';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import '../core/inappwebview_inspector_element_info.dart';

/// Injects and manages a Chrome DevTools-style HTML element picker inside an
/// [InAppWebViewController].
///
/// Uses inline `element.style.*` properties only (CSP-safe), supports Open
/// Shadow DOM recursion, live touch-drag preview with release-to-confirm,
/// persistent Box Model highlighting, and `window.$0` / `window.$1` console
/// bindings.
class InAppWebViewInspectorElementService {
  const InAppWebViewInspectorElementService._();

  /// JavaScript handler name used to deliver selected element snapshots back
  /// to Flutter.
  static const String jsHandlerName = '__inappwebviewInspectorElement';

  /// Root element ID for the injected Box Model highlight overlay.
  static const String overlayRootId = '__inappwebview_inspector_picker_root__';

  /// Starts interactive element pick mode on [controller].
  ///
  /// Touch/drag (or mouse hover) previews the Box Model highlight in real time,
  /// and releasing the touch (or clicking) confirms the selection and invokes
  /// [onElementSelected] while keeping the highlight visible on the page.
  static Future<bool> startPicker({
    required String webViewId,
    required InAppWebViewController controller,
    required void Function(InAppWebViewInspectorElementInfo info)
        onElementSelected,
  }) async {
    try {
      controller.addJavaScriptHandler(
        handlerName: jsHandlerName,
        callback: (args) {
          if (args.isEmpty) {
            return null;
          }
          final decoded = _decodePayload(args.first);
          if (decoded != null) {
            onElementSelected(
              InAppWebViewInspectorElementInfo.fromJsPayload(
                webViewId,
                decoded,
              ),
            );
          }
          return null;
        },
      );

      await controller.evaluateJavascript(source: buildStartPickerScript());
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Stops interactive element pick mode and detaches capture listeners.
  ///
  /// When [clearHighlight] is `true`, also removes the highlight overlay from
  /// the page.
  static Future<bool> stopPicker({
    required InAppWebViewController controller,
    bool clearHighlight = false,
  }) async {
    var succeeded = true;
    try {
      await controller.evaluateJavascript(
        source: buildStopPickerScript(clearHighlight: clearHighlight),
      );
    } catch (_) {
      succeeded = false;
    }
    try {
      controller.removeJavaScriptHandler(handlerName: jsHandlerName);
    } catch (_) {
      // Ignore if handler was not registered or controller is detached.
    }
    return succeeded;
  }

  /// Removes any active Box Model highlight overlay from the page.
  static Future<bool> clearHighlight({
    required InAppWebViewController controller,
  }) async {
    try {
      await controller.evaluateJavascript(source: buildClearHighlightScript());
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Navigates from the currently selected element (`window.$0`) to its
  /// parent, sibling, or indexed child, refreshes the highlight overlay, and
  /// returns the updated [InAppWebViewInspectorElementInfo].
  static Future<InAppWebViewInspectorElementInfo?> selectRelativeNode({
    required String webViewId,
    required InAppWebViewController controller,
    required InAppWebViewInspectorElementDirection direction,
    int? childIndex,
  }) async {
    return _evaluateSnapshot(
      webViewId: webViewId,
      controller: controller,
      script: buildSelectRelativeScript(
        direction: direction,
        childIndex: childIndex,
      ),
    );
  }

  /// Toggles visibility (`display: none` vs original `display`) on `window.$0`.
  static Future<InAppWebViewInspectorElementInfo?> toggleVisibility({
    required String webViewId,
    required InAppWebViewController controller,
  }) {
    return _evaluateSnapshot(
      webViewId: webViewId,
      controller: controller,
      script: buildToggleVisibilityScript(),
    );
  }

  /// Removes `window.$0` from the DOM (saving 1-level undo state) and selects
  /// its parent element.
  static Future<InAppWebViewInspectorElementInfo?> deleteElement({
    required String webViewId,
    required InAppWebViewController controller,
  }) {
    return _evaluateSnapshot(
      webViewId: webViewId,
      controller: controller,
      script: buildDeleteElementScript(),
    );
  }

  /// Restores the most recently deleted element to its original DOM position
  /// and selects it as `window.$0`.
  static Future<InAppWebViewInspectorElementInfo?> undoDelete({
    required String webViewId,
    required InAppWebViewController controller,
  }) {
    return _evaluateSnapshot(
      webViewId: webViewId,
      controller: controller,
      script: buildUndoDeleteScript(),
    );
  }

  /// Clones `window.$0` (stripping duplicate `id`), inserts the clone right
  /// after it, and selects the cloned element.
  static Future<InAppWebViewInspectorElementInfo?> duplicateElement({
    required String webViewId,
    required InAppWebViewController controller,
  }) {
    return _evaluateSnapshot(
      webViewId: webViewId,
      controller: controller,
      script: buildDuplicateElementScript(),
    );
  }

  /// Updates `textContent` of `window.$0`.
  static Future<InAppWebViewInspectorElementInfo?> setText({
    required String webViewId,
    required InAppWebViewController controller,
    required String text,
  }) {
    return _evaluateSnapshot(
      webViewId: webViewId,
      controller: controller,
      script: buildSetTextScript(text),
    );
  }

  /// Creates or updates attribute [name] on `window.$0`.
  static Future<InAppWebViewInspectorElementInfo?> setAttribute({
    required String webViewId,
    required InAppWebViewController controller,
    required String name,
    required String value,
  }) {
    return _evaluateSnapshot(
      webViewId: webViewId,
      controller: controller,
      script: buildSetAttributeScript(name: name, value: value),
    );
  }

  /// Removes attribute [name] from `window.$0`.
  static Future<InAppWebViewInspectorElementInfo?> removeAttribute({
    required String webViewId,
    required InAppWebViewController controller,
    required String name,
  }) {
    return _evaluateSnapshot(
      webViewId: webViewId,
      controller: controller,
      script: buildRemoveAttributeScript(name),
    );
  }

  /// Sets (or removes when [value] is empty) an inline CSS [property] on
  /// `window.$0`.
  static Future<InAppWebViewInspectorElementInfo?> setInlineStyle({
    required String webViewId,
    required InAppWebViewController controller,
    required String property,
    required String value,
  }) {
    return _evaluateSnapshot(
      webViewId: webViewId,
      controller: controller,
      script: buildSetStyleScript(property: property, value: value),
    );
  }

  /// Appends [html] inside `window.$0` via `insertAdjacentHTML('beforeend', ...)`.
  static Future<InAppWebViewInspectorElementInfo?> insertChildHtml({
    required String webViewId,
    required InAppWebViewController controller,
    required String html,
  }) {
    return _evaluateSnapshot(
      webViewId: webViewId,
      controller: controller,
      script: buildInsertChildHtmlScript(html),
    );
  }

  static Future<InAppWebViewInspectorElementInfo?> _evaluateSnapshot({
    required String webViewId,
    required InAppWebViewController controller,
    required String script,
  }) async {
    try {
      final raw = await controller.evaluateJavascript(source: script);
      final decoded = _decodePayload(raw);
      if (decoded == null) {
        return null;
      }
      return InAppWebViewInspectorElementInfo.fromJsPayload(webViewId, decoded);
    } catch (_) {
      return null;
    }
  }

  static Map<String, dynamic>? _decodePayload(dynamic raw) {
    if (raw == null) {
      return null;
    }
    if (raw is Map) {
      return raw.map((k, v) => MapEntry(k.toString(), v));
    }
    if (raw is String) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty || trimmed == 'null') {
        return null;
      }
      try {
        final parsed = jsonDecode(trimmed);
        if (parsed is Map) {
          return parsed.map((k, v) => MapEntry(k.toString(), v));
        }
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  /// Generates the self-contained CSP-safe Element Picker JavaScript engine.
  static String buildStartPickerScript() {
    return '''
(function() {
  var OVERLAY_ID = '$overlayRootId';
  var HANDLER_NAME = '$jsHandlerName';

  if (window.__inappwebviewInspectorPicker && window.__inappwebviewInspectorPicker.stop) {
    window.__inappwebviewInspectorPicker.stop(false);
  }

  var state = window.__inappwebviewInspectorPicker || {};
  window.__inappwebviewInspectorPicker = state;

  function px(v) {
    var n = parseFloat(v);
    return isNaN(n) ? 0 : n;
  }

  function isOverlayNode(el) {
    var cur = el;
    while (cur) {
      if (cur.id === OVERLAY_ID) return true;
      cur = cur.parentNode || cur.host || null;
    }
    return false;
  }

  function ensureOverlay() {
    var root = document.getElementById(OVERLAY_ID);
    if (root) return root;

    root = document.createElement('div');
    root.id = OVERLAY_ID;
    root.style.position = 'fixed';
    root.style.top = '0';
    root.style.left = '0';
    root.style.width = '0';
    root.style.height = '0';
    root.style.pointerEvents = 'none';
    root.style.zIndex = '2147483647';

    function makeBox(bg, border) {
      var box = document.createElement('div');
      box.style.position = 'fixed';
      box.style.pointerEvents = 'none';
      box.style.boxSizing = 'border-box';
      box.style.background = bg;
      if (border) box.style.border = border;
      root.appendChild(box);
      return box;
    }

    root.__marginBox = makeBox('rgba(246, 178, 107, 0.34)', '');
    root.__paddingBox = makeBox('rgba(147, 196, 125, 0.34)', '');
    root.__contentBox = makeBox('rgba(59, 130, 246, 0.26)', '1.5px solid #3B82F6');

    var tip = document.createElement('div');
    tip.style.position = 'fixed';
    tip.style.pointerEvents = 'none';
    tip.style.background = 'rgba(15, 23, 42, 0.94)';
    tip.style.color = '#F8FAFC';
    tip.style.fontFamily = 'ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace';
    tip.style.fontSize = '11px';
    tip.style.fontWeight = '600';
    tip.style.lineHeight = '1.3';
    tip.style.padding = '3px 7px';
    tip.style.borderRadius = '5px';
    tip.style.border = '1px solid rgba(59, 130, 246, 0.65)';
    tip.style.whiteSpace = 'nowrap';
    tip.style.maxWidth = '85vw';
    tip.style.overflow = 'hidden';
    tip.style.textOverflow = 'ellipsis';
    tip.style.boxShadow = '0 4px 12px rgba(0, 0, 0, 0.35)';
    root.appendChild(tip);
    root.__tooltip = tip;

    (document.documentElement || document.body).appendChild(root);
    return root;
  }

  function applyRect(box, left, top, width, height) {
    box.style.left = left + 'px';
    box.style.top = top + 'px';
    box.style.width = Math.max(0, width) + 'px';
    box.style.height = Math.max(0, height) + 'px';
  }

  function formatTagLabel(el) {
    var label = (el.tagName || 'element').toLowerCase();
    if (el.id) label += '#' + el.id;
    if (el.classList && el.classList.length > 0) {
      var max = Math.min(el.classList.length, 2);
      for (var i = 0; i < max; i++) {
        label += '.' + el.classList[i];
      }
      if (el.classList.length > 2) label += '.+' + (el.classList.length - 2);
    }
    return label;
  }

  function highlightElement(el) {
    if (!el || !el.getBoundingClientRect) return;
    state.highlightedElement = el;
    var root = ensureOverlay();
    var rect = el.getBoundingClientRect();
    var cs = window.getComputedStyle(el);

    var mt = px(cs.marginTop), mr = px(cs.marginRight), mb = px(cs.marginBottom), ml = px(cs.marginLeft);
    var bt = px(cs.borderTopWidth), br = px(cs.borderRightWidth), bb = px(cs.borderBottomWidth), bl = px(cs.borderLeftWidth);
    var pt = px(cs.paddingTop), pr = px(cs.paddingRight), pb = px(cs.paddingBottom), pl = px(cs.paddingLeft);

    applyRect(root.__marginBox, rect.left - ml, rect.top - mt, rect.width + ml + mr, rect.height + mt + mb);
    applyRect(root.__paddingBox, rect.left + bl, rect.top + bt, rect.width - bl - br, rect.height - bt - bb);
    applyRect(root.__contentBox, rect.left + bl + pl, rect.top + bt + pt, rect.width - bl - br - pl - pr, rect.height - bt - bb - pt - pb);

    var tip = root.__tooltip;
    tip.textContent = formatTagLabel(el) + '  ' + Math.round(rect.width) + ' × ' + Math.round(rect.height);
    var tipTop = rect.top - 26;
    if (tipTop < 6) {
      tipTop = Math.min(window.innerHeight - 28, rect.bottom + 6);
    }
    var tipLeft = Math.max(6, Math.min(rect.left, window.innerWidth - 220));
    tip.style.top = tipTop + 'px';
    tip.style.left = tipLeft + 'px';

    if (!state.repositionListener) {
      state.repositionListener = function() {
        if (state.highlightedElement && document.contains(state.highlightedElement)) {
          highlightElement(state.highlightedElement);
        }
      };
      window.addEventListener('scroll', state.repositionListener, true);
      window.addEventListener('resize', state.repositionListener, true);
    }
  }

  function clearHighlight() {
    state.highlightedElement = null;
    var root = document.getElementById(OVERLAY_ID);
    if (root && root.parentNode) {
      root.parentNode.removeChild(root);
    }
    if (state.repositionListener) {
      window.removeEventListener('scroll', state.repositionListener, true);
      window.removeEventListener('resize', state.repositionListener, true);
      state.repositionListener = null;
    }
  }

  function resolveDeepElement(x, y) {
    var list = document.elementsFromPoint ? document.elementsFromPoint(x, y) : [document.elementFromPoint(x, y)];
    var el = null;
    for (var i = 0; i < list.length; i++) {
      if (list[i] && !isOverlayNode(list[i])) {
        el = list[i];
        break;
      }
    }
    var depth = 0;
    while (el && el.shadowRoot && typeof el.shadowRoot.elementFromPoint === 'function' && depth < 10) {
      var inner = el.shadowRoot.elementFromPoint(x, y);
      if (!inner || inner === el || isOverlayNode(inner)) break;
      el = inner;
      depth++;
    }
    return el;
  }

  function cssEscapeIdent(str) {
    if (typeof CSS !== 'undefined' && typeof CSS.escape === 'function') {
      return CSS.escape(str);
    }
    return String(str).replace(/([^a-zA-Z0-9_-])/g, '\\\\\$1');
  }

  function buildCssSelector(el) {
    if (!el || el.nodeType !== 1) return '';
    if (el.id) return '#' + cssEscapeIdent(el.id);
    var parts = [];
    var cur = el;
    var steps = 0;
    while (cur && cur.nodeType === 1 && steps < 6) {
      var tag = cur.tagName.toLowerCase();
      if (cur.id) {
        parts.unshift(tag + '#' + cssEscapeIdent(cur.id));
        break;
      }
      var cls = '';
      if (cur.classList && cur.classList.length > 0) {
        for (var i = 0; i < Math.min(cur.classList.length, 2); i++) {
          cls += '.' + cssEscapeIdent(cur.classList[i]);
        }
      }
      var parent = cur.parentElement;
      var nth = '';
      if (parent && !cls) {
        var same = 0, idx = 0;
        for (var j = 0; j < parent.children.length; j++) {
          if (parent.children[j].tagName === cur.tagName) {
            same++;
            if (parent.children[j] === cur) idx = same;
          }
        }
        if (same > 1) nth = ':nth-of-type(' + idx + ')';
      }
      parts.unshift(tag + cls + nth);
      cur = parent;
      steps++;
    }
    return parts.join(' > ');
  }

  function buildXPath(el) {
    if (!el || el.nodeType !== 1) return '';
    if (el.id) return '//*[@id="' + el.id.replace(/"/g, '\\\\"') + '"]';
    var parts = [];
    var cur = el;
    while (cur && cur.nodeType === 1) {
      var tag = cur.tagName.toLowerCase();
      var idx = 1;
      var sib = cur.previousElementSibling;
      while (sib) {
        if (sib.tagName === cur.tagName) idx++;
        sib = sib.previousElementSibling;
      }
      parts.unshift(tag + '[' + idx + ']');
      cur = cur.parentElement;
    }
    return '/' + parts.join('/');
  }

  function summarizeNode(el, childIndex) {
    if (!el || el.nodeType !== 1) return null;
    var classes = [];
    if (el.classList) {
      for (var i = 0; i < el.classList.length; i++) classes.push(el.classList[i]);
    }
    var obj = {
      tagName: (el.tagName || 'element').toLowerCase(),
      id: el.id || '',
      classes: classes
    };
    if (typeof childIndex === 'number') obj.childIndex = childIndex;
    return obj;
  }

  function serializeElement(el) {
    if (!el || el.nodeType !== 1) return null;
    var rect = el.getBoundingClientRect();
    var cs = window.getComputedStyle(el);

    var classes = [];
    if (el.classList) {
      for (var i = 0; i < el.classList.length; i++) classes.push(el.classList[i]);
    }

    var attrs = {};
    if (el.attributes) {
      for (var a = 0; a < el.attributes.length; a++) {
        var attr = el.attributes[a];
        if (attr && attr.name) attrs[attr.name] = String(attr.value || '').slice(0, 300);
      }
    }

    var styleProps = [
      'display', 'position', 'box-sizing', 'width', 'height',
      'flex-direction', 'justify-content', 'align-items', 'gap',
      'color', 'background-color', 'font-family', 'font-size', 'font-weight', 'line-height', 'text-align',
      'margin', 'padding', 'border', 'border-radius',
      'overflow', 'opacity', 'z-index', 'visibility', 'pointer-events'
    ];
    var styles = {};
    for (var s = 0; s < styleProps.length; s++) {
      var prop = styleProps[s];
      var val = cs.getPropertyValue(prop);
      if (val && val.trim()) styles[prop] = val.trim();
    }

    var children = [];
    if (el.children) {
      var maxChildren = Math.min(el.children.length, 30);
      for (var c = 0; c < maxChildren; c++) {
        if (!isOverlayNode(el.children[c])) {
          children.push(summarizeNode(el.children[c], c));
        }
      }
    }

    var textPreview = '';
    try {
      textPreview = String(el.innerText || el.textContent || '').replace(/\\s+/g, ' ').trim().slice(0, 200);
    } catch (_) {}

    var htmlPreview = '';
    try {
      htmlPreview = String(el.outerHTML || '').slice(0, 1000);
    } catch (_) {}

    var rootNode = el.getRootNode ? el.getRootNode() : document;
    var inShadow = typeof ShadowRoot !== 'undefined' && rootNode instanceof ShadowRoot;

    return {
      tagName: (el.tagName || 'element').toLowerCase(),
      id: el.id || '',
      classes: classes,
      cssSelector: buildCssSelector(el),
      xpath: buildXPath(el),
      textPreview: textPreview,
      outerHtmlPreview: htmlPreview,
      attributes: attrs,
      boxModel: {
        width: rect.width,
        height: rect.height,
        top: rect.top,
        left: rect.left,
        marginTop: px(cs.marginTop),
        marginRight: px(cs.marginRight),
        marginBottom: px(cs.marginBottom),
        marginLeft: px(cs.marginLeft),
        borderTop: px(cs.borderTopWidth),
        borderRight: px(cs.borderRightWidth),
        borderBottom: px(cs.borderBottomWidth),
        borderLeft: px(cs.borderLeftWidth),
        paddingTop: px(cs.paddingTop),
        paddingRight: px(cs.paddingRight),
        paddingBottom: px(cs.paddingBottom),
        paddingLeft: px(cs.paddingLeft)
      },
      computedStyles: styles,
      parent: summarizeNode(el.parentElement),
      children: children,
      hasPrevSibling: !!el.previousElementSibling,
      hasNextSibling: !!el.nextElementSibling,
      isInsideShadowDom: inShadow,
      isHidden: cs.display === 'none' || el.style.display === 'none',
      canUndoDelete: !!(window.__inappwebviewInspectorLastRemoved && window.__inappwebviewInspectorLastRemoved.parent && document.contains(window.__inappwebviewInspectorLastRemoved.parent))
    };
  }

  function bindAndConfirm(el) {
    if (!el || isOverlayNode(el)) return;
    if (window.\$0 && window.\$0 !== el) {
      window.\$1 = window.\$0;
    }
    window.\$0 = el;
    highlightElement(el);
    var snapshot = serializeElement(el);
    stopPicker(false);

    // Swallow the trailing synthetic click event right after touchend.
    var swallowClick = function(ev) {
      ev.preventDefault();
      ev.stopImmediatePropagation();
      ev.stopPropagation();
    };
    document.addEventListener('click', swallowClick, true);
    setTimeout(function() {
      document.removeEventListener('click', swallowClick, true);
    }, 400);

    if (window.flutter_inappwebview && typeof window.flutter_inappwebview.callHandler === 'function') {
      try {
        window.flutter_inappwebview.callHandler(HANDLER_NAME, snapshot);
      } catch (_) {}
    }
  }

  var lastTouchTarget = null;
  var activeTouch = false;

  function onTouchStart(e) {
    if (!state.active) return;
    e.preventDefault();
    e.stopImmediatePropagation();
    e.stopPropagation();
    activeTouch = true;
    var t = e.touches && e.touches[0];
    if (!t) return;
    var el = resolveDeepElement(t.clientX, t.clientY);
    if (el) {
      lastTouchTarget = el;
      highlightElement(el);
    }
  }

  function onTouchMove(e) {
    if (!state.active) return;
    e.preventDefault();
    e.stopImmediatePropagation();
    e.stopPropagation();
    var t = e.touches && e.touches[0];
    if (!t) return;
    var el = resolveDeepElement(t.clientX, t.clientY);
    if (el) {
      lastTouchTarget = el;
      highlightElement(el);
    }
  }

  function onTouchEnd(e) {
    if (!state.active) return;
    e.preventDefault();
    e.stopImmediatePropagation();
    e.stopPropagation();
    var target = lastTouchTarget;
    if (!target && e.changedTouches && e.changedTouches[0]) {
      var t = e.changedTouches[0];
      target = resolveDeepElement(t.clientX, t.clientY);
    }
    activeTouch = false;
    lastTouchTarget = null;
    if (target) {
      bindAndConfirm(target);
    }
  }

  function onMouseMove(e) {
    if (!state.active || activeTouch) return;
    var el = resolveDeepElement(e.clientX, e.clientY);
    if (el) highlightElement(el);
  }

  function onMouseDown(e) {
    if (!state.active || activeTouch) return;
    e.preventDefault();
    e.stopImmediatePropagation();
    e.stopPropagation();
  }

  function onClick(e) {
    if (!state.active || activeTouch) return;
    e.preventDefault();
    e.stopImmediatePropagation();
    e.stopPropagation();
    var el = resolveDeepElement(e.clientX, e.clientY);
    if (el) {
      bindAndConfirm(el);
    }
  }

  function stopPicker(shouldClear) {
    state.active = false;
    document.removeEventListener('touchstart', onTouchStart, true);
    document.removeEventListener('touchmove', onTouchMove, true);
    document.removeEventListener('touchend', onTouchEnd, true);
    document.removeEventListener('touchcancel', onTouchEnd, true);
    document.removeEventListener('mousemove', onMouseMove, true);
    document.removeEventListener('mousedown', onMouseDown, true);
    document.removeEventListener('click', onClick, true);
    if (shouldClear) {
      clearHighlight();
    }
  }

  state.active = true;
  state.stop = stopPicker;
  state.clearHighlight = clearHighlight;
  state.highlightElement = highlightElement;
  state.serializeElement = serializeElement;

  document.addEventListener('touchstart', onTouchStart, { capture: true, passive: false });
  document.addEventListener('touchmove', onTouchMove, { capture: true, passive: false });
  document.addEventListener('touchend', onTouchEnd, { capture: true, passive: false });
  document.addEventListener('touchcancel', onTouchEnd, { capture: true, passive: false });
  document.addEventListener('mousemove', onMouseMove, true);
  document.addEventListener('mousedown', onMouseDown, true);
  document.addEventListener('click', onClick, true);
})();
''';
  }

  /// Generates JS to stop picker listeners and optionally clear the highlight.
  static String buildStopPickerScript({bool clearHighlight = false}) {
    final clearFlag = clearHighlight ? 'true' : 'false';
    return '''
(function() {
  var p = window.__inappwebviewInspectorPicker;
  if (p && typeof p.stop === 'function') {
    p.stop($clearFlag);
  } else if ($clearFlag) {
    var root = document.getElementById('$overlayRootId');
    if (root && root.parentNode) root.parentNode.removeChild(root);
  }
})();
''';
  }

  /// Generates JS to remove the Box Model highlight overlay from the DOM.
  static String buildClearHighlightScript() {
    return '''
(function() {
  var p = window.__inappwebviewInspectorPicker;
  if (p && typeof p.clearHighlight === 'function') {
    p.clearHighlight();
  } else {
    var root = document.getElementById('$overlayRootId');
    if (root && root.parentNode) root.parentNode.removeChild(root);
  }
})();
''';
  }

  /// Generates JS to move `window.$0` to a relative DOM node, update the
  /// highlight overlay, and return the serialized element snapshot.
  static String buildSelectRelativeScript({
    required InAppWebViewInspectorElementDirection direction,
    int? childIndex,
  }) {
    final String resolverExpr;
    switch (direction) {
      case InAppWebViewInspectorElementDirection.parent:
        resolverExpr = 'cur.parentElement';
      case InAppWebViewInspectorElementDirection.prevSibling:
        resolverExpr = 'cur.previousElementSibling';
      case InAppWebViewInspectorElementDirection.nextSibling:
        resolverExpr = 'cur.nextElementSibling';
      case InAppWebViewInspectorElementDirection.child:
        final idx = childIndex ?? 0;
        resolverExpr = '(cur.children && cur.children[$idx]) || null';
    }

    return '''
(function() {
  var p = window.__inappwebviewInspectorPicker;
  var cur = window.\$0;
  if (!p || !cur) return null;
  var next = $resolverExpr;
  if (!next || next.nodeType !== 1 || next.id === '$overlayRootId') return null;
  window.\$1 = cur;
  window.\$0 = next;
  try {
    next.scrollIntoView({ behavior: 'smooth', block: 'nearest', inline: 'nearest' });
  } catch (_) {}
  if (typeof p.highlightElement === 'function') {
    p.highlightElement(next);
  }
  if (typeof p.serializeElement === 'function') {
    return JSON.stringify(p.serializeElement(next));
  }
  return null;
})();
''';
  }

  static String _wrapElementMutation(String body) {
    return '''
(function() {
  var p = window.__inappwebviewInspectorPicker;
  var el = window.\$0;
  if (!p || !el || el.nodeType !== 1) return null;
  try {
    $body
  } catch (_) {
    return null;
  }
  if (!window.\$0 || window.\$0.nodeType !== 1) return null;
  if (typeof p.highlightElement === 'function') {
    p.highlightElement(window.\$0);
  }
  if (typeof p.serializeElement === 'function') {
    return JSON.stringify(p.serializeElement(window.\$0));
  }
  return null;
})();
''';
  }

  /// Generates JS to toggle `display: none` on `window.$0`.
  static String buildToggleVisibilityScript() {
    return _wrapElementMutation('''
    var cs = window.getComputedStyle(el);
    if (cs.display === 'none' || el.style.display === 'none') {
      var prev = el.__inspectorPrevDisplay;
      if (prev && prev !== 'none') {
        el.style.display = prev;
      } else {
        el.style.removeProperty('display');
      }
      delete el.__inspectorPrevDisplay;
    } else {
      el.__inspectorPrevDisplay = el.style.display || '';
      el.style.setProperty('display', 'none', 'important');
    }
''');
  }

  /// Generates JS to delete `window.$0`, store 1-level undo info, and select
  /// its parent element.
  static String buildDeleteElementScript() {
    return '''
(function() {
  var p = window.__inappwebviewInspectorPicker;
  var el = window.\$0;
  if (!p || !el || el.nodeType !== 1 || el === document.documentElement || el === document.body) {
    return null;
  }
  var parent = el.parentNode;
  var parentEl = el.parentElement;
  if (!parent) return null;
  window.__inappwebviewInspectorLastRemoved = {
    node: el,
    parent: parent,
    nextSibling: el.nextSibling
  };
  parent.removeChild(el);
  if (parentEl && parentEl.nodeType === 1) {
    window.\$0 = parentEl;
    if (typeof p.highlightElement === 'function') {
      p.highlightElement(parentEl);
    }
    if (typeof p.serializeElement === 'function') {
      return JSON.stringify(p.serializeElement(parentEl));
    }
  } else if (typeof p.clearHighlight === 'function') {
    p.clearHighlight();
  }
  return null;
})();
''';
  }

  /// Generates JS to undo the most recent element deletion.
  static String buildUndoDeleteScript() {
    return '''
(function() {
  var p = window.__inappwebviewInspectorPicker;
  var saved = window.__inappwebviewInspectorLastRemoved;
  if (!p || !saved || !saved.node || !saved.parent || !document.contains(saved.parent)) {
    return null;
  }
  var ref = (saved.nextSibling && saved.nextSibling.parentNode === saved.parent)
      ? saved.nextSibling
      : null;
  saved.parent.insertBefore(saved.node, ref);
  window.__inappwebviewInspectorLastRemoved = null;
  window.\$0 = saved.node;
  if (typeof p.highlightElement === 'function') {
    p.highlightElement(saved.node);
  }
  if (typeof p.serializeElement === 'function') {
    return JSON.stringify(p.serializeElement(saved.node));
  }
  return null;
})();
''';
  }

  /// Generates JS to clone `window.$0` and select the newly inserted clone.
  static String buildDuplicateElementScript() {
    return _wrapElementMutation('''
    if (!el.parentNode || el === document.documentElement || el === document.body) {
      return null;
    }
    var clone = el.cloneNode(true);
    if (clone.id) clone.removeAttribute('id');
    el.parentNode.insertBefore(clone, el.nextSibling);
    window.\$1 = el;
    window.\$0 = clone;
''');
  }

  /// Generates JS to update `textContent` on `window.$0`.
  static String buildSetTextScript(String text) {
    final encoded = jsonEncode(text);
    return _wrapElementMutation('el.textContent = $encoded;');
  }

  /// Generates JS to set an attribute on `window.$0`.
  static String buildSetAttributeScript({
    required String name,
    required String value,
  }) {
    final encodedName = jsonEncode(name);
    final encodedValue = jsonEncode(value);
    return _wrapElementMutation(
        'el.setAttribute($encodedName, $encodedValue);');
  }

  /// Generates JS to remove an attribute from `window.$0`.
  static String buildRemoveAttributeScript(String name) {
    final encodedName = jsonEncode(name);
    return _wrapElementMutation('el.removeAttribute($encodedName);');
  }

  /// Generates JS to set or remove an inline CSS style property on `window.$0`.
  static String buildSetStyleScript({
    required String property,
    required String value,
  }) {
    final encodedProp = jsonEncode(property);
    final encodedVal = jsonEncode(value.trim());
    return _wrapElementMutation('''
    if ($encodedVal === '') {
      el.style.removeProperty($encodedProp);
    } else {
      el.style.setProperty($encodedProp, $encodedVal);
    }
''');
  }

  /// Generates JS to append child HTML inside `window.$0`.
  static String buildInsertChildHtmlScript(String html) {
    final encodedHtml = jsonEncode(html);
    return _wrapElementMutation(
      'el.insertAdjacentHTML("beforeend", $encodedHtml);',
    );
  }
}

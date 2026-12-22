part of 'inappwebview_inspector_impl.dart';

/// HTML Element Picker & live DOM mutation state management.
mixin _InspectorElementMixin on _InAppWebViewInspectorStateBase
    implements InAppWebViewInspectorInterface {
  bool _isElementPickerActive = false;
  String? _elementPickerWebViewId;
  InAppWebViewInspectorElementInfo? _selectedElement;

  final StreamController<bool> _elementPickerActiveController =
      StreamController<bool>.broadcast();
  final StreamController<InAppWebViewInspectorElementInfo?>
      _selectedElementController =
      StreamController<InAppWebViewInspectorElementInfo?>.broadcast();

  @override
  Stream<bool> get isElementPickerActiveStream =>
      _elementPickerActiveController.stream;

  @override
  Stream<InAppWebViewInspectorElementInfo?> get selectedElementStream =>
      _selectedElementController.stream;

  @override
  bool get isElementPickerActive => _isElementPickerActive;

  @override
  InAppWebViewInspectorElementInfo? get selectedElement => _selectedElement;

  @override
  Future<bool> startElementPicker({String? webViewId}) async {
    final targetId = (webViewId != null && webViewId.isNotEmpty)
        ? webViewId
        : _activeWebViewId;
    final webView = _webViews[targetId];
    if (webView == null) {
      return false;
    }

    if (_isElementPickerActive &&
        _elementPickerWebViewId != null &&
        _elementPickerWebViewId != targetId) {
      await stopElementPicker(clearHighlight: true);
    }

    final started = await InAppWebViewInspectorElementService.startPicker(
      webViewId: targetId,
      controller: webView.controller,
      onElementSelected: (info) {
        if (_isDisposed) {
          return;
        }
        _isElementPickerActive = false;
        _elementPickerWebViewId = null;
        _selectedElement = info;
        _safeAdd(_elementPickerActiveController, false);
        _safeAdd(_selectedElementController, info);
      },
    );

    if (started) {
      _isElementPickerActive = true;
      _elementPickerWebViewId = targetId;
      _safeAdd(_elementPickerActiveController, true);
    }
    return started;
  }

  @override
  Future<bool> stopElementPicker({bool clearHighlight = false}) async {
    final targetId = _elementPickerWebViewId ?? _activeWebViewId;
    final webView = _webViews[targetId];
    _isElementPickerActive = false;
    _elementPickerWebViewId = null;
    _safeAdd(_elementPickerActiveController, false);

    if (webView == null) {
      return false;
    }
    return InAppWebViewInspectorElementService.stopPicker(
      controller: webView.controller,
      clearHighlight: clearHighlight,
    );
  }

  @override
  Future<bool> clearElementHighlight() async {
    final targetId = _selectedElement?.webViewId ?? _activeWebViewId;
    final webView = _webViews[targetId];
    if (webView == null) {
      return false;
    }
    return InAppWebViewInspectorElementService.clearHighlight(
      controller: webView.controller,
    );
  }

  Future<InAppWebViewInspectorElementInfo?> _runElementMutation(
    Future<InAppWebViewInspectorElementInfo?> Function(
      String webViewId,
      InAppWebViewController controller,
    ) action,
  ) async {
    final targetId = _selectedElement?.webViewId ?? _activeWebViewId;
    final webView = _webViews[targetId];
    if (webView == null) {
      return null;
    }
    final next = await action(targetId, webView.controller);
    if (next != null && !_isDisposed) {
      _selectedElement = next;
      _safeAdd(_selectedElementController, next);
    }
    return next;
  }

  @override
  Future<InAppWebViewInspectorElementInfo?> selectRelativeElement(
    InAppWebViewInspectorElementDirection direction, {
    int? childIndex,
  }) {
    return _runElementMutation(
      (id, controller) =>
          InAppWebViewInspectorElementService.selectRelativeNode(
        webViewId: id,
        controller: controller,
        direction: direction,
        childIndex: childIndex,
      ),
    );
  }

  @override
  Future<InAppWebViewInspectorElementInfo?> toggleSelectedElementVisibility() {
    return _runElementMutation(
      (id, controller) => InAppWebViewInspectorElementService.toggleVisibility(
        webViewId: id,
        controller: controller,
      ),
    );
  }

  @override
  Future<InAppWebViewInspectorElementInfo?> deleteSelectedElement() {
    return _runElementMutation(
      (id, controller) => InAppWebViewInspectorElementService.deleteElement(
        webViewId: id,
        controller: controller,
      ),
    );
  }

  @override
  Future<InAppWebViewInspectorElementInfo?> undoElementDelete() {
    return _runElementMutation(
      (id, controller) => InAppWebViewInspectorElementService.undoDelete(
        webViewId: id,
        controller: controller,
      ),
    );
  }

  @override
  Future<InAppWebViewInspectorElementInfo?> duplicateSelectedElement() {
    return _runElementMutation(
      (id, controller) => InAppWebViewInspectorElementService.duplicateElement(
        webViewId: id,
        controller: controller,
      ),
    );
  }

  @override
  Future<InAppWebViewInspectorElementInfo?> setSelectedElementText(
    String text,
  ) {
    return _runElementMutation(
      (id, controller) => InAppWebViewInspectorElementService.setText(
        webViewId: id,
        controller: controller,
        text: text,
      ),
    );
  }

  @override
  Future<InAppWebViewInspectorElementInfo?> setSelectedElementAttribute(
    String name,
    String value,
  ) {
    return _runElementMutation(
      (id, controller) => InAppWebViewInspectorElementService.setAttribute(
        webViewId: id,
        controller: controller,
        name: name,
        value: value,
      ),
    );
  }

  @override
  Future<InAppWebViewInspectorElementInfo?> removeSelectedElementAttribute(
    String name,
  ) {
    return _runElementMutation(
      (id, controller) => InAppWebViewInspectorElementService.removeAttribute(
        webViewId: id,
        controller: controller,
        name: name,
      ),
    );
  }

  @override
  Future<InAppWebViewInspectorElementInfo?> setSelectedElementStyle(
    String property,
    String value,
  ) {
    return _runElementMutation(
      (id, controller) => InAppWebViewInspectorElementService.setInlineStyle(
        webViewId: id,
        controller: controller,
        property: property,
        value: value,
      ),
    );
  }

  @override
  Future<InAppWebViewInspectorElementInfo?> insertChildHtmlIntoSelectedElement(
    String html,
  ) {
    return _runElementMutation(
      (id, controller) => InAppWebViewInspectorElementService.insertChildHtml(
        webViewId: id,
        controller: controller,
        html: html,
      ),
    );
  }

  void _cleanupElementStateForUnregisteredWebView(
    String id,
    InAppWebViewInspectorInstance? removed,
  ) {
    if (_elementPickerWebViewId == id) {
      _isElementPickerActive = false;
      _elementPickerWebViewId = null;
      _safeAdd(_elementPickerActiveController, false);
      if (removed != null) {
        unawaited(
          InAppWebViewInspectorElementService.stopPicker(
            controller: removed.controller,
            clearHighlight: true,
          ),
        );
      }
    }
    if (_selectedElement?.webViewId == id) {
      _selectedElement = null;
      _safeAdd(_selectedElementController, null);
    }
  }

  void _cleanupElementHighlightOnHideOrDispose() {
    if (_isElementPickerActive) {
      unawaited(stopElementPicker(clearHighlight: true));
    } else if (_selectedElement != null) {
      unawaited(clearElementHighlight());
    }
  }

  void _disposeElementControllers() {
    _elementPickerActiveController.close();
    _selectedElementController.close();
  }
}

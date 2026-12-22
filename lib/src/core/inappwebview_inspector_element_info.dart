/// Relative DOM traversal directions from the currently inspected element.
enum InAppWebViewInspectorElementDirection {
  parent,
  prevSibling,
  nextSibling,
  child,
}

/// Numeric box model dimensions and edges (`margin`, `border`, `padding`,
/// `content`) of an inspected DOM element in CSS pixels.
class InAppWebViewInspectorBoxModel {
  final double width;
  final double height;
  final double top;
  final double left;
  final double marginTop;
  final double marginRight;
  final double marginBottom;
  final double marginLeft;
  final double borderTop;
  final double borderRight;
  final double borderBottom;
  final double borderLeft;
  final double paddingTop;
  final double paddingRight;
  final double paddingBottom;
  final double paddingLeft;

  const InAppWebViewInspectorBoxModel({
    this.width = 0,
    this.height = 0,
    this.top = 0,
    this.left = 0,
    this.marginTop = 0,
    this.marginRight = 0,
    this.marginBottom = 0,
    this.marginLeft = 0,
    this.borderTop = 0,
    this.borderRight = 0,
    this.borderBottom = 0,
    this.borderLeft = 0,
    this.paddingTop = 0,
    this.paddingRight = 0,
    this.paddingBottom = 0,
    this.paddingLeft = 0,
  });

  static double _parseDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value.replaceAll('px', '').trim()) ?? 0;
    }
    return 0;
  }

  /// Parses a JS box model map payload.
  factory InAppWebViewInspectorBoxModel.fromMap(Map<String, dynamic>? map) {
    if (map == null) {
      return const InAppWebViewInspectorBoxModel();
    }
    return InAppWebViewInspectorBoxModel(
      width: _parseDouble(map['width']),
      height: _parseDouble(map['height']),
      top: _parseDouble(map['top']),
      left: _parseDouble(map['left']),
      marginTop: _parseDouble(map['marginTop']),
      marginRight: _parseDouble(map['marginRight']),
      marginBottom: _parseDouble(map['marginBottom']),
      marginLeft: _parseDouble(map['marginLeft']),
      borderTop: _parseDouble(map['borderTop']),
      borderRight: _parseDouble(map['borderRight']),
      borderBottom: _parseDouble(map['borderBottom']),
      borderLeft: _parseDouble(map['borderLeft']),
      paddingTop: _parseDouble(map['paddingTop']),
      paddingRight: _parseDouble(map['paddingRight']),
      paddingBottom: _parseDouble(map['paddingBottom']),
      paddingLeft: _parseDouble(map['paddingLeft']),
    );
  }

  /// Formatted integer/compact `W × H` label (e.g. `342 × 48`).
  String get dimensionsLabel {
    final w = width.round();
    final h = height.round();
    return '$w × $h';
  }

  /// Formats a numeric edge value concisely (`-` when 0, integer when whole).
  static String formatEdge(double value) {
    if (value == 0) {
      return '-';
    }
    final rounded = value.roundToDouble();
    if ((value - rounded).abs() < 0.05) {
      return '${rounded.toInt()}';
    }
    return value.toStringAsFixed(1);
  }
}

/// Lightweight summary of a related DOM node (parent or child) for quick
/// one-tap DOM tree navigation inside the Elements tab.
class InAppWebViewInspectorNodeSummary {
  final String tagName;
  final String? id;
  final List<String> classes;
  final int? childIndex;

  const InAppWebViewInspectorNodeSummary({
    required this.tagName,
    this.id,
    this.classes = const [],
    this.childIndex,
  });

  factory InAppWebViewInspectorNodeSummary.fromMap(Map<String, dynamic> map) {
    final rawClasses = map['classes'];
    final classes = rawClasses is List
        ? rawClasses
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList()
        : const <String>[];
    final rawId = map['id']?.toString().trim();
    final rawIndex = map['childIndex'];
    return InAppWebViewInspectorNodeSummary(
      tagName: (map['tagName']?.toString() ?? 'element').toLowerCase(),
      id: (rawId != null && rawId.isNotEmpty) ? rawId : null,
      classes: classes,
      childIndex: rawIndex is num ? rawIndex.toInt() : null,
    );
  }

  /// Compact selector label such as `div#hero.card.active`.
  String get displayLabel {
    final buffer = StringBuffer(tagName);
    if (id != null && id!.isNotEmpty) {
      buffer.write('#$id');
    }
    for (final cls in classes.take(2)) {
      buffer.write('.$cls');
    }
    if (classes.length > 2) {
      buffer.write('.+${classes.length - 2}');
    }
    return buffer.toString();
  }
}

/// Snapshot of a DOM element captured by the WebView Element Picker.
class InAppWebViewInspectorElementInfo {
  final String webViewId;
  final String tagName;
  final String? id;
  final List<String> classes;
  final String cssSelector;
  final String xpath;
  final String? textPreview;
  final String? outerHtmlPreview;
  final Map<String, String> attributes;
  final InAppWebViewInspectorBoxModel boxModel;
  final Map<String, String> computedStyles;
  final InAppWebViewInspectorNodeSummary? parent;
  final List<InAppWebViewInspectorNodeSummary> children;
  final bool hasPrevSibling;
  final bool hasNextSibling;
  final bool isInsideShadowDom;
  final bool isHidden;
  final bool canUndoDelete;
  final DateTime timestamp;

  const InAppWebViewInspectorElementInfo({
    required this.webViewId,
    required this.tagName,
    this.id,
    this.classes = const [],
    required this.cssSelector,
    this.xpath = '',
    this.textPreview,
    this.outerHtmlPreview,
    this.attributes = const {},
    this.boxModel = const InAppWebViewInspectorBoxModel(),
    this.computedStyles = const {},
    this.parent,
    this.children = const [],
    this.hasPrevSibling = false,
    this.hasNextSibling = false,
    this.isInsideShadowDom = false,
    this.isHidden = false,
    this.canUndoDelete = false,
    required this.timestamp,
  });

  /// Compact element header label such as `button#submit.primary`.
  String get displayTag {
    final buffer = StringBuffer(tagName);
    if (id != null && id!.isNotEmpty) {
      buffer.write('#$id');
    }
    for (final cls in classes.take(3)) {
      buffer.write('.$cls');
    }
    if (classes.length > 3) {
      buffer.write('.+${classes.length - 3}');
    }
    return buffer.toString();
  }

  /// Parses a serialized JS payload from `InAppWebViewInspectorElementService`.
  factory InAppWebViewInspectorElementInfo.fromJsPayload(
    String webViewId,
    Map<String, dynamic> payload,
  ) {
    final rawTag = payload['tagName']?.toString().trim();
    final tagName =
        (rawTag != null && rawTag.isNotEmpty) ? rawTag.toLowerCase() : 'div';
    final rawId = payload['id']?.toString().trim();
    final id = (rawId != null && rawId.isNotEmpty) ? rawId : null;

    final rawClasses = payload['classes'];
    final classes = rawClasses is List
        ? rawClasses
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList()
        : const <String>[];

    Map<String, String> parseStringMap(dynamic raw) {
      if (raw is Map) {
        return raw.map((k, v) => MapEntry(k.toString(), v?.toString() ?? ''));
      }
      return const <String, String>{};
    }

    final rawBox = payload['boxModel'];
    final boxModel = rawBox is Map
        ? InAppWebViewInspectorBoxModel.fromMap(
            rawBox.map((k, v) => MapEntry(k.toString(), v)),
          )
        : const InAppWebViewInspectorBoxModel();

    final rawParent = payload['parent'];
    final parent = rawParent is Map
        ? InAppWebViewInspectorNodeSummary.fromMap(
            rawParent.map((k, v) => MapEntry(k.toString(), v)),
          )
        : null;

    final rawChildren = payload['children'];
    final children = <InAppWebViewInspectorNodeSummary>[];
    if (rawChildren is List) {
      for (final item in rawChildren) {
        if (item is Map) {
          children.add(
            InAppWebViewInspectorNodeSummary.fromMap(
              item.map((k, v) => MapEntry(k.toString(), v)),
            ),
          );
        }
      }
    }

    final rawText = payload['textPreview']?.toString();
    final rawHtml = payload['outerHtmlPreview']?.toString();
    final rawSelector = payload['cssSelector']?.toString().trim();

    return InAppWebViewInspectorElementInfo(
      webViewId: webViewId,
      tagName: tagName,
      id: id,
      classes: classes,
      cssSelector: (rawSelector != null && rawSelector.isNotEmpty)
          ? rawSelector
          : tagName,
      xpath: payload['xpath']?.toString() ?? '',
      textPreview: (rawText != null && rawText.trim().isNotEmpty)
          ? rawText.trim()
          : null,
      outerHtmlPreview: (rawHtml != null && rawHtml.trim().isNotEmpty)
          ? rawHtml.trim()
          : null,
      attributes: parseStringMap(payload['attributes']),
      boxModel: boxModel,
      computedStyles: parseStringMap(payload['computedStyles']),
      parent: parent,
      children: children,
      hasPrevSibling: payload['hasPrevSibling'] == true,
      hasNextSibling: payload['hasNextSibling'] == true,
      isInsideShadowDom: payload['isInsideShadowDom'] == true,
      isHidden: payload['isHidden'] == true,
      canUndoDelete: payload['canUndoDelete'] == true,
      timestamp: DateTime.now(),
    );
  }
}

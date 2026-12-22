import 'package:flutter/widgets.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

/// Visual theme configuration for [InAppWebViewInspectorWidget] and
/// [InAppWebViewInspectorPanel].
///
/// Includes built-in [dark] (default) and [light] DevTools presets and supports
/// full customization via [copyWith].
class InAppWebViewInspectorTheme {
  /// Primary surface background color.
  final Color surface;

  /// Elevated surface color (header, input bar, dropdowns, popups).
  final Color surfaceElevated;

  /// Subtle interactive surface color (chips, secondary containers).
  final Color surfaceSubtle;

  /// Recessed console output canvas color.
  final Color consoleBackground;

  /// Subtle hairline border color.
  final Color border;

  /// Primary readable text color.
  final Color textPrimary;

  /// Secondary label and metadata text color.
  final Color textSecondary;

  /// Muted hint and timestamp text color.
  final Color textMuted;

  /// Primary interactive accent color.
  final Color accent;

  /// Soft translucent accent tint for active chips and selections.
  final Color accentSoft;

  /// Color for `LOG` console level badges and accents.
  final Color logColor;

  /// Color for `WARNING` console level badges and accents.
  final Color warnColor;

  /// Color for `ERROR` console level badges and accents.
  final Color errorColor;

  /// Color for `DEBUG` console level badges and accents.
  final Color debugColor;

  /// Fallback color for `INFO` / `TIP` console level badges.
  final Color infoColor;

  /// Text color for `>>` script evaluation result lines.
  final Color resultText;

  /// Syntax color for JSON object keys.
  final Color jsonKey;

  /// Syntax color for JSON string values.
  final Color jsonString;

  /// Syntax color for JSON numeric values.
  final Color jsonNumber;

  /// Syntax color for JSON boolean values.
  final Color jsonBool;

  /// Syntax color for JSON `null` values.
  final Color jsonNull;

  /// Accent color for bookmarked log entries.
  final Color bookmarkColor;

  /// Outer corner radius for the floating inspector window.
  final double borderRadius;

  /// Surface opacity applied to the floating overlay container.
  final double opacity;

  const InAppWebViewInspectorTheme({
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceSubtle,
    required this.consoleBackground,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.accentSoft,
    required this.logColor,
    required this.warnColor,
    required this.errorColor,
    required this.debugColor,
    required this.infoColor,
    required this.resultText,
    required this.jsonKey,
    required this.jsonString,
    required this.jsonNumber,
    required this.jsonBool,
    required this.jsonNull,
    required this.bookmarkColor,
    this.borderRadius = 12.0,
    this.opacity = 0.96,
  });

  /// Modern slate dark DevTools theme (default).
  static const InAppWebViewInspectorTheme dark = InAppWebViewInspectorTheme(
    surface: Color(0xFF111318),
    surfaceElevated: Color(0xFF181C24),
    surfaceSubtle: Color(0xFF212633),
    consoleBackground: Color(0xFF0C0E12),
    border: Color(0xFF2B3140),
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFF94A3B8),
    textMuted: Color(0xFF64748B),
    accent: Color(0xFF3B82F6),
    accentSoft: Color(0x293B82F6),
    logColor: Color(0xFF22C55E),
    warnColor: Color(0xFFF59E0B),
    errorColor: Color(0xFFEF4444),
    debugColor: Color(0xFF38BDF8),
    infoColor: Color(0xFF94A3B8),
    resultText: Color(0xFF93C5FD),
    jsonKey: Color(0xFF7DD3FC),
    jsonString: Color(0xFF86EFAC),
    jsonNumber: Color(0xFFFCD34D),
    jsonBool: Color(0xFFC4B5FD),
    jsonNull: Color(0xFF94A3B8),
    bookmarkColor: Color(0xFFFBBF24),
    borderRadius: 12.0,
    opacity: 0.96,
  );

  /// Clean high-contrast light DevTools theme.
  static const InAppWebViewInspectorTheme light = InAppWebViewInspectorTheme(
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFF8FAFC),
    surfaceSubtle: Color(0xFFEFF3F8),
    consoleBackground: Color(0xFFF8FAFC),
    border: Color(0xFFE2E8F0),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF94A3B8),
    accent: Color(0xFF2563EB),
    accentSoft: Color(0x1F2563EB),
    logColor: Color(0xFF16A34A),
    warnColor: Color(0xFFD97706),
    errorColor: Color(0xFFDC2626),
    debugColor: Color(0xFF0284C7),
    infoColor: Color(0xFF64748B),
    resultText: Color(0xFF1D4ED8),
    jsonKey: Color(0xFF0369A1),
    jsonString: Color(0xFF15803D),
    jsonNumber: Color(0xFFB45309),
    jsonBool: Color(0xFF6D28D9),
    jsonNull: Color(0xFF64748B),
    bookmarkColor: Color(0xFFD97706),
    borderRadius: 12.0,
    opacity: 0.98,
  );

  /// Resolves [dark] or [light] from a platform [Brightness].
  static InAppWebViewInspectorTheme fromBrightness(Brightness brightness) {
    return brightness == Brightness.dark ? dark : light;
  }

  /// Resolves [dark] or [light] dynamically from the ambient [MediaQuery]
  /// platform brightness of [context] (defaults to [dark] when unavailable).
  static InAppWebViewInspectorTheme of(BuildContext context) {
    final brightness =
        MediaQuery.maybePlatformBrightnessOf(context) ?? Brightness.dark;
    return fromBrightness(brightness);
  }

  /// Returns the semantic color for a [ConsoleMessageLevel].
  Color colorForLevel(ConsoleMessageLevel level) {
    switch (level) {
      case ConsoleMessageLevel.ERROR:
        return errorColor;
      case ConsoleMessageLevel.WARNING:
        return warnColor;
      case ConsoleMessageLevel.DEBUG:
        return debugColor;
      case ConsoleMessageLevel.LOG:
        return logColor;
      default:
        return infoColor;
    }
  }

  /// Creates a copy of this theme with the given fields replaced.
  InAppWebViewInspectorTheme copyWith({
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceSubtle,
    Color? consoleBackground,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? accent,
    Color? accentSoft,
    Color? logColor,
    Color? warnColor,
    Color? errorColor,
    Color? debugColor,
    Color? infoColor,
    Color? resultText,
    Color? jsonKey,
    Color? jsonString,
    Color? jsonNumber,
    Color? jsonBool,
    Color? jsonNull,
    Color? bookmarkColor,
    double? borderRadius,
    double? opacity,
  }) {
    return InAppWebViewInspectorTheme(
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      consoleBackground: consoleBackground ?? this.consoleBackground,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      logColor: logColor ?? this.logColor,
      warnColor: warnColor ?? this.warnColor,
      errorColor: errorColor ?? this.errorColor,
      debugColor: debugColor ?? this.debugColor,
      infoColor: infoColor ?? this.infoColor,
      resultText: resultText ?? this.resultText,
      jsonKey: jsonKey ?? this.jsonKey,
      jsonString: jsonString ?? this.jsonString,
      jsonNumber: jsonNumber ?? this.jsonNumber,
      jsonBool: jsonBool ?? this.jsonBool,
      jsonNull: jsonNull ?? this.jsonNull,
      bookmarkColor: bookmarkColor ?? this.bookmarkColor,
      borderRadius: borderRadius ?? this.borderRadius,
      opacity: opacity ?? this.opacity,
    );
  }
}

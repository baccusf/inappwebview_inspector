// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Fallback [MaterialLocalizations] delegate that supports every [Locale]
/// (unlike [DefaultMaterialLocalizations.delegate], which only accepts `'en'`).
///
/// This guarantees that [Localizations.override] always loads
/// [DefaultMaterialLocalizations] synchronously even when the host app's active
/// locale is non-English (e.g., `ko`, `ja`, `zh`).
class _InspectorFallbackMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const _InspectorFallbackMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      DefaultMaterialLocalizations.load(locale);

  @override
  bool shouldReload(_InspectorFallbackMaterialLocalizationsDelegate old) =>
      false;
}

/// Fallback [CupertinoLocalizations] delegate that supports every [Locale].
class _InspectorFallbackCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _InspectorFallbackCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      DefaultCupertinoLocalizations.load(locale);

  @override
  bool shouldReload(_InspectorFallbackCupertinoLocalizationsDelegate old) =>
      false;
}

const LocalizationsDelegate<MaterialLocalizations>
    _fallbackMaterialLocalizationsDelegate =
    _InspectorFallbackMaterialLocalizationsDelegate();

const LocalizationsDelegate<CupertinoLocalizations>
    _fallbackCupertinoLocalizationsDelegate =
    _InspectorFallbackCupertinoLocalizationsDelegate();

/// Ensures SDK [MaterialLocalizations] and [CupertinoLocalizations] are
/// available to [child].
///
/// In Flutter 3.50+, host apps using `package:material_ui/material_ui.dart`
/// (`MaterialApp` / `MaterialApp.router`) only register `material_ui`'s
/// `MaterialLocalizations`, leaving SDK `package:flutter/material.dart`
/// widgets (`TextField`, `Tooltip`, `IconButton`, etc.) without
/// [MaterialLocalizations]. Host apps using [CupertinoApp] or [WidgetsApp]
/// have the same gap.
///
/// - If both [MaterialLocalizations] and [CupertinoLocalizations] are already
///   present in [context], returns [child] untouched.
/// - If an ancestor [Localizations] widget exists, wraps [child] with
///   [Localizations.override] providing only the missing delegates (supporting
///   any active host locale).
/// - If no ancestor [Localizations] widget exists, wraps [child] with a
///   standalone [Localizations] providing [DefaultWidgetsLocalizations],
///   [DefaultMaterialLocalizations], and [DefaultCupertinoLocalizations].
Widget ensureInspectorLocalizations(BuildContext context, Widget child) {
  final hasMaterial =
      Localizations.of<MaterialLocalizations>(context, MaterialLocalizations) !=
          null;
  final hasCupertino = Localizations.of<CupertinoLocalizations>(
        context,
        CupertinoLocalizations,
      ) !=
      null;

  if (hasMaterial && hasCupertino) {
    return child;
  }

  final hasAncestorLocalizations = Localizations.maybeLocaleOf(context) != null;

  if (hasAncestorLocalizations) {
    final missingDelegates = <LocalizationsDelegate<dynamic>>[
      if (!hasMaterial) _fallbackMaterialLocalizationsDelegate,
      if (!hasCupertino) _fallbackCupertinoLocalizationsDelegate,
    ];
    return Localizations.override(
      context: context,
      delegates: missingDelegates,
      child: child,
    );
  }

  return Localizations(
    locale: const Locale('en'),
    delegates: const <LocalizationsDelegate<dynamic>>[
      DefaultWidgetsLocalizations.delegate,
      _fallbackMaterialLocalizationsDelegate,
      _fallbackCupertinoLocalizationsDelegate,
    ],
    child: child,
  );
}

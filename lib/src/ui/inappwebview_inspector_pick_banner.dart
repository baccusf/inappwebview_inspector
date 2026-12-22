// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../utils/inappwebview_inspector_localizations.dart';
import 'inappwebview_inspector_pointer_barrier.dart';
import 'inappwebview_inspector_theme.dart';

/// Compact floating top banner shown while interactive HTML element pick mode
/// is active so the full WebView remains unobstructed for touch/drag selection.
class InAppWebViewInspectorPickBanner extends StatelessWidget {
  final VoidCallback onCancel;
  final InAppWebViewInspectorLocalizations localizations;
  final InAppWebViewInspectorTheme theme;
  final InAppWebViewInspectorOverlayWrapper? overlayWrapper;

  const InAppWebViewInspectorPickBanner({
    super.key,
    required this.onCancel,
    this.localizations = InAppWebViewInspectorLocalizations.english,
    this.theme = InAppWebViewInspectorTheme.dark,
    this.overlayWrapper,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: 8,
          left: 12,
          right: 12,
          child: InAppWebViewInspectorPointerBarrier(
            overlayWrapper: overlayWrapper,
            child: Material(
              color: Colors.transparent,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {},
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: theme.surfaceElevated.withValues(alpha: 0.96),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: theme.accent.withValues(alpha: 0.75),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.30),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: theme.accentSoft,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          Icons.ads_click,
                          size: 14,
                          color: theme.accent,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          localizations.pickElementBannerText,
                          style: TextStyle(
                            color: theme.textPrimary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: onCancel,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: theme.errorColor.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: theme.errorColor.withValues(alpha: 0.5),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            localizations.cancel,
                            style: TextStyle(
                              color: theme.errorColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

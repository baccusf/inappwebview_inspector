import 'dart:async';
import 'package:flutter/widgets.dart';
import 'inappwebview_inspector_floating_button.dart';
import 'inappwebview_inspector_localization_wrapper.dart';
import 'inappwebview_inspector_pointer_barrier.dart';
import 'inappwebview_inspector_theme.dart';
import 'inappwebview_inspector_widget.dart';
import '../core/inappwebview_inspector_interface.dart';

/// Overlay manager for automatic UI injection in development mode
class InAppWebViewInspectorOverlayManager {
  static const Key _overlayManagedKey =
      ValueKey<String>('__inappwebview_inspector_overlay_managed__');

  static OverlayEntry? _overlayEntry;
  static OverlayEntry? _floatingButtonEntry;
  static BuildContext? _discoveredContext;
  static Timer? _contextSearchTimer;
  static Timer? _floatingButtonSearchTimer;
  static bool _initialized = false;
  static bool _setupGuidanceShown = false;
  static int _manualWidgetCount = 0;

  /// Returns true if [key] belongs to an overlay-managed inspector widget.
  static bool isOverlayManagedKey(Key? key) => key == _overlayManagedKey;

  /// Returns true when at least one manually placed widget is mounted.
  static bool get hasManualWidget => _manualWidgetCount > 0;

  /// Registers a manually placed [InAppWebViewInspectorWidget].
  ///
  /// If an auto-injected overlay is currently visible, it is removed to
  /// prevent duplicate inspector views from appearing simultaneously.
  static void registerManualWidget() {
    _manualWidgetCount++;
    _contextSearchTimer?.cancel();
    _contextSearchTimer = null;
    if (_overlayEntry != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_manualWidgetCount > 0) {
          hideInspector();
        }
      });
    }
  }

  /// Unregisters a manually placed [InAppWebViewInspectorWidget].
  static void unregisterManualWidget() {
    if (_manualWidgetCount > 0) {
      _manualWidgetCount--;
    }
  }

  /// Show inspector with automatic context discovery
  static void showInspector({
    InAppWebViewInspectorInterface? inspector,
    InAppWebViewInspectorConfig? config,
  }) {
    // Skip auto-injection if a manual widget is mounted or overlay already exists
    if (_manualWidgetCount > 0 || _overlayEntry != null) {
      return;
    }

    if (!_initialized) {
      _autoInitialize(inspector: inspector, config: config);
    } else {
      _createOverlayIfContextAvailable(inspector: inspector, config: config);
    }
  }

  /// Safely removes and disposes an [OverlayEntry], even if the host [Overlay]
  /// has already been unmounted.
  static void _removeAndDisposeEntry(OverlayEntry entry) {
    try {
      entry.remove();
    } catch (_) {
      // Entry was never inserted into an Overlay
    }
    try {
      entry.dispose();
    } catch (_) {
      // Entry was already disposed
    }
  }

  /// Hide inspector overlay
  static void hideInspector() {
    _contextSearchTimer?.cancel();
    _contextSearchTimer = null;

    final entry = _overlayEntry;
    _overlayEntry = null;
    if (entry != null) {
      _removeAndDisposeEntry(entry);
    }
  }

  /// Check if inspector is currently visible
  static bool get isVisible => _overlayEntry != null;

  /// Check if floating debug button overlay is currently visible
  static bool get isFloatingButtonVisible => _floatingButtonEntry != null;

  /// Show a draggable, edge-snapping floating debug button overlay.
  static void showFloatingButton({
    InAppWebViewInspectorInterface? inspector,
    InAppWebViewInspectorTheme? theme,
    VoidCallback? onPressed,
    Alignment initialAlignment = Alignment.bottomRight,
    InAppWebViewInspectorOverlayWrapper? overlayWrapper,
  }) {
    if (_floatingButtonEntry != null) {
      return;
    }

    final context = _discoveredContext != null && _discoveredContext!.mounted
        ? _discoveredContext
        : _discoverActiveContext();

    if (context != null) {
      _discoveredContext = context;
      _insertFloatingButtonOverlay(
        context,
        inspector: inspector,
        theme: theme,
        onPressed: onPressed,
        initialAlignment: initialAlignment,
        overlayWrapper: overlayWrapper,
      );
      return;
    }

    _floatingButtonSearchTimer?.cancel();
    var attempts = 0;
    const maxAttempts = 50;
    _floatingButtonSearchTimer =
        Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (_floatingButtonEntry != null) {
        timer.cancel();
        if (identical(_floatingButtonSearchTimer, timer)) {
          _floatingButtonSearchTimer = null;
        }
        return;
      }

      attempts++;
      final discovered = _discoverActiveContext();
      if (discovered != null) {
        _discoveredContext = discovered;
        timer.cancel();
        if (identical(_floatingButtonSearchTimer, timer)) {
          _floatingButtonSearchTimer = null;
        }
        _insertFloatingButtonOverlay(
          discovered,
          inspector: inspector,
          theme: theme,
          onPressed: onPressed,
          initialAlignment: initialAlignment,
          overlayWrapper: overlayWrapper,
        );
        return;
      }

      if (attempts >= maxAttempts) {
        timer.cancel();
        if (identical(_floatingButtonSearchTimer, timer)) {
          _floatingButtonSearchTimer = null;
        }
      }
    });
  }

  /// Hide the floating debug button overlay.
  static void hideFloatingButton() {
    _floatingButtonSearchTimer?.cancel();
    _floatingButtonSearchTimer = null;

    final entry = _floatingButtonEntry;
    _floatingButtonEntry = null;
    if (entry != null) {
      _removeAndDisposeEntry(entry);
    }
  }

  static void _insertFloatingButtonOverlay(
    BuildContext context, {
    InAppWebViewInspectorInterface? inspector,
    InAppWebViewInspectorTheme? theme,
    VoidCallback? onPressed,
    Alignment initialAlignment = Alignment.bottomRight,
    InAppWebViewInspectorOverlayWrapper? overlayWrapper,
  }) {
    if (_floatingButtonEntry != null || !context.mounted) {
      return;
    }
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) {
      return;
    }

    OverlayEntry? entry;
    try {
      entry = OverlayEntry(
        builder: (context) => InAppWebViewInspectorFloatingButton(
          inspector: inspector,
          theme: theme,
          onPressed: onPressed,
          initialAlignment: initialAlignment,
          overlayWrapper: overlayWrapper,
        ),
      );
      _floatingButtonEntry = entry;
      overlay.insert(entry);
    } catch (_) {
      if (identical(_floatingButtonEntry, entry)) {
        _floatingButtonEntry = null;
      }
      if (entry != null) {
        _removeAndDisposeEntry(entry);
      }
    }
  }

  /// Initialize automatic context discovery system
  static void _autoInitialize({
    InAppWebViewInspectorInterface? inspector,
    InAppWebViewInspectorConfig? config,
  }) {
    if (_initialized) {
      return;
    }
    _initialized = true;

    // Try immediate context discovery
    final context = _discoverActiveContext();
    if (context != null) {
      _discoveredContext = context;
      _createOverlay(context, inspector: inspector, config: config);
      return;
    }

    // Start periodic context search
    _startContextSearch(inspector: inspector, config: config);
  }

  /// Start periodic context search with retry mechanism
  static void _startContextSearch({
    InAppWebViewInspectorInterface? inspector,
    InAppWebViewInspectorConfig? config,
  }) {
    // Cancel any existing timer to prevent concurrent searches inserting duplicates
    _contextSearchTimer?.cancel();
    _contextSearchTimer = null;

    if (_overlayEntry != null || _manualWidgetCount > 0) {
      return;
    }

    var attempts = 0;
    const maxAttempts = 50; // 5 seconds with 100ms intervals

    _contextSearchTimer =
        Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (_overlayEntry != null || _manualWidgetCount > 0) {
        timer.cancel();
        if (identical(_contextSearchTimer, timer)) {
          _contextSearchTimer = null;
        }
        return;
      }

      attempts++;

      final context = _discoverActiveContext();
      if (context != null) {
        _discoveredContext = context;
        timer.cancel();
        if (identical(_contextSearchTimer, timer)) {
          _contextSearchTimer = null;
        }
        _createOverlay(context, inspector: inspector, config: config);
        return;
      }

      // After max attempts, show guidance and stop searching
      if (attempts >= maxAttempts) {
        timer.cancel();
        if (identical(_contextSearchTimer, timer)) {
          _contextSearchTimer = null;
        }
        _showSetupGuidance();
      }
    });
  }

  /// Register NavigatorKey for optimal context access
  static GlobalKey<NavigatorState>? _navigatorKey;

  static void registerNavigatorKey(GlobalKey<NavigatorState> navigatorKey) {
    _navigatorKey = navigatorKey;
  }

  /// Discover active BuildContext automatically
  static BuildContext? _discoverActiveContext() {
    try {
      // Method 0: Try NavigatorKey first (most reliable if provided)
      final navContext = _navigatorKey?.currentContext;
      if (navContext != null &&
          navContext.mounted &&
          Overlay.maybeOf(navContext, rootOverlay: true) != null) {
        return navContext;
      }

      // Method 1: Try to get context from focus system
      final binding = WidgetsBinding.instance;
      final focusManager = binding.focusManager;
      final primaryFocusContext = focusManager.primaryFocus?.context;
      if (primaryFocusContext != null &&
          primaryFocusContext.mounted &&
          Overlay.maybeOf(primaryFocusContext, rootOverlay: true) != null) {
        return primaryFocusContext;
      }

      // Method 2: Try root focus scope context
      final rootScopeContext = focusManager.rootScope.context;
      if (rootScopeContext != null &&
          rootScopeContext.mounted &&
          Overlay.maybeOf(rootScopeContext, rootOverlay: true) != null) {
        return rootScopeContext;
      }
    } catch (_) {
      // Context discovery failed, will retry
    }

    return null;
  }

  /// Create overlay entry with the discovered context
  static void _createOverlay(
    BuildContext context, {
    InAppWebViewInspectorInterface? inspector,
    InAppWebViewInspectorConfig? config,
  }) {
    // Guard against duplicate insertion
    if (_overlayEntry != null || _manualWidgetCount > 0) {
      return;
    }

    if (!context.mounted) {
      _discoveredContext = null;
      _startContextSearch(inspector: inspector, config: config);
      return;
    }

    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) {
      _discoveredContext = null;
      _startContextSearch(inspector: inspector, config: config);
      return;
    }

    OverlayEntry? entry;
    try {
      entry = OverlayEntry(
        builder: (context) {
          if (_manualWidgetCount > 0) {
            return const SizedBox.shrink();
          }
          return ensureInspectorLocalizations(
            context,
            InAppWebViewInspectorWidget(
              key: _overlayManagedKey,
              inspector: inspector,
              config: config,
            ),
          );
        },
      );

      _overlayEntry = entry;
      overlay.insert(entry);

      final effectiveConfig =
          config ?? InAppWebViewInspectorConfig.defaultConfig;
      if (effectiveConfig.debugMode) {
        debugPrint(
            'InAppWebViewInspector: Auto-setup successful! Inspector is now available.');
      }
    } catch (e) {
      // Failed to create overlay, clean up and show guidance
      debugPrint('InAppWebViewInspector: Failed to create overlay: $e');
      if (identical(_overlayEntry, entry)) {
        _overlayEntry = null;
      }
      if (entry != null) {
        _removeAndDisposeEntry(entry);
      }
      _discoveredContext = null;
      _showSetupGuidance();
    }
  }

  /// Create overlay if context is available, otherwise start discovery
  static void _createOverlayIfContextAvailable({
    InAppWebViewInspectorInterface? inspector,
    InAppWebViewInspectorConfig? config,
  }) {
    if (_discoveredContext != null && _discoveredContext!.mounted) {
      _createOverlay(_discoveredContext!, inspector: inspector, config: config);
      return;
    }

    _discoveredContext = null;
    final context = _discoverActiveContext();
    if (context != null) {
      _discoveredContext = context;
      _createOverlay(context, inspector: inspector, config: config);
    } else {
      _startContextSearch(inspector: inspector, config: config);
    }
  }

  /// Show setup guidance for developers
  static void _showSetupGuidance() {
    if (_setupGuidanceShown) {
      return;
    }
    _setupGuidanceShown = true;

    debugPrint('''
InAppWebViewInspector: Auto-setup needs help!

For optimal experience, add this line to your MaterialApp:
  navigatorKey: InAppWebViewInspector.navigatorKey,

Example:
MaterialApp(
  navigatorKey: InAppWebViewInspector.navigatorKey,
  home: MyHomePage(),
)
    ''');
  }

  /// Reset initialization state (useful for hot reload)
  static void reset() {
    _initialized = false;
    _setupGuidanceShown = false;
    _discoveredContext = null;
    hideInspector();
    hideFloatingButton();
  }

  /// Dispose all resources
  static void dispose() {
    hideInspector();
    reset();
  }
}

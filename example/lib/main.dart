import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:inappwebview_inspector/inappwebview_inspector.dart';
import 'demos/advanced_demos_page.dart';
import 'demos/console_logging_demo_page.dart';
import 'demos/multiple_webviews_demo_page.dart';
import 'demos/single_webview_demo_page.dart';

void main() {
  // Simple initialization - show() will always auto-inject UI
  if (kDebugMode) {
    InAppWebViewInspector.initializeDevelopment(
      enableScriptHistory: true,
      maxScriptHistoryCount: 25,
      localizations: InAppWebViewInspectorLocalizations.fromPlatformLocale(),
    );
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WebView Inspector Demo',
      navigatorKey: InAppWebViewInspector.navigatorKey,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: const DemoHomePage(),
    );
  }
}

class DemoHomePage extends StatefulWidget {
  const DemoHomePage({super.key});

  @override
  State<DemoHomePage> createState() => _DemoHomePageState();
}

class _DemoHomePageState extends State<DemoHomePage> {
  String _themeMode = 'dark';
  String _languageCode = 'auto';

  InAppWebViewInspectorTheme _resolveTheme(BuildContext context) {
    switch (_themeMode) {
      case 'light':
        return InAppWebViewInspectorTheme.light;
      case 'system':
        return InAppWebViewInspectorTheme.of(context);
      case 'dark':
      default:
        return InAppWebViewInspectorTheme.dark;
    }
  }

  InAppWebViewInspectorLocalizations _resolveLocalizations() {
    if (_languageCode == 'auto') {
      return InAppWebViewInspectorLocalizations.fromPlatformLocale();
    }
    return InAppWebViewInspectorLocalizations.getByLanguageCode(_languageCode);
  }

  void _applyInspectorConfig(String themeMode, String languageCode) {
    setState(() {
      _themeMode = themeMode;
      _languageCode = languageCode;
    });
    if (!InAppWebViewInspector.isInitialized) return;

    final wasVisible = InAppWebViewInspector.isVisible;
    final wasFloatingVisible = InAppWebViewInspector.isFloatingButtonVisible;
    final existingLogs = InAppWebViewInspector.instance.consoleLogs;
    final existingNetLogs = InAppWebViewInspector.instance.networkLogs;
    final existingWebViews = Map<String, InAppWebViewInspectorInstance>.from(
      InAppWebViewInspector.instance.webViews,
    );
    final activeId = InAppWebViewInspector.instance.activeWebViewId;
    final wasAutoStart = InAppWebViewInspector.isNetworkAutoStartEnabled;
    final monitoredIds = <String>{
      for (final id in existingWebViews.keys)
        if (InAppWebViewInspector.instance.isNetworkMonitoringEnabledFor(id))
          id,
    };
    final theme = _resolveTheme(context);

    if (wasFloatingVisible) {
      InAppWebViewInspector.hideFloatingButton();
    }

    InAppWebViewInspector.initializeDevelopment(
      enableScriptHistory: true,
      maxScriptHistoryCount: 25,
      enableNetworkMonitoring: wasAutoStart,
      localizations: _resolveLocalizations(),
      theme: theme,
    );

    for (final entry in existingWebViews.entries) {
      entry.value.controller.registerInspector(
        id: entry.key,
        url: entry.value.url,
        enableNetworkMonitoring: monitoredIds.contains(entry.key),
      );
    }
    if (activeId.isNotEmpty && existingWebViews.containsKey(activeId)) {
      InAppWebViewInspector.instance.setActiveWebView(activeId);
    }
    if (existingLogs.isNotEmpty) {
      InAppWebViewInspector.addCustomConsoleLogs(
        existingLogs.reversed.toList(),
      );
    }
    for (final netLog in existingNetLogs.reversed) {
      InAppWebViewInspector.instance.addNetworkLog(netLog);
    }
    if (wasVisible) {
      InAppWebViewInspector.show();
    }
    if (wasFloatingVisible) {
      InAppWebViewInspector.showFloatingButton(theme: theme);
    }
  }

  void _push(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  bool _ensureInspectorReady() {
    if (InAppWebViewInspector.isInitialized) {
      return true;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Inspector is disabled in non-debug builds unless explicitly initialized.',
        ),
        duration: Duration(seconds: 2),
      ),
    );
    return false;
  }

  void _showAboutDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('WebView Inspector Demo'),
        content: const SingleChildScrollView(
          child: Text(
            'Explore each DevTools feature independently:\n\n'
            '• Single & Multiple WebViews\n'
            '• Real-time Console Logging & JSON Tree (>10KB lazy parse)\n'
            '• JavaScript Execution & Script History\n'
            '• 0ms & Opt-in Network Monitor (fetch/XHR, Stop, Auto-start, cURL)\n'
            '• Storage & Native CookieManager (HttpOnly / Secure badges)\n'
            '• Dark / Light / System Themes, 8 Languages, BottomSheet & Triggers\n'
            '• 500-log Batch Performance Testing',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.info_outline),
          tooltip: 'About This Demo',
          onPressed: _showAboutDialog,
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (_ensureInspectorReady()) {
                InAppWebViewInspector.toggle();
              }
            },
            child: const Text('Inspector'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          Text(
            'WebView Inspector\nDemo',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  height: 1.15,
                ),
          ),
          const SizedBox(height: 16),
          _buildSection(
            context,
            title: 'BASIC DEMOS',
            items: [
              _DemoMenuItem(
                icon: Icons.web,
                title: 'Single WebView',
                subtitle: 'Basic inspector setup, 0ms hook & 5x tap trigger',
                onTap: () => _push(const SingleWebViewDemoPage()),
              ),
              _DemoMenuItem(
                icon: Icons.tab,
                title: 'Multiple WebViews',
                subtitle: '4-tab interface with active WebView switcher',
                onTap: () => _push(const MultipleWebViewsDemoPage()),
              ),
              _DemoMenuItem(
                icon: Icons.terminal,
                title: 'Console Logging',
                subtitle: 'Real-time log, info, warn, error, debug & JSON',
                onTap: () => _push(const ConsoleLoggingDemoPage()),
              ),
              _DemoMenuItem(
                icon: Icons.code,
                title: 'JavaScript Execution',
                subtitle: 'Execute custom scripts & inspect DOM results',
                onTap: () => _push(const ScriptExecutionDemoPage()),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSection(
            context,
            title: 'ADVANCED FEATURES',
            items: [
              _DemoMenuItem(
                icon: Icons.http,
                title: 'Network & Storage Lab',
                subtitle: 'fetch/XHR capture, localStorage & HttpOnly cookies',
                onTap: () => _push(const NetworkStorageLabPage()),
              ),
              _DemoMenuItem(
                icon: Icons.palette_outlined,
                title: 'Theme, Language & Triggers',
                subtitle: 'Dark/Light/System, 8 languages, sheet & 5x tap',
                onTap: () => _push(
                  ThemeLanguageTriggersPage(
                    selectedThemeMode: _themeMode,
                    selectedLanguageCode: _languageCode,
                    onApplyConfig: _applyInspectorConfig,
                  ),
                ),
              ),
              _DemoMenuItem(
                icon: Icons.account_tree_outlined,
                title: 'Error & JSON Tree',
                subtitle: 'JSON Tree, >10KB lazy parse & DOM diagnostics',
                onTap: () => _push(const ErrorJsonTreeDemoPage()),
              ),
              _DemoMenuItem(
                icon: Icons.speed,
                title: 'Performance Testing',
                subtitle: '500-log batch ingestion & scroll benchmark',
                onTap: () => _push(const PerformanceTestingDemoPage()),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSection(
            context,
            title: 'INSPECTOR CONTROLS',
            items: [
              _DemoMenuItem(
                icon: Icons.visibility_outlined,
                title: 'Show Inspector',
                subtitle: 'Display the floating inspector overlay',
                showChevron: false,
                onTap: () {
                  if (_ensureInspectorReady()) {
                    InAppWebViewInspector.show();
                  }
                },
              ),
              _DemoMenuItem(
                icon: Icons.visibility_off_outlined,
                title: 'Hide Inspector',
                subtitle: 'Hide the floating inspector overlay',
                showChevron: false,
                onTap: () {
                  if (_ensureInspectorReady()) {
                    InAppWebViewInspector.hide();
                  }
                },
              ),
              _DemoMenuItem(
                icon: Icons.view_agenda_outlined,
                title: 'Open Embedded BottomSheet',
                subtitle: 'Present InAppWebViewInspectorPanel in a modal sheet',
                showChevron: false,
                onTap: () {
                  if (_ensureInspectorReady()) {
                    InAppWebViewInspector.showBottomSheet(
                      context,
                      theme: _resolveTheme(context),
                    );
                  }
                },
              ),
              _DemoMenuItem(
                icon: Icons.bug_report_outlined,
                title: 'Toggle Floating Button',
                subtitle: 'Show or hide draggable edge-snapping trigger button',
                showChevron: false,
                onTap: () {
                  if (!_ensureInspectorReady()) return;
                  if (InAppWebViewInspector.isFloatingButtonVisible) {
                    InAppWebViewInspector.hideFloatingButton();
                  } else {
                    InAppWebViewInspector.showFloatingButton(
                      theme: _resolveTheme(context),
                    );
                  }
                },
              ),
              _DemoMenuItem(
                icon: Icons.delete_sweep_outlined,
                title: 'Clear Console & Network Logs',
                subtitle: 'Reset all captured console and network entries',
                showChevron: false,
                iconColor: colorScheme.error,
                onTap: () {
                  if (!_ensureInspectorReady()) return;
                  InAppWebViewInspector.instance.clearConsoleLogs();
                  InAppWebViewInspector.clearNetworkLogs();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<_DemoMenuItem> items,
  }) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 12, bottom: 6),
          child: Text(
            title,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
            ),
          ),
        ),
        Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                ListTile(
                  leading: Icon(
                    items[i].icon,
                    color: items[i].iconColor ?? theme.colorScheme.primary,
                    size: 22,
                  ),
                  title: Text(
                    items[i].title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  subtitle: Text(
                    items[i].subtitle,
                    style: const TextStyle(fontSize: 12.5),
                  ),
                  trailing: items[i].showChevron
                      ? const Icon(Icons.chevron_right, size: 20)
                      : null,
                  onTap: items[i].onTap,
                ),
                if (i < items.length - 1) const Divider(height: 1, indent: 56),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _DemoMenuItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool showChevron;
  final Color? iconColor;

  const _DemoMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.showChevron = true,
    this.iconColor,
  });
}

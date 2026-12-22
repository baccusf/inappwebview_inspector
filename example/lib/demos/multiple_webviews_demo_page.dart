import 'dart:collection';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:inappwebview_inspector/inappwebview_inspector.dart';

/// Demonstrates managing multiple simultaneous WebViews in tabs and switching
/// active inspection targets in the inspector dropdown.
class MultipleWebViewsDemoPage extends StatefulWidget {
  const MultipleWebViewsDemoPage({super.key});

  @override
  State<MultipleWebViewsDemoPage> createState() =>
      _MultipleWebViewsDemoPageState();
}

class _MultipleWebViewsDemoPageState extends State<MultipleWebViewsDemoPage> {
  static const List<({String id, String title, String url})> _tabs = [
    (id: 'tab_flutter', title: 'Flutter', url: 'https://flutter.dev'),
    (id: 'tab_pub', title: 'pub.dev', url: 'https://pub.dev'),
    (id: 'tab_github', title: 'GitHub', url: 'https://github.com'),
    (id: 'tab_mdn', title: 'MDN', url: 'https://developer.mozilla.org'),
  ];

  final Map<String, InAppWebViewController> _controllers = {};
  int _selectedIndex = 0;

  ({String id, String title, String url}) get _activeTab =>
      _tabs[_selectedIndex];

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.unregisterInspector();
    }
    super.dispose();
  }

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
    if (InAppWebViewInspector.isInitialized) {
      InAppWebViewInspector.instance.setActiveWebView(_tabs[index].id);
    }
  }

  void _logFromActiveTab() {
    final controller = _controllers[_activeTab.id];
    controller?.evaluateJavascript(
      source:
          'console.log("Hello from ${_activeTab.title} (" + window.location.href + ")");',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Multiple WebViews'),
        actions: [
          TextButton(
            onPressed: InAppWebViewInspector.toggle,
            child: const Text('Inspector'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: SegmentedButton<int>(
              showSelectedIcon: false,
              segments: List.generate(
                _tabs.length,
                (i) => ButtonSegment<int>(
                  value: i,
                  label: Text(
                    _tabs[i].title,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
              selected: <int>{_selectedIndex},
              onSelectionChanged: (selection) => _selectTab(selection.first),
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: _tabs.map((tab) {
                return InAppWebView(
                  key: ValueKey<String>(tab.id),
                  initialUrlRequest: URLRequest(url: WebUri(tab.url)),
                  initialUserScripts: UnmodifiableListView<UserScript>([
                    InAppWebViewInspector.createNetworkUserScript(),
                  ]),
                  onWebViewCreated: (controller) {
                    _controllers[tab.id] = controller;
                    controller.registerInspector(id: tab.id, url: tab.url);
                  },
                  onLoadStop: InAppWebViewInspector.handleLoadStop,
                  onUpdateVisitedHistory:
                      InAppWebViewInspector.handleUpdateVisitedHistory,
                  onConsoleMessage: InAppWebViewInspector.handleConsoleMessage,
                  initialSettings: InAppWebViewSettings(
                    isInspectable: true,
                    javaScriptEnabled: true,
                    domStorageEnabled: true,
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 18),
              onPressed: () => _controllers[_activeTab.id]?.goBack(),
            ),
            IconButton(
              icon: const Icon(Icons.arrow_forward_ios, size: 18),
              onPressed: () => _controllers[_activeTab.id]?.goForward(),
            ),
            IconButton(
              icon: const Icon(Icons.refresh, size: 20),
              onPressed: () => _controllers[_activeTab.id]?.reload(),
            ),
            TextButton.icon(
              onPressed: _logFromActiveTab,
              icon: const Icon(Icons.chat_bubble_outline, size: 16),
              label: const Text('Emit Log'),
            ),
          ],
        ),
      ),
    );
  }
}

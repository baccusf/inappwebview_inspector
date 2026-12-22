import 'dart:collection';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:inappwebview_inspector/inappwebview_inspector.dart';

/// Demonstrates basic single-WebView setup with 0ms pre-armed network script,
/// 5-tap title gesture trigger, BottomSheet, Floating button, and navigation
/// toolbar.
class SingleWebViewDemoPage extends StatefulWidget {
  const SingleWebViewDemoPage({super.key});

  @override
  State<SingleWebViewDemoPage> createState() => _SingleWebViewDemoPageState();
}

class _SingleWebViewDemoPageState extends State<SingleWebViewDemoPage> {
  static const String _webViewId = 'demo_webview';
  static const List<String> _testUrls = [
    'https://flutter.dev',
    'https://pub.dev',
    'https://github.com',
    'https://developer.mozilla.org',
  ];

  InAppWebViewController? _controller;
  String _currentUrl = _testUrls.first;

  @override
  void dispose() {
    _controller?.unregisterInspector();
    super.dispose();
  }

  Future<void> _pickUrl() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text(
                'Select Demo URL',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            ..._testUrls.map(
              (url) => ListTile(
                leading: Icon(
                  url == _currentUrl ? Icons.check_circle : Icons.public,
                ),
                title: Text(url),
                onTap: () => Navigator.of(sheetContext).pop(url),
              ),
            ),
          ],
        ),
      ),
    );

    if (selected != null && mounted) {
      setState(() => _currentUrl = selected);
      await _controller?.loadUrl(urlRequest: URLRequest(url: WebUri(selected)));
    }
  }

  void _toggleFloatingButton() {
    if (!InAppWebViewInspector.isInitialized) return;
    if (InAppWebViewInspector.isFloatingButtonVisible) {
      InAppWebViewInspector.hideFloatingButton();
    } else {
      InAppWebViewInspector.showFloatingButton();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const InAppWebViewInspectorGestureTrigger(
          tapCount: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Single WebView', style: TextStyle(fontSize: 16)),
              Text(
                'Tap 5x here to toggle inspector',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.normal),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.view_agenda_outlined),
            tooltip: 'Open BottomSheet Panel',
            onPressed: () => InAppWebViewInspector.showBottomSheet(context),
          ),
          IconButton(
            icon: const Icon(Icons.bug_report),
            tooltip: 'Toggle Floating Button',
            onPressed: _toggleFloatingButton,
          ),
        ],
      ),
      body: InAppWebView(
        initialUrlRequest: URLRequest(url: WebUri(_currentUrl)),
        initialUserScripts: UnmodifiableListView<UserScript>([
          InAppWebViewInspector.createNetworkUserScript(),
        ]),
        onWebViewCreated: (controller) {
          _controller = controller;
          controller.registerInspector(
            id: _webViewId,
            url: _currentUrl,
            enableNetworkMonitoring: true,
          );
        },
        onLoadStop: (controller, url) {
          controller.updateInspectorUrl(url);
          if (url != null && mounted) {
            setState(() => _currentUrl = url.toString());
          }
        },
        onUpdateVisitedHistory:
            InAppWebViewInspector.handleUpdateVisitedHistory,
        onConsoleMessage: InAppWebViewInspector.handleConsoleMessage,
        initialSettings: InAppWebViewSettings(
          isInspectable: true,
          javaScriptEnabled: true,
          domStorageEnabled: true,
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 18),
              tooltip: 'Back',
              onPressed: () => _controller?.goBack(),
            ),
            IconButton(
              icon: const Icon(Icons.arrow_forward_ios, size: 18),
              tooltip: 'Forward',
              onPressed: () => _controller?.goForward(),
            ),
            IconButton(
              icon: const Icon(Icons.refresh, size: 20),
              tooltip: 'Refresh',
              onPressed: () => _controller?.reload(),
            ),
            TextButton.icon(
              onPressed: _pickUrl,
              icon: const Icon(Icons.public, size: 16),
              label: const Text('URLs'),
            ),
            FilledButton.tonal(
              onPressed: InAppWebViewInspector.toggle,
              child: const Text('Inspector'),
            ),
          ],
        ),
      ),
    );
  }
}

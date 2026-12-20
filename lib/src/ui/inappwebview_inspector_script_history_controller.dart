import 'package:flutter/foundation.dart';
import '../services/inappwebview_inspector_script_history_manager.dart';
import '../services/inappwebview_inspector_script_history.dart';

// Script history state controller
class InAppWebViewInspectorScriptHistoryController with ChangeNotifier {
  final InAppWebViewInspectorScriptHistoryManager _historyManager;
  List<InAppWebViewInspectorScriptHistory> _history = [];

  InAppWebViewInspectorScriptHistoryController(this._historyManager) {
    _loadHistory();
  }

  List<InAppWebViewInspectorScriptHistory> get history => _history;

  void _loadHistory() {
    _history = _historyManager.history;
    notifyListeners();
  }

  void addScript(String script) {
    if (script.trim().isEmpty) {
      return;
    }

    _historyManager.addScript(script.trim());
    _loadHistory(); // Refresh history
  }

  void clearHistory() {
    _historyManager.clearHistory();
    _loadHistory(); // Reload default scripts
  }

  void clearAllHistory() {
    _historyManager.clearAllHistory();
    _loadHistory();
  }

  void resetToDefaults() {
    _historyManager.resetToDefaults();
    _loadHistory();
  }
}

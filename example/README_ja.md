# InAppWebView Inspector サンプルアプリ

`inappwebview_inspector` の全 DevTools 機能を試せる Flutter デモアプリです。

## 主なデモ機能

- **4タブ DevTools オーバーレイ & ボトムシート**: Console、Network、Storage & Cookies（ネイティブ `HttpOnly` / `Secure` クッキーバッジ対応）、Navigation & Page Info。
- **多彩な起動トリガー**: ツールバーボタン、タイトル5回タップジェスチャー（`InAppWebViewInspectorGestureTrigger`）、ドラッグ可能なフローティングボタン、`InAppWebViewInspectorPanel.showBottomSheet`。
- **0ms 初期キャプチャ & ネットワーク監視**: `InAppWebViewInspector.createNetworkUserScript()`、実際の `fetch`/`XHR` 発火ボタン、Stop/Resume、実行時 Auto-start、cURL コピー。
- **複数 WebView 切り替え**: `2nd WebView` チップで2つ目の WebView を有効化し、インスペクターのドロップダウン切り替えを確認できます。
- **テーマ & 8言語切り替え**: Dark / Light / System テーマの切り替えと、8言語プリセット + システム自動検出（`fromPlatformLocale()`）。
- **パフォーマンス & JSON ツリー検証**: 構造化 JSON、10KB 超の大容量 JSON（遅延 `Parse JSON`）、ストレージ/クッキー投入、500件一括ログストレステスト。

## 実行方法

```bash
cd example
flutter pub get
flutter run
```

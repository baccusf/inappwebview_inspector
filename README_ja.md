# InAppWebView Inspector 🔍

[![pub package](https://img.shields.io/pub/v/inappwebview_inspector.svg)](https://pub.dev/packages/inappwebview_inspector)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

`flutter_inappwebview`のための強力なWebViewデバッグ・検査ツールです。リアルタイムコンソールモニタリング、JavaScript実行、スクリプト履歴管理をドラッグ可能なオーバーレイインターフェイスで提供します。

> 🤖 **Claudeと共同開発**: このFlutterライブラリは、Claude AIとの**バイブコーディング（Vibe coding）**手法を用いた協働により開発され、AI支援開発と人間-AI協力プログラミングの力を実証しています。

## 🌍 多言語ドキュメント

- [English](README.md) | [한국어](README_ko.md) | **日本語**

## ✨ 主要機能

### 🧰 **5タブ モダン WebView DevTools スイート** *(v2.0.0)*
- **Console タブ**: リアルタイムログフィルター（`All`, `LOG`, `WARN`, `ERR`, `DBG`, `INFO`, `★ Saved`）、検索、ブックマーク、キャッシュ付き JSON ツリービューア + 10KB 超遅延 `Parse JSON`、一括ログ登録（`addCustomConsoleLogs`）。
- **Elements タブ（対話型 DOM ピッカー & ライブ編集）**: タッチ＆ドラッグによる Chrome 風 Box Model ハイライト（CSP 安全、Open Shadow DOM 対応）、親/兄弟/子ノード移動、属性、Computed Styles フィルター、CSS セレクター/XPath コピー、`window.$0` コンソール連携、ライブ DOM 編集（**非表示/表示**、**削除 + 元に戻す**、**複製**、**テキスト/属性/インラインスタイル編集**、**子 HTML 追加**）。
- **Network タブ（`fetch` / `XHR`）**: オプトイン & 0ms 初期キャプチャ（`InAppWebViewInspector.createNetworkUserScript()`）、WebView 個別 `enableNetworkMonitoring`、ワンタップ Stop/Resume、実行時 Auto-start、`ERR`/`SLOW` フィルター、POSIX **cURL コピー**。
- **Storage & Cookies タブ**: `localStorage`、`sessionStorage`、Cookies の CRUD — ネイティブ `CookieManager` 連携により **`HttpOnly` / `Secure` クッキーのバッジ表示・削除**に対応。
- **Navigation & Page Info タブ**: 戻る/進む/更新、URL バー、ページ診断カード（Title、URL、Ready State、Viewport、DOM Nodes、Load Time、User Agent）。
- **トリガー・リアクティブ設定・テーマ・ボトムシート**: 5回タップトリガー、フローティングボタン、`InAppWebViewInspector.showBottomSheet(context)`、ログ・WebView を保持したまま実行時切り替えできる `setTheme` / `setLocalizations` / `updateConfig`、Dark / Light / System（`InAppWebViewInspectorTheme.of(context)`）テーマ、8言語 + `fromPlatformLocale()`。

### 🚀 **ゼロセットアップ自動UI注入**
- **手動ウィジェット配置不要**: `show()`呼び出し時にInspector UIが自動的にオーバーレイとして注入されます
- **スマートコンテキスト発見**: WidgetsBindingとNavigatorKeyフォールバックによる自動BuildContext発見
- **開発者制御**: ユーザーがデバッグモード初期化を通じて自動注入の有効化を制御します
- **ホットリロード対応**: Flutterのホットリロードとスムーズに動作する堅牢なオーバーレイシステム
- **パフォーマンス最適化**: 即座のコンテキストアクセスのための選択的NavigatorKey統合
- **ゼロ設定**: `toggle()`を呼ぶだけでUIが表示 - Stackウィジェットや手動配置は不要

### 🖥️ **リアルタイムコンソールモニタリング**
- **ライブコンソール出力**: すべてのJavaScriptコンソールメッセージ（`log`、`warn`、`error`、`debug`）をリアルタイムで監視
- **色分けされたメッセージ**: ログレベルに応じた色分けで簡単に識別可能
- **タイムスタンプ表示**: 各メッセージに正確なタイムスタンプ情報を含む
- **マルチライン対応**: 長いメッセージとマルチライン出力を完全サポート
- **クリーンなインターフェース**: 不要なラベルを削除し、ストリームラインされたデバッグ体験

### 🚀 **強化されたJavaScript実行**
- **インタラクティブコンソール**: 知的な結果処理とともにWebViewで直接JavaScriptコードを実行
- **スマートDOMオブジェクト処理**: 
  - `document.querySelector("h1")` → 要素の詳細情報を表示（タグ、id、クラス、テキスト内容）
  - `document.querySelectorAll("p")` → マッチするすべての要素の包括的な情報を一覧表示
  - `document.body.classList` → 自動的に読みやすい配列形式に変換
  - 関数や複雑なオブジェクト → 開発者フレンドリーな形式で表示
- **強化されたエラー処理**: 一般的なDOM操作に対する有用な提案を含む包括的なエラーメッセージ
- **Unicode・Base64サポート**: 複雑なシナリオ用の高度なスクリプトエンコーディングオプション

### 📚 **インテリジェントスクリプト履歴システム**
- **プリロードされたスクリプト**: すぐに使える15個以上の一般的に使用されるJavaScriptスニペット
- **使用頻度ベースの並び替え**: 最も使用されたスクリプトが自動的に上位に表示
- **メモリベースストレージ**: ファイルI/Oなしの高速で軽量な履歴管理
- **スマート提案**: コンテキストに応じたスクリプト推奨
- **使用量追跡**: よく使用するスクリプトを自動的に追跡し、優先度を設定

### 🎯 **マルチWebView管理**
- **マルチWebViewサポート**: 単一アプリケーション内で無制限のWebViewを処理
- **簡単切り替え**: 登録されたWebView間の迅速なドロップダウン切り替え
- **個別監視**: 各WebViewが独自のコンソールと実行コンテキストを維持
- **自動登録**: WebViewインスタンスの登録と管理のためのシンプルなAPI

### 🌍 **包括的な国際化**
- **8言語対応**: 英語、韓国語、日本語、スペイン語、フランス語、ドイツ語、中国語（簡体字）、ポルトガル語
- **自動検出**: システムロケールからの自動言語検出
- **簡単なローカライゼーション**: 言語設定のためのシンプルなAPI
- **一貫したUI**: すべてのインターフェイス要素の適切なローカライゼーション

### 🎨 **高度なユーザーインターフェース**
- **ドラッグ可能オーバーレイ**: スムーズなドラッグインタラクションで画面上のどこにでもインスペクターを移動可能
- **リサイザブルインターフェース**: さまざまな用途に対応するコンパクトモードと最大化モードの切り替え
- **SafeArea対応**: デバイス画面制約とノッチに自動調整
- **スタックベースアーキテクチャ**: オーバーレイ競合のない安定したポップアップシステム
- **クリーンなデザイン**: 生産性のために最適化されたミニマルで開発者中心のインターフェース

## 📦 インストール

`pubspec.yaml`ファイルに以下を追加してください：

```yaml
dependencies:
  inappwebview_inspector: ^2.0.0
  flutter_inappwebview: ^6.1.5
```

その後実行してください：

```bash
$ flutter pub get
```

## 🚀 クイックスタート

### 1. インスペクターの初期化

`main()`関数に以下を追加してください：

```dart
import 'package:flutter/foundation.dart';
import 'package:inappwebview_inspector/inappwebview_inspector.dart';

void main() {
  // ゼロセットアップ初期化 - show()が自動的にUIを注入します
  if (kDebugMode) {
    InAppWebViewInspector.initializeDevelopment(
      enableScriptHistory: true,
      maxScriptHistoryCount: 25,
      localizations: InAppWebViewInspectorLocalizations.japanese, // 必要に応じて変更
      onScriptExecuted: (script, webViewId) {
        print('$webViewIdで実行: $script');
      },
      onConsoleLog: (log) {
        print('コンソール [${log.levelText}]: ${log.message}');
      },
    );
  }
  
  runApp(MyApp());
}
```

### 2. 最適なパフォーマンスのためのNavigatorKey追加（推奨）

```dart
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WebView Inspectorデモ',
      // 最適な自動UI注入パフォーマンスのためのnavigatorKey追加
      navigatorKey: InAppWebViewInspector.navigatorKey,
      home: MyWebViewPage(),
    );
  }
}
```

### 3. シンプルなWebViewセットアップ - ゼロ手動UI配置

**✨ 新機能: ゼロセットアップ自動UI注入** - UIに手動でウィジェットを追加する必要はありません！

```dart
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:inappwebview_inspector/inappwebview_inspector.dart';

class MyWebViewPage extends StatefulWidget {
  @override
  _MyWebViewPageState createState() => _MyWebViewPageState();
}

class _MyWebViewPageState extends State<MyWebViewPage> {
  InAppWebViewController? webViewController;
  final String webViewId = 'main_webview';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('WebView with Inspector'),
        actions: [
          // トグルボタン - UIが自動注入されます！
          IconButton(
            icon: Icon(Icons.bug_report),
            onPressed: InAppWebViewInspector.toggle,
            tooltip: 'インスペクタートグル\n(ゼロセットアップ - UI自動注入！)',
          ),
        ],
      ),
      // ✨ Stackは必要ありません！Inspector UIがオーバーレイとして自動注入されます
      body: Column(
        children: [
          // メインWebView - show()呼び出し時にInspector UIが自動注入されます
          Expanded(
            child: InAppWebView(
              initialUrlRequest: URLRequest(
                url: WebUri('https://flutter.dev'),
              ),
              onWebViewCreated: (controller) {
                webViewController = controller;
                
                // インスペクターにWebViewを登録
                InAppWebViewInspector.registerWebView(
                  webViewId,
                  controller,
                  'https://flutter.dev',
                );
              },
              onLoadStop: (controller, url) {
                // ナビゲーション発生時にインスペクターでURL更新
                if (url != null) {
                  InAppWebViewInspector.updateWebViewUrl(
                    webViewId,
                    url.toString(),
                  );
                }
              },
              onConsoleMessage: (controller, consoleMessage) {
                // コンソールメッセージをインスペクターに転送
                InAppWebViewInspector.addConsoleLog(
                  webViewId,
                  consoleMessage,
                );
              },
              initialSettings: InAppWebViewSettings(
                isInspectable: true, // デバッグ有効化
                javaScriptEnabled: true,
                domStorageEnabled: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    // ページ破棄時のクリーンアップ
    InAppWebViewInspector.unregisterWebView(webViewId);
    super.dispose();
  }
}
```

### 4. ウィジェットラップ不要の Controller Extension と静的 Tear-off

`InAppWebView` を別ウィジェットでラップすることなく、`webViewId` の重複記述なしでシンプルに連携できます：

```dart
InAppWebView(
  initialUrlRequest: URLRequest(url: WebUri('https://flutter.dev')),
  onWebViewCreated: (controller) {
    webViewController = controller;
    // 1回だけ登録（id 省略時は webview_1, webview_2 ... を自動生成）
    controller.registerInspector(id: 'main_webview', url: 'https://flutter.dev');
  },
  // 静的 tear-off をそのまま渡すだけでマルチ WebView も自動ルーティング
  onLoadStop: InAppWebViewInspector.handleLoadStop,
  onUpdateVisitedHistory: InAppWebViewInspector.handleUpdateVisitedHistory,
  onConsoleMessage: InAppWebViewInspector.handleConsoleMessage,
)

// カスタムコールバック内で使う場合:
// controller.updateInspectorUrl(url);
// controller.logInspectorConsole(message);
//
// dispose() で解除する場合:
// webViewController?.unregisterInspector();
```

### 5. インスペクター表示制御

```dart
// インスペクター表示/非表示 - UIが自動的にオーバーレイとして注入されます！
InAppWebViewInspector.show();    // ✨ UIオーバーレイを自動注入
InAppWebViewInspector.hide();    // オーバーレイを削除
InAppWebViewInspector.toggle();  // ✨ 自動注入でトグル

// インスペクター有効/無効
InAppWebViewInspector.enable();
InAppWebViewInspector.disable();

// ステータス確認
bool isVisible = InAppWebViewInspector.isVisible;
bool isEnabled = InAppWebViewInspector.isEnabled;
```

## ⚙️ 設定オプション

### 開発モード（デバッグビルド推奨）

```dart
InAppWebViewInspector.initializeDevelopment(
  enableScriptHistory: true,
  maxScriptHistoryCount: 25,
  maxConsoleLogCount: 500,
  localizations: InAppWebViewInspectorLocalizations.japanese,
  onScriptExecuted: (script, webViewId) {
    print('$webViewIdでスクリプト実行: $script');
  },
  onConsoleLog: (log) {
    print('コンソール [${log.levelText}]: ${log.message}');
  },
);
```

### プロダクションモード（最小限の影響）

```dart
InAppWebViewInspector.initializeProduction(
  maxConsoleLogCount: 50,
  enableAutoResultLogging: false,
  enableScriptHistory: false,
  localizations: InAppWebViewInspectorLocalizations.japanese,
);
```

### テーマ・DevToolsタブ・埋め込みパネル (`InAppWebViewInspectorPanel`)

`InAppWebViewInspectorTheme.dark` / `light`（または `copyWith`）で見た目をカスタマイズでき、`InAppWebViewInspectorPanel` をボトムシート・デバッグ画面・`flutter_inspector_kit` の `customTab` などにそのまま埋め込めます。

フローティングオーバーレイ（`InAppWebViewInspectorWidget`）と埋め込みパネル（`InAppWebViewInspectorPanel`）の両方で4つの DevTools タブを利用できます：
- **Console（コンソール）**: レベルフィルター、キーワード検索、ブックマーク、コピー、スクリプト履歴、JSON Tree ビューアー
- **Network（ネットワーク・オプトイン）**: WebView 内の `fetch` / `XMLHttpRequest` をキャプチャ（`enableNetworkMonitoring: true` またはパネル内の **監視を開始** ボタンで有効化）、メソッド・エラー・遅延（`SLOW`）フィルター、JSON Tree 詳細、ワンクリック **cURL コピー**
- **Storage（ストレージ）**: `localStorage`、`sessionStorage`、`Cookies` の一覧表示・検索・コピー・追加・編集・削除・一括クリア（JSON 値はツリー表示対応）
- **Info（情報）**: 戻る/進む/再読み込み、URL 入力移動、ページ・環境メタ情報（タイトル、URL、読み込み状態、ビューポート/DPR、DOM ノード数、読み込み時間、User Agent）

```dart
// ダーク / ライト / カスタムテーマ + オプトイン・ネットワーク監視
InAppWebViewInspector.initializeDevelopment(
  theme: InAppWebViewInspectorTheme.light, // デフォルト: .dark
  enableNetworkMonitoring: true, // オプトイン（デフォルト: false）
  slowRequestThreshold: const Duration(seconds: 3),
);

// ボトムシートや flutter_inspector_kit の customTab に直接埋め込み
const InAppWebViewInspectorPanel(
  initialTab: InAppWebViewInspectorTab.console, // .network / .storage / .info 指定可能
);
```

### エントリトリガー（WebView ラッパー不要）

`InAppWebView` をラップせずに、さまざまな方法でインスペクターを起動できます：

```dart
// 1. 隠しマルチタップジェスチャー（ロゴやバージョン表記などに設定）
InAppWebViewInspectorGestureTrigger(
  tapCount: 5,
  window: const Duration(seconds: 2),
  enabled: kDebugMode,
  child: const Text('My App v1.0.0'),
);

// 2. ドラッグ＆エッジスナップ対応フローティングボタン（エラー件数バッジ付き）
InAppWebViewInspector.showFloatingButton();
// 非表示:
InAppWebViewInspector.hideFloatingButton();
```

### 高度なカスタム設定

```dart
InAppWebViewInspector.initializeWithConfig(
  InAppWebViewInspectorConfig(
    debugMode: true,
    maxConsoleLogCount: 1000,
    enableAutoResultLogging: true,
    enableUnicodeQuoteNormalization: true,
    enableBase64ScriptEncoding: true,
    enableScriptHistory: true,
    maxScriptHistoryCount: 30,
    localizations: InAppWebViewInspectorLocalizations.japanese, // 多言語サポート
    onScriptExecuted: (script, webViewId) {
      // カスタムスクリプト実行コールバック
      analytics.logEvent('script_executed', {'webview_id': webViewId});
    },
    onConsoleLog: (log) {
      // カスタムコンソールロギング
      if (log.level == ConsoleMessageLevel.ERROR) {
        crashlytics.recordError(log.message, null);
      }
    },
    onError: (error, webViewId) {
      // エラー処理コールバック
      print('$webViewIdでインスペクターエラー: $error');
    },
  ),
);
```

## 🛠️ プリロードされたユーティリティスクリプト

インスペクターには15個以上のすぐに使えるJavaScriptスニペットが含まれています：

### ページ情報
- `document.title` - 現在のページタイトル取得
- `window.location.href` - 現在のURL取得
- `document.readyState` - ページ読み込み状態確認
- `document.getElementsByTagName("*").length` - 全要素数カウント

### DOM操作  
- `document.querySelector("selector")` - 詳細情報付きで単一要素検索
- `document.querySelectorAll("selector")` - マッチする全要素検索
- `document.body.innerHTML` - ページHTML内容取得
- `document.cookie` - 全クッキー表示

### ブラウザ・パフォーマンス
- `navigator.userAgent` - ブラウザ情報取得
- `window.innerWidth + "x" + window.innerHeight` - ビューポートサイズ取得
- `performance.now()` - 高精度タイミング
- `Object.keys(window)` - グローバル変数一覧

### ストレージアクセス
- `localStorage.getItem("key")` - ローカルストレージアクセス
- `sessionStorage.getItem("key")` - セッションストレージアクセス

### 開発ユーティリティ
- `console.log("Hello World");` - 基本コンソールロギング

## 📸 スクリーンショット

<table>
  <tr>
    <td align="center"><img src="screenshots/ios_console_dark.png" width="210" alt="Console タブ (Dark)"><br><sub><b>Console (Dark)</b><br>JSON Tree · INFO/ERR フィルター · フローティングボタン</sub></td>
    <td align="center"><img src="screenshots/ios_elements_dark.png" width="210" alt="Elements タブ"><br><sub><b>Elements</b><br>DOM ピッカー · Box Model · ライブ DOM 編集 · $0</sub></td>
    <td align="center"><img src="screenshots/ios_network_dark.png" width="210" alt="Network タブ"><br><sub><b>Network</b><br>Live / Stop / Auto-start · SLOW · cURL</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/ios_storage_dark.png" width="210" alt="Storage & Cookies タブ"><br><sub><b>Storage &amp; Cookies</b><br>localStorage JSON · ネイティブ CookieManager</sub></td>
    <td align="center"><img src="screenshots/ios_info_dark.png" width="210" alt="Navigation & Page Info タブ"><br><sub><b>Navigation &amp; Page Info</b><br>URL バー · Viewport / DOM / 読み込み時間</sub></td>
    <td align="center"><img src="screenshots/ios_console_light.png" width="210" alt="Light テーマ"><br><sub><b>Light テーマ</b><br>高コントラスト Light / System テーマ</sub></td>
  </tr>
</table>

### 表示された主要インターフェース機能:
- **🖱️ ドラッグ可能なオーバーレイ & フローティングボタン**: ヘッダー専用ドラッグによりリストスクロールとの競合を解消
- **🧰 5タブ DevTools スイート**: Console、Elements（DOM ピッカー & ライブ編集）、Network（`fetch`/`XHR`）、Storage & Cookies（`HttpOnly`/`Secure`）、Page Info
- **🎯 WebView セレクター**: 複数の WebView 間を切り替えるドロップダウン
- **🎨 Dark / Light / System テーマ**: テーマの即時切り替えと8言語ローカライゼーション
- **📋 リアルタイムログ**: タイムスタンプ付きの色分けされたコンソール出力
- **🔄 リサイザブルインターフェース**: コンパクトモードと最大化モード間の切り替え

## 🔄 マイグレーションガイド: v1.0.0 へのアップグレード

### ✨ v1.0.0 の新機能

- **モダン DevTools UI & テーマシステム**: `InAppWebViewInspectorTheme.dark` / `light` プリセット（`copyWith` 対応）と洗練された DevTools デザイン
- **4タブ DevTools & 埋め込みパネル (`InAppWebViewInspectorPanel`)**: フローティングオーバーレイのほかボトムシート・デバッグ画面・`flutter_inspector_kit` の `customTab` へ直接埋め込み可能。**Console**（フィルター/検索/ブックマーク/コピー/JSON Tree）・**Network**（オプトイン `fetch`/`XHR` キャプチャ、`SLOW` バッジ、cURL コピー）・**Storage**（`localStorage`/`sessionStorage`/`Cookies` CRUD）・**Info**（ナビゲーションバー＋ページ/環境情報）を提供
- **WebView ラッパー不要のエントリトリガー**: `InAppWebViewInspectorGestureTrigger`（隠しマルチタップ）と `InAppWebViewInspector.showFloatingButton()` / `hideFloatingButton()`

### ✨ v0.4.0 の新機能

- **ウィジェットラップ不要の Controller Extension & 静的 Tear-off**: `controller.registerInspector(id: 'main', url: url)` で1回登録するだけで、`InAppWebViewInspector.handleLoadStop`・`handleUpdateVisitedHistory`・`handleConsoleMessage` をそのまま渡せます。
- **マルチ WebView 自動ルーティング**: Dart `Expando<String>` による弱参照でメモリリークなくコントローラー別の WebView ID を自動管理します。

### ✨ v0.3.0 の新機能

- **Android Built-in Kotlin (AGP 9.0+)・最新 Flutter 対応**: 最小 SDK 要件を **Flutter `>=3.27.0` / Dart `^3.6.0`** に揃え、Flutter 3.47〜3.50+ での静的解析 0 警告に対応しました。
- **重複オーバーレイ防止とライフサイクル強化**: 手動配置と自動注入の併用やタイマー競合による重複表示を防止しました。
- **JavaScript 実行エンジンの改善**: Unicode スマートクォート正規化、日本語・韓国語・絵文字の UTF-8 Base64 デコード（`TextDecoder`）、複数ステートメント実行、循環参照の安全シリアライズに対応しました。
- **リリースビルド安全性と Config 完全連携**: 未初期化時の静的メソッド呼び出しが安全に no-op となり、`enableAutoResultLogging`・`enableScriptHistory`・`maxScriptHistoryCount` が正しく反映されます。
- **8言語ローカライズ完全対応とモジュール UI**: ハードコード文字列をすべて廃止し BCP-47 タグ（`ja-JP`、`ko-KR`、`zh-Hans-CN` 等）に対応、`InAppWebViewInspectorInterface` にリアクティブ Stream を公開しました。

### 📋 v0.2.x〜v0.4.x → v1.0.0 アップグレード手順

#### ステップ1: 依存関係と SDK の確認
プロジェクトが **Flutter `>=3.27.0` / Dart `>=3.6.0`** を満たしていることを確認してください：
```yaml
dependencies:
  inappwebview_inspector: ^1.0.0
  flutter_inappwebview: ^6.1.5 # AGP 9 / Built-in Kotlin 環境では ^6.2.0-beta.3+ 推奨
```

#### ステップ2: Controller Extension & 静的 Tear-off の導入 *(オプション)*
```dart
InAppWebView(
  initialUrlRequest: URLRequest(url: WebUri(url)),
  onWebViewCreated: (controller) {
    webViewController = controller;
    controller.registerInspector(id: 'main', url: url);
  },
  onLoadStop: InAppWebViewInspector.handleLoadStop,
  onUpdateVisitedHistory: InAppWebViewInspector.handleUpdateVisitedHistory,
  onConsoleMessage: InAppWebViewInspector.handleConsoleMessage,
)

// dispose() で解除:
webViewController?.unregisterInspector();
```

#### ステップ3: カスタム `InAppWebViewInspectorInterface` 実装 *(該当する場合)*
インターフェースを直接実装している場合、`config` getter、リアクティブ Stream（`consoleLogsStream`、`networkLogsStream`、`activeWebViewIdStream`、`isInspectorVisibleStream`、`isInspectorEnabledStream`、`webViewsStream`）、およびネットワークメソッド（`networkLogs`、`addNetworkLog`、`clearNetworkLogs`、`isNetworkMonitoringEnabledFor`、`enableNetworkMonitoringForWebView`）を実装してください。

### 📦 v0.1.x からの移行（手動 Stack → 自動 UI 注入）

`MaterialApp` に `navigatorKey: InAppWebViewInspector.navigatorKey` を追加すると、手動の `Stack` / `InAppWebViewInspectorWidget` 配置を削除できます（従来の手動配置も引き続きサポートされ、重複オーバーレイは自動的に抑制されます）：

```dart
MaterialApp(
  navigatorKey: InAppWebViewInspector.navigatorKey,
  home: YourHomePage(),
)
```

### 🔧 マイグレーション時のトラブルシューティング

1. **Inspector が表示されない**: `MaterialApp` に `navigatorKey: InAppWebViewInspector.navigatorKey` を追加してください
2. **"No Overlay widget found"**: 初期化後に `toggle()` を呼び出しているか確認してください
3. **AGP 9 / Built-in Kotlin の ProGuard エラー**: `flutter_inappwebview: ^6.2.0-beta.3`（または最新の AGP 9 対応版）を使用してください

## ⚠️ 重要な実装注意事項

### ✨ ゼロセットアップ自動 UI 注入

✅ **推奨**: `MaterialApp` に `navigatorKey: InAppWebViewInspector.navigatorKey` を設定し、`InAppWebViewInspector.toggle()` で自動オーバーレイ表示。

✅ **従来の手動配置（引き続きサポート）**: Scaffold ボディの Stack 内に配置（手動ウィジェットが存在する場合、自動オーバーレイは自動的に抑制されます）：
```dart
Scaffold(
  body: Stack(
    children: [
      YourMainContent(),
      const InAppWebViewInspectorWidget(), // ✅ 正しい配置
    ],
  ),
)
```

❌ **間違い**: MaterialAppビルダー内  
```dart
MaterialApp(
  builder: (context, child) => Stack(
    children: [
      child!,
      const InAppWebViewInspectorWidget(), // ❌ オーバーレイエラー発生
    ],
  ),
)
```

### よくある問題と解決策

1. **"No Overlay widget found"**: インスペクターウィジェットをMaterialApp.builderからScaffold Stack内に移動
2. **インスペクターが表示されない**: WebView登録後に`InAppWebViewInspector.enable()`が呼び出されていることを確認
3. **gitソースflutter_inappwebviewとの依存関係の競合**: dependency overrideを追加

アプリでflutter_inappwebviewをgitソースから使用している場合:
```yaml
dependencies:
  inappwebview_inspector: ^1.0.0
  flutter_inappwebview:
    git:
      url: https://github.com/pichillilorenzo/flutter_inappwebview.git
      ref: master
      path: flutter_inappwebview

dependency_overrides:
  flutter_inappwebview:
    git:
      url: https://github.com/pichillilorenzo/flutter_inappwebview.git
      ref: master
      path: flutter_inappwebview
```

## 📋 要件

- **Flutter**: >= 3.27.0
- **Dart**: >= 3.6.0
- **flutter_inappwebview**: >= 6.1.5

> **Android Built-in Kotlin (AGP 9.0+) について**: `inappwebview_inspector` は Android で Dart のみのプラグイン登録（`native_build: false`）を使用しており、Android Gradle プラグインの競合はありません。AGP 9.0+ / Built-in Kotlin 環境では、`flutter_inappwebview_android` 1.1.x の旧 `proguard-android.txt` エラーを回避するため `flutter_inappwebview: ^6.2.0-beta.3`（または最新の AGP 9 対応バージョン）の使用を推奨します。設定例は [example/android](example/android/) を参照してください。

## 🌐 プラットフォームサポート

| プラットフォーム | ステータス | 備考 |
|----------------|-----------|------|
| Android | ✅ 完全サポート | Dart のみ登録（`native_build: false`）、ネイティブ `CookieManager` 対応 |
| iOS | ✅ 完全サポート | 内蔵 Swift `UiKitView` ポインターバリア（CocoaPods + SwiftPM 対応） |
| macOS | ✅ サポート | `flutter_inappwebview` 対応プラットフォームに準拠 |
| Windows | ✅ サポート | `flutter_inappwebview` 対応プラットフォームに準拠 |
| Web | ✅ サポート | `dart:js_interop` ベースの内蔵 `HtmlElementView` ポインターバリア |

## 🤝 コントリビューション

このプロジェクトは、Claudeと**バイブコーディング**手法を使用した**AI支援開発**の力を実証しています。コントリビューションを歓迎します！

### コントリビュート方法

1. **フォーク** リポジトリをフォークしてください
2. **作成** 機能ブランチを作成してください（`git checkout -b feature/amazing-feature`）
3. **テスト** 変更を十分にテストしてください
4. **コミット** 変更をコミットしてください（`git commit -m 'Add amazing feature'`）
5. **プッシュ** ブランチにプッシュしてください（`git push origin feature/amazing-feature`）
6. **オープン** プルリクエストを開いてください

## 📄 ライセンス

このプロジェクトはMITライセンスの下にあります。詳細は[LICENSE](LICENSE)ファイルを参照してください。

## 🙏 謝辞

- **🤖 Claude AI**: このライブラリはClaudeを使用したAI-人間協力プログラミングにより開発されました
- **⚡ バイブコーディング**: AI支援開発手法の有効性を実証しました
- **💙 Flutterコミュニティ**: 素晴らしいFlutterフレームワークの提供に対して
- **🌐 flutter_inappwebview**: 優れたWebView基盤の提供に対して

## 📞 サポート・コミュニティ

- **🐛 イシュー**: [バグ・問題の報告](https://github.com/baccusf/inappwebview_inspector/issues)
- **💡 機能**: [新機能のリクエスト](https://github.com/baccusf/inappwebview_inspector/issues/new?template=feature_request.md)  
- **📖 ドキュメント**: 開発ガイドは包括的な[CLAUDE.md](CLAUDE.md)をご確認ください
- **💬 ディスカッション**: [コミュニティディスカッションに参加](https://github.com/baccusf/inappwebview_inspector/discussions)

## 🔗 関連リンク

- **📦 pub.dev**: [pub.devのパッケージ](https://pub.dev/packages/inappwebview_inspector)
- **🌐 リポジトリ**: [GitHubリポジトリ](https://github.com/baccusf/inappwebview_inspector)
- **📚 flutter_inappwebview**: [コアWebViewパッケージ](https://pub.dev/packages/flutter_inappwebview)
- **🤖 Claude**: [Claude AIについて詳しく](https://claude.ai)

---

**AI支援開発で楽しいデバッグを！** 🐛✨🤖
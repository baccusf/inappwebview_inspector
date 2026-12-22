# InAppWebView Inspector 🔍

[![pub package](https://img.shields.io/pub/v/inappwebview_inspector.svg)](https://pub.dev/packages/inappwebview_inspector)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

`flutter_inappwebview`를 위한 강력한 웹뷰 디버깅 및 검사 도구입니다. 실시간 콘솔 모니터링, JavaScript 실행, 스크립트 히스토리 관리 기능을 드래그 가능한 오버레이 인터페이스로 제공합니다.

> 🤖 **Claude와 함께 개발**: 이 Flutter 라이브러리는 Claude AI와 **바이브 코딩(Vibe coding)** 방법론을 사용한 협업을 통해 개발되었으며, AI 지원 개발과 인간-AI 협력 프로그래밍의 힘을 보여줍니다.

## 🌍 언어별 문서

- [English](README.md) | **한국어** | [日本語 (Japanese)](README_ja.md)

## ✨ 주요 기능

### 🧰 **5탭 모던 WebView DevTools 스위트** *(v2.0.0)*
- **Console 탭**: 실시간 로그 필터(`All`, `LOG`, `WARN`, `ERR`, `DBG`, `INFO`, `★ Saved`), 검색, 북마크, 캐시 기반 JSON Tree 뷰어 + 10KB 초과 온디맨드 `Parse JSON`, 배치 로그 수집(`addCustomConsoleLogs`).
- **Elements 탭 (대화형 DOM 피커 & 라이브 편집)**: 터치·드래그 Chrome 스타일 Box Model 하이라이트 오버레이(CSP 안전, Open Shadow DOM 지원), 부모/형제/자식 노드 탐색, Attributes, Computed Styles 필터, CSS Selector/XPath 복사, `window.$0` 콘솔 연동, 실시간 DOM 편집(**숨기기/표시**, **삭제 + Undo**, **복제**, **텍스트/속성/인라인 스타일 편집**, **자식 HTML 추가**).
- **Network 탭 (`fetch` / `XHR`)**: 옵트인 및 0ms 초기 캡처(`InAppWebViewInspector.createNetworkUserScript()`), WebView별 `enableNetworkMonitoring`, 원탭 Stop/Resume, 런타임 Auto-start, `ERR`/`SLOW` 필터, POSIX **cURL 복사**.
- **Storage & Cookies 탭**: `localStorage`, `sessionStorage`, Cookies CRUD — 네이티브 `CookieManager` 연동으로 **`HttpOnly` / `Secure` 쿠키 배지 표시 및 삭제** 지원.
- **Navigation & Page Info 탭**: 뒤로/앞으로/새로고침, URL 편집 바, 페이지 진단 정보(Title, URL, Ready State, Viewport, DOM Nodes, Load Time, User Agent).
- **진입 트리거·반응형 설정·테마·바텀시트**: 5회 탭 제스처, 플로팅 버튼, `InAppWebViewInspector.showBottomSheet(context)`, 로그·WebView 초기화 없는 실시간 `setTheme` / `setLocalizations` / `updateConfig`, Dark / Light / System(`InAppWebViewInspectorTheme.of(context)`) 테마, 8개 언어 + `fromPlatformLocale()`.

### 🚀 **제로 셋업 자동 UI 주입**
- **수동 위젯 배치 불필요**: `show()` 호출 시 Inspector UI가 자동으로 오버레이로 주입됩니다
- **스마트 컨텍스트 발견**: WidgetsBinding과 NavigatorKey 폴백을 통한 자동 BuildContext 발견
- **개발자 제어**: 사용자가 디버그 모드 초기화를 통해 자동 주입 활성화를 제어합니다
- **핫 리로드 호환**: Flutter의 핫 리로드와 원활하게 작동하는 견고한 오버레이 시스템
- **성능 최적화**: 즉시 컨텍스트 액세스를 위한 선택적 NavigatorKey 통합
- **제로 설정**: `toggle()`만 호출하면 UI가 나타남 - Stack 위젯이나 수동 배치 불필요

### 🖥️ **실시간 콘솔 모니터링**
- **라이브 콘솔 출력**: 모든 JavaScript 콘솔 메시지(`log`, `warn`, `error`, `debug`)를 실시간으로 모니터링
- **색상 구분 메시지**: 로그 레벨에 따른 색상 구분으로 쉬운 식별 가능
- **타임스탬프 표시**: 각 메시지에 정확한 타임스탬프 정보 포함
- **다중 라인 지원**: 긴 메시지와 다중 라인 출력 완벽 지원
- **깔끔한 인터페이스**: 불필요한 라벨 제거로 간소화된 디버깅 환경

### 🚀 **향상된 JavaScript 실행**
- **대화형 콘솔**: 지능적인 결과 처리와 함께 WebView에서 직접 JavaScript 코드 실행
- **스마트 DOM 객체 처리**: 
  - `document.querySelector("h1")` → 요소 상세 정보 표시 (태그, id, 클래스, 텍스트 내용)
  - `document.querySelectorAll("p")` → 일치하는 모든 요소의 종합적인 정보 나열
  - `document.body.classList` → 자동으로 읽기 가능한 배열 형식으로 변환
  - 함수 및 복잡한 객체 → 개발자 친화적인 형식으로 표시
- **향상된 오류 처리**: 일반적인 DOM 작업에 대한 유용한 제안이 포함된 포괄적인 오류 메시지
- **Unicode 및 Base64 지원**: 복잡한 시나리오를 위한 고급 스크립트 인코딩 옵션

### 📚 **지능형 스크립트 히스토리 시스템**
- **사전 로드된 스크립트**: 즉시 사용 가능한 15개 이상의 일반적으로 사용되는 JavaScript 스니펫
- **빈도 기반 정렬**: 가장 많이 사용된 스크립트가 자동으로 맨 위에 표시
- **메모리 기반 저장**: 파일 I/O 없는 빠르고 가벼운 히스토리 관리
- **스마트 제안**: 상황에 맞는 스크립트 추천
- **사용량 추적**: 자주 사용하는 스크립트를 자동으로 추적하고 우선순위 부여

### 🎯 **다중 WebView 관리**
- **다중 WebView 지원**: 단일 애플리케이션에서 무제한 WebView 처리
- **쉬운 전환**: 등록된 WebView 간 빠른 드롭다운 전환
- **개별 모니터링**: 각 WebView가 고유한 콘솔 및 실행 컨텍스트 유지
- **자동 등록**: WebView 인스턴스 등록 및 관리를 위한 간단한 API

### 🌍 **포괄적인 국제화**
- **8개 언어 지원**: 영어, 한국어, 일본어, 스페인어, 프랑스어, 독일어, 중국어(간체), 포르투갈어
- **자동 감지**: 시스템 로케일에서 자동 언어 감지
- **쉬운 지역화**: 선호 언어 설정을 위한 간단한 API
- **일관된 UI**: 모든 인터페이스 요소의 적절한 지역화

### 🎨 **고급 사용자 인터페이스**
- **드래그 가능한 오버레이**: 부드러운 드래그 상호작용으로 화면 어디든 검사기 이동 가능
- **크기 조절 가능한 인터페이스**: 다양한 사용 사례를 위한 컴팩트 및 최대화 모드 전환
- **SafeArea 인식**: 기기 화면 제약 및 노치에 자동 조정
- **스택 기반 아키텍처**: 오버레이 충돌 없는 안정적인 팝업 시스템
- **깔끔한 디자인**: 생산성을 위해 최적화된 최소한의 개발자 중심 인터페이스

## 📦 설치

`pubspec.yaml` 파일에 다음을 추가하세요:

```yaml
dependencies:
  inappwebview_inspector: ^2.0.0
  flutter_inappwebview: ^6.1.5
```

그런 다음 실행하세요:

```bash
$ flutter pub get
```

## 🚀 빠른 시작

### 1. 검사기 초기화

`main()` 함수에 다음을 추가하세요:

```dart
import 'package:flutter/foundation.dart';
import 'package:inappwebview_inspector/inappwebview_inspector.dart';

void main() {
  // 제로 셋업 초기화 - show()가 자동으로 UI를 주입합니다
  if (kDebugMode) {
    InAppWebViewInspector.initializeDevelopment(
      enableScriptHistory: true,
      maxScriptHistoryCount: 25,
      localizations: InAppWebViewInspectorLocalizations.korean, // 필요에 따라 변경
      onScriptExecuted: (script, webViewId) {
        print('$webViewId에서 실행됨: $script');
      },
      onConsoleLog: (log) {
        print('콘솔 [${log.levelText}]: ${log.message}');
      },
    );
  }
  
  runApp(MyApp());
}
```

### 2. 최적 성능을 위한 NavigatorKey 추가 (권장)

```dart
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WebView Inspector 데모',
      // 최적의 자동 UI 주입 성능을 위한 navigatorKey 추가
      navigatorKey: InAppWebViewInspector.navigatorKey,
      home: MyWebViewPage(),
    );
  }
}
```

### 3. 간단한 WebView 설정 - 제로 수동 UI 배치

**✨ 새로운 기능: 제로 셋업 자동 UI 주입** - UI에 수동으로 위젯을 추가할 필요가 없습니다!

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
          // 검사기용 토글 버튼
          IconButton(
            icon: Icon(Icons.bug_report),
            onPressed: InAppWebViewInspector.toggle,
            tooltip: '검사기 토글',
          ),
        ],
      ),
      // ✨ Stack이 필요하지 않습니다! Inspector UI가 오버레이로 자동 주입됩니다
      body: Column(
        children: [
          // 메인 WebView - show() 호출 시 Inspector UI가 자동 주입됩니다
          Expanded(
            child: InAppWebView(
              initialUrlRequest: URLRequest(
                url: WebUri('https://flutter.dev'),
              ),
              onWebViewCreated: (controller) {
                webViewController = controller;
                
                // 검사기에 WebView 등록
                InAppWebViewInspector.registerWebView(
                  webViewId,
                  controller,
                  'https://flutter.dev',
                );
              },
              onLoadStop: (controller, url) {
                // 내비게이션이 발생할 때 검사기에서 URL 업데이트
                if (url != null) {
                  InAppWebViewInspector.updateWebViewUrl(
                    webViewId,
                    url.toString(),
                  );
                }
              },
              onConsoleMessage: (controller, consoleMessage) {
                // 콘솔 메시지를 검사기로 전달
                InAppWebViewInspector.addConsoleLog(
                  webViewId,
                  consoleMessage,
                );
              },
              initialSettings: InAppWebViewSettings(
                isInspectable: true, // 디버깅 활성화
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
    // 페이지가 폐기될 때 정리
    InAppWebViewInspector.unregisterWebView(webViewId);
    super.dispose();
  }
}
```

### 4. 위젯 래핑 없는 Controller Extension 및 정적 Tear-off

`InAppWebView`를 별도 위젯으로 감싸지 않고도 `webViewId` 반복 입력 없이 깔끔하게 연동할 수 있습니다:

```dart
InAppWebView(
  initialUrlRequest: URLRequest(url: WebUri('https://flutter.dev')),
  onWebViewCreated: (controller) {
    webViewController = controller;
    // 한 번만 등록 (id 생략 시 webview_1, webview_2 ... 자동 생성)
    controller.registerInspector(id: 'main_webview', url: 'https://flutter.dev');
  },
  // 정적 tear-off 그대로 전달 — 멀티 WebView도 컨트롤러별 ID로 자동 라우팅
  onLoadStop: InAppWebViewInspector.handleLoadStop,
  onUpdateVisitedHistory: InAppWebViewInspector.handleUpdateVisitedHistory,
  onConsoleMessage: InAppWebViewInspector.handleConsoleMessage,
)

// 커스텀 콜백 내부에서 사용할 때:
// controller.updateInspectorUrl(url);
// controller.logInspectorConsole(message);
//
// dispose()에서 해제할 때:
// webViewController?.unregisterInspector();
```

### 5. 검사기 가시성 제어

```dart
// 검사기 표시/숨기기 - UI가 자동으로 오버레이로 주입됩니다!
InAppWebViewInspector.show();    // ✨ UI 오버레이를 자동 주입
InAppWebViewInspector.hide();    // 오버레이 제거
InAppWebViewInspector.toggle();  // ✨ 자동 주입으로 토글

// 검사기 활성화/비활성화
InAppWebViewInspector.enable();
InAppWebViewInspector.disable();

// 상태 확인
bool isVisible = InAppWebViewInspector.isVisible;
bool isEnabled = InAppWebViewInspector.isEnabled;
```

## ⚙️ 구성 옵션

### 개발 모드 (디버그 빌드 권장)

```dart
// 제로 셋업 - show()가 항상 UI를 자동 주입합니다
if (kDebugMode) {
  InAppWebViewInspector.initializeDevelopment(
    enableScriptHistory: true,
    maxScriptHistoryCount: 25,
    maxConsoleLogCount: 500,
    localizations: InAppWebViewInspectorLocalizations.korean,
    onScriptExecuted: (script, webViewId) {
      print('$webViewId에서 스크립트 실행됨: $script');
    },
    onConsoleLog: (log) {
      print('콘솔 [${log.levelText}]: ${log.message}');
    },
  );
}
```

### 프로덕션 모드 (최소 영향)

```dart
// 필요한 경우에만 프로덕션에서 초기화
if (!kReleaseMode) {
  InAppWebViewInspector.initializeProduction(
    maxConsoleLogCount: 50,
    enableAutoResultLogging: false,
    enableScriptHistory: false,
    localizations: InAppWebViewInspectorLocalizations.korean,
  );
}
```

### 테마, DevTools 탭 및 임베드 패널 (`InAppWebViewInspectorPanel`)

`InAppWebViewInspectorTheme.dark` / `light`(또는 `copyWith`)로 테마를 커스터마이징하고, 바텀시트·전용 디버그 화면·`flutter_inspector_kit`의 `customTab` 등에 `InAppWebViewInspectorPanel`을 바로 임베드할 수 있습니다.

플로팅 오버레이(`InAppWebViewInspectorWidget`)와 임베드 패널(`InAppWebViewInspectorPanel`) 모두 4개의 DevTools 탭을 기본 제공합니다:
- **Console(콘솔)**: 레벨 필터(`전체`, `LOG`, `WARN`, `ERR`, `DBG`), 키워드 검색, 북마크, 복사, 스크립트 히스토리, 접이식 JSON Tree 뷰어
- **Network(네트워크, Opt-in)**: WebView 내부 `fetch` / `XMLHttpRequest` 캡처(`enableNetworkMonitoring: true` 또는 패널 내 **모니터링 시작** 버튼으로 선택 활성화), 메서드·에러·느린 요청(`SLOW`) 필터, 에러 요약 배너, JSON Tree 요청/응답 상세, 원클릭 **cURL 복사**
- **Storage(스토리지)**: `localStorage`, `sessionStorage`, `Cookies` 조회·검색·복사·추가·수정·삭제·전체 삭제 (JSON 값은 인라인 트리 뷰어 지원)
- **Info(정보)**: 뒤로/앞으로/새로고침, URL 직접 이동(`Go`) 및 페이지·환경 정보(`제목`, `URL`, `로드 상태`, `뷰포트/DPR`, `DOM 노드 수`, `로드 시간`, `User Agent`)

```dart
// 다크 / 라이트 / 커스텀 테마 및 Opt-in 네트워크 모니터링 설정
InAppWebViewInspector.initializeDevelopment(
  theme: InAppWebViewInspectorTheme.light, // 기본값: .dark
  enableNetworkMonitoring: true, // Opt-in (기본값: false)
  slowRequestThreshold: const Duration(seconds: 3),
);

// 바텀시트 또는 flutter_inspector_kit customTab에 직접 임베드
const InAppWebViewInspectorPanel(
  initialTab: InAppWebViewInspectorTab.console, // .network / .storage / .info 지정 가능
);
```

### 진입 트리거 (WebView 래핑 없음)

`InAppWebView`를 래핑하지 않고도 원하는 방식으로 인스펙터를 열 수 있습니다:

```dart
// 1. 숨은 멀티탭 제스처 (로고, 버전 텍스트 등 원하는 위젯에 부착)
InAppWebViewInspectorGestureTrigger(
  tapCount: 5,
  window: const Duration(seconds: 2),
  enabled: kDebugMode,
  child: const Text('My App v1.0.0'),
);

// 2. 드래그 & 좌우 엣지 스냅 플로팅 버튼 (실시간 에러 뱃지 포함)
InAppWebViewInspector.showFloatingButton();
// 숨기기:
InAppWebViewInspector.hideFloatingButton();
```

### 고급 사용자 정의 구성

```dart
// 자동 UI 주입이 포함된 고급 구성
if (kDebugMode) {
  InAppWebViewInspector.initializeWithConfig(
    InAppWebViewInspectorConfig(
      debugMode: true,
      maxConsoleLogCount: 1000,
      enableAutoResultLogging: true,
      enableUnicodeQuoteNormalization: true,
      enableBase64ScriptEncoding: true,
      enableScriptHistory: true,
      maxScriptHistoryCount: 30,
      localizations: InAppWebViewInspectorLocalizations.korean, // 다국어 지원
      onScriptExecuted: (script, webViewId) {
        // 사용자 정의 스크립트 실행 콜백
        analytics.logEvent('script_executed', {'webview_id': webViewId});
      },
      onConsoleLog: (log) {
        // 사용자 정의 콘솔 로깅
        if (log.level == ConsoleMessageLevel.ERROR) {
          crashlytics.recordError(log.message, null);
        }
      },
      onError: (error, webViewId) {
        // 오류 처리 콜백
        print('$webViewId에서 검사기 오류: $error');
      },
    ),
  );
}
```

## 🛠️ 사전 로드된 유틸리티 스크립트

검사기에는 15개 이상의 바로 사용 가능한 JavaScript 스니펫이 포함되어 있습니다:

### 페이지 정보
- `document.title` - 현재 페이지 제목 가져오기
- `window.location.href` - 현재 URL 가져오기
- `document.readyState` - 페이지 로드 상태 확인
- `document.getElementsByTagName("*").length` - 모든 요소 개수

### DOM 조작  
- `document.querySelector("selector")` - 상세 정보와 함께 단일 요소 찾기
- `document.querySelectorAll("selector")` - 일치하는 모든 요소 찾기
- `document.body.innerHTML` - 페이지 HTML 내용 가져오기
- `document.cookie` - 모든 쿠키 보기

### 브라우저 및 성능
- `navigator.userAgent` - 브라우저 정보 가져오기
- `window.innerWidth + "x" + window.innerHeight` - 뷰포트 크기 가져오기
- `performance.now()` - 고정밀 타이밍
- `Object.keys(window)` - 전역 변수 나열

### 스토리지 접근
- `localStorage.getItem("key")` - 로컬 스토리지 접근
- `sessionStorage.getItem("key")` - 세션 스토리지 접근

### 개발 유틸리티
- `console.log("Hello World");` - 기본 콘솔 로깅

## 📸 스크린샷

<table>
  <tr>
    <td align="center"><img src="screenshots/ios_console_dark.png" width="210" alt="Console 탭 (Dark)"><br><sub><b>Console (Dark)</b><br>JSON Tree · INFO/ERR 필터 · 플로팅 버튼</sub></td>
    <td align="center"><img src="screenshots/ios_elements_dark.png" width="210" alt="Elements 탭"><br><sub><b>Elements</b><br>DOM 피커 · Box Model · 라이브 DOM 편집 · $0</sub></td>
    <td align="center"><img src="screenshots/ios_network_dark.png" width="210" alt="Network 탭"><br><sub><b>Network</b><br>Live / Stop / Auto-start · SLOW · cURL</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/ios_storage_dark.png" width="210" alt="Storage & Cookies 탭"><br><sub><b>Storage &amp; Cookies</b><br>localStorage JSON · 네이티브 CookieManager</sub></td>
    <td align="center"><img src="screenshots/ios_info_dark.png" width="210" alt="Navigation & Page Info 탭"><br><sub><b>Navigation &amp; Page Info</b><br>URL 바 · Viewport / DOM / 로드 시간</sub></td>
    <td align="center"><img src="screenshots/ios_console_light.png" width="210" alt="Light 테마"><br><sub><b>Light 테마</b><br>고대비 라이트 / 시스템 테마</sub></td>
  </tr>
</table>

### 표시된 주요 인터페이스 기능:
- **🖱️ 드래그 가능한 오버레이 & 플로팅 버튼**: 헤더 전용 드래그로 내부 리스트 스크롤 간섭 제거
- **🧰 5탭 DevTools 스위트**: Console, Elements(DOM 피커 & 라이브 편집), Network(`fetch`/`XHR`), Storage & Cookies(`HttpOnly`/`Secure`), Page Info
- **🎯 WebView 선택기**: 여러 WebView 간 전환을 위한 드롭다운
- **🎨 Dark / Light / System 테마**: 즉시 테마 전환 및 8개 언어 지원
- **📋 실시간 로그**: 타임스탬프가 있는 색상 구분 콘솔 출력
- **🔄 크기 조절 가능한 인터페이스**: 컴팩트 및 최대화 모드 간 전환

## 🔄 마이그레이션 가이드: v1.0.0 업그레이드

### ✨ v1.0.0의 새로운 기능

- **모던 DevTools UI & 테마 시스템**: `InAppWebViewInspectorTheme.dark` / `light` 프리셋(`copyWith` 커스터마이징 지원) 및 DevTools 스타일 전면 리뉴얼
- **4탭 DevTools & 임베드 패널 (`InAppWebViewInspectorPanel`)**: 플로팅 오버레이는 물론 바텀시트·디버그 화면·`flutter_inspector_kit` `customTab`에 바로 임베드 가능하며 **Console**(필터/검색/북마크/복사/JSON Tree), **Network**(Opt-in `fetch`/`XHR` 캡처, `SLOW` 뱃지, cURL 복사), **Storage**(`localStorage`/`sessionStorage`/`Cookies` CRUD), **Info**(네비게이션 바 + 페이지/환경 정보) 탭 제공
- **WebView 래핑 없는 진입 트리거**: `InAppWebViewInspectorGestureTrigger`(숨은 멀티탭) 및 `InAppWebViewInspector.showFloatingButton()` / `hideFloatingButton()`

### ✨ v0.4.0의 새로운 기능

- **위젯 래핑 없는 Controller Extension & 정적 Tear-off**: `controller.registerInspector(id: 'main', url: url)`로 한 번만 등록하면 `InAppWebViewInspector.handleLoadStop`, `handleUpdateVisitedHistory`, `handleConsoleMessage`를 그대로 전달할 수 있습니다.
- **멀티 WebView 자동 라우팅**: Dart `Expando<String>` 기반 약한 참조로 메모리 누수 없이 컨트롤러별 WebView ID를 자동 매핑합니다.

### ✨ v0.3.0의 새로운 기능

- **Android Built-in Kotlin (AGP 9.0+) 및 최신 Flutter 지원**: 최소 요구 버전을 **Flutter `>=3.27.0` / Dart `^3.6.0`**으로 정렬하고 Flutter 3.47~3.50+ 정적 분석 0 경고를 확보했습니다.
- **인스펙터 뷰 중복 노출 방지 및 생명주기 강화**: 수동 배치와 자동 Overlay 공존 또는 타이머 경합으로 뷰가 2개 뜨는 문제를 원천 차단했습니다.
- **JavaScript 실행 엔진 개선**: 유니코드 스마트 따옴표 정규화, 한글/일본어/이모지 UTF-8 Base64 디코딩(`TextDecoder`), 멀티라인 문장 실행 및 순환 참조 안전 직렬화를 지원합니다.
- **Release 빌드 안전성 및 Config 완전 연동**: 미초기화 상태에서 모든 정적 메서드가 안전하게 no-op 처리되며 `enableAutoResultLogging`, `enableScriptHistory`, `maxScriptHistoryCount`가 정상 동작합니다.
- **8개 국어 로컬라이제이션 완성 및 모듈형 UI**: 하드코딩 문자열을 모두 제거하고 BCP-47 태그(`ko-KR`, `zh-Hans-CN`, `pt-BR`)를 지원하며, `InAppWebViewInspectorInterface`에 반응형 Stream을 노출했습니다.

### 📋 v0.2.x~v0.4.x → v1.0.0 업그레이드 단계

#### 1단계: 의존성 및 SDK 버전 확인
프로젝트가 **Flutter `>=3.27.0` / Dart `>=3.6.0`** 환경인지 확인하세요:
```yaml
dependencies:
  inappwebview_inspector: ^1.0.0
  flutter_inappwebview: ^6.1.5 # AGP 9 / Built-in Kotlin 환경에서는 ^6.2.0-beta.3+ 권장
```

#### 2단계: Controller Extension & 정적 Tear-off 적용 *(선택사항)*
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

// dispose()에서 해제:
webViewController?.unregisterInspector();
```

#### 3단계: 커스텀 `InAppWebViewInspectorInterface` 구현체 *(해당 시)*
인터페이스를 직접 구현한 경우 `config` getter, 반응형 Stream(`consoleLogsStream`, `networkLogsStream`, `activeWebViewIdStream`, `isInspectorVisibleStream`, `isInspectorEnabledStream`, `webViewsStream`) 및 네트워크 메서드(`networkLogs`, `addNetworkLog`, `clearNetworkLogs`, `isNetworkMonitoringEnabledFor`, `enableNetworkMonitoringForWebView`)를 구현해야 합니다.

### 📦 v0.1.x에서 업그레이드 (수동 Stack → 자동 UI 주입)

`MaterialApp`에 `navigatorKey: InAppWebViewInspector.navigatorKey`를 추가하면 수동 `Stack` / `InAppWebViewInspectorWidget` 배치를 제거할 수 있습니다(기존 수동 배치도 계속 지원되며 중복 Overlay는 자동 방지됩니다):

```dart
MaterialApp(
  navigatorKey: InAppWebViewInspector.navigatorKey,
  home: YourHomePage(),
)
```

### 🔧 마이그레이션 문제 해결

1. **Inspector가 나타나지 않음**: `MaterialApp`에 `navigatorKey: InAppWebViewInspector.navigatorKey` 추가
2. **"No Overlay widget found"**: 초기화 후 `toggle()` 호출 여부 확인
3. **AGP 9 / Built-in Kotlin ProGuard 오류**: `flutter_inappwebview: ^6.2.0-beta.3`(또는 최신 AGP 9 호환 버전) 사용

## ⚠️ 중요한 구현 참고사항

### ✨ 제로 셋업 자동 UI 주입

**새로운 간소화된 접근법**: 수동 위젯 배치가 필요하지 않습니다!

✅ **새로운 제로 셋업 방법**: 자동 UI 주입 (권장)
```dart
// 1. 최적 성능을 위한 NavigatorKey 추가
MaterialApp(
  navigatorKey: InAppWebViewInspector.navigatorKey, // ✅ 최적 설정
  home: MyWebViewPage(),
)

// 2. Stack이 필요하지 않은 간단한 UI
Scaffold(
  body: Column(  // ✅ 간단한 레이아웃
    children: [
      Expanded(
        child: InAppWebView(
          // WebView 등록하면 inspector가 UI를 자동 주입
          onWebViewCreated: (controller) {
            InAppWebViewInspector.registerWebView('main', controller, url);
          },
        ),
      ),
    ],
  ),
)

// 3. Inspector 토글 - UI가 오버레이로 자동 나타남!
InAppWebViewInspector.toggle(); // ✅ 제로 수동 UI 작업
```

### 레거시 수동 위젯 배치 (여전히 지원됨)

고급 사용 사례의 경우 여전히 위젯을 수동으로 배치할 수 있습니다:

```dart
Scaffold(
  body: Stack(
    children: [
      YourMainContent(),
      const InAppWebViewInspectorWidget(), // 수동 배치
    ],
  ),
)
```

### 일반적인 문제 및 해결책

1. **검사기가 나타나지 않음**: 최적의 컨텍스트 발견을 위해 MaterialApp에 NavigatorKey가 추가되었는지 확인
2. **자동 UI 주입 실패**: 디버그 모드에 있고 inspector가 제대로 초기화되었는지 확인
3. **"No Overlay widget found"**: MaterialApp에 `navigatorKey: InAppWebViewInspector.navigatorKey` 추가
4. **git 소스 flutter_inappwebview와 의존성 충돌**: dependency override 추가

앱에서 flutter_inappwebview를 git 소스로 사용하는 경우:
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

## 📋 요구사항

- **Flutter**: >= 3.27.0
- **Dart**: >= 3.6.0
- **flutter_inappwebview**: >= 6.1.5

> **Android Built-in Kotlin (AGP 9.0+) 안내**: `inappwebview_inspector`는 Android에서 네이티브 빌드 없는 Dart 전용 등록(`native_build: false`)을 사용하므로 Android Gradle 충돌이 없습니다. AGP 9.0+ / Built-in Kotlin 환경에서는 `flutter_inappwebview_android` 1.1.x의 구버전 `proguard-android.txt` 오류를 피하기 위해 `flutter_inappwebview: ^6.2.0-beta.3`(또는 최신 AGP 9 호환 버전) 사용을 권장합니다. 검증된 설정은 [example/android](example/android/)를 참고하세요.

## 🌐 플랫폼 지원

| 플랫폼 | 상태 | 참고 |
|--------|------|------|
| Android | ✅ 완전 지원 | Dart 전용 등록(`native_build: false`), 네이티브 `CookieManager` 지원 |
| iOS | ✅ 완전 지원 | 내장 Swift `UiKitView` 포인터 배리어 (CocoaPods + SwiftPM 지원) |
| macOS | ✅ 지원 | `flutter_inappwebview` 지원 플랫폼과 동일 |
| Windows | ✅ 지원 | `flutter_inappwebview` 지원 플랫폼과 동일 |
| Web | ✅ 지원 | `dart:js_interop` 기반 내장 `HtmlElementView` 포인터 배리어 |

## 🤝 기여하기

이 프로젝트는 Claude와 **바이브 코딩** 방법론을 사용한 **AI 지원 개발**의 힘을 보여줍니다. 기여를 환영합니다!

### 기여 방법

1. **포크** 저장소를 포크하세요
2. **생성** 기능 브랜치를 생성하세요 (`git checkout -b feature/amazing-feature`)
3. **테스트** 변경 사항을 철저히 테스트하세요
4. **커밋** 변경 사항을 커밋하세요 (`git commit -m 'Add amazing feature'`)
5. **푸시** 브랜치에 푸시하세요 (`git push origin feature/amazing-feature`)
6. **열기** Pull Request를 여세요

## 📄 라이선스

이 프로젝트는 MIT 라이선스 하에 있습니다. 자세한 내용은 [LICENSE](LICENSE) 파일을 참조하세요.

## 🙏 감사의 말

- **🤖 Claude AI**: 이 라이브러리는 Claude를 사용한 AI-인간 협력 프로그래밍을 통해 개발되었습니다
- **⚡ 바이브 코딩**: AI 지원 개발 방법론의 효과를 입증했습니다
- **💙 Flutter 커뮤니티**: 놀라운 Flutter 프레임워크를 제공해주신 것에 대해
- **🌐 flutter_inappwebview**: 우수한 WebView 기반을 제공해주신 것에 대해

## 📞 지원 및 커뮤니티

- **🐛 이슈**: [버그 및 이슈 보고](https://github.com/baccusf/inappwebview_inspector/issues)
- **💡 기능**: [새로운 기능 요청](https://github.com/baccusf/inappwebview_inspector/issues/new?template=feature_request.md)  
- **📖 문서**: 개발 가이드는 포괄적인 [CLAUDE.md](CLAUDE.md)를 확인하세요
- **💬 토론**: [커뮤니티 토론에 참여](https://github.com/baccusf/inappwebview_inspector/discussions)

## 🔗 관련 링크

- **📦 pub.dev**: [pub.dev의 패키지](https://pub.dev/packages/inappwebview_inspector)
- **🌐 저장소**: [GitHub 저장소](https://github.com/baccusf/inappwebview_inspector)
- **📚 flutter_inappwebview**: [핵심 WebView 패키지](https://pub.dev/packages/flutter_inappwebview)
- **🤖 Claude**: [Claude AI에 대해 자세히 알아보기](https://claude.ai)

---

**AI 지원 개발로 즐거운 디버깅하세요!** 🐛✨🤖
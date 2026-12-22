# InAppWebView Inspector 예제 앱

`inappwebview_inspector`의 모든 DevTools 기능을 직접 테스트할 수 있는 Flutter 데모 앱입니다.

## 데모 포함 기능

- **4탭 DevTools 오버레이 & 바텀시트**: Console, Network, Storage & Cookies(네이티브 `HttpOnly` / `Secure` 쿠키 배지 포함), Navigation & Page Info.
- **다양한 진입 트리거**: 툴바 버튼, 타이틀 5회 탭 제스처(`InAppWebViewInspectorGestureTrigger`), 드래그 가능한 플로팅 버튼, `InAppWebViewInspectorPanel.showBottomSheet`.
- **0ms 초기 캡처 & 실시간 네트워크 모니터**: `InAppWebViewInspector.createNetworkUserScript()`, 실제 `fetch`/`XHR` 발생 버튼, Stop/Resume, 런타임 Auto-start, cURL 복사.
- **다중 WebView 전환**: 상단 `2nd WebView` 칩으로 두 번째 웹뷰를 켜고 인스펙터 드롭다운 전환을 테스트할 수 있습니다.
- **테마 & 8개 언어 전환**: Dark / Light / System 테마 순환 및 8개 내장 언어 + 시스템 자동 감지(`fromPlatformLocale()`) 전환.
- **성능 및 JSON Tree 테스트**: 일반 JSON, 10KB 초과 대용량 JSON(`Parse JSON` 온디맨드 파싱), 스토리지/쿠키 시드, 500건 배치 로그 스트레스 테스트.

## 실행 방법

```bash
cd example
flutter pub get
flutter run
```

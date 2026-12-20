# InAppWebView Inspector - 프로젝트 요약

## 📋 프로젝트 개요

**InAppWebView Inspector**는 `flutter_inappwebview`를 사용하는 Flutter 애플리케이션을 위한 WebView 디버깅 및 모니터링 패키지입니다. 실시간 콘솔 모니터링, 안전한 JavaScript 실행, 메모리 기반 스크립트 히스토리, 제로 셋업 자동 Overlay 주입, 8개 국어 다국어 UI를 제공합니다.

## 🏗️ 아키텍처 및 패키지 구조

```text
lib/
├── src/
│   ├── core/        # 공개 API, 인터페이스(Stream 포함), 구현체, 팩토리/서비스 로케이터
│   ├── services/    # 메모리 기반 스크립트 히스토리 모델 및 매니저
│   ├── ui/          # 모듈형 인스펙터 위젯, Overlay 매니저, 헤더/셀렉터/콘솔/히스토리/미니멀 뷰
│   └── utils/       # 상수, 8개 국어 로컬라이제이션(BCP-47), UTF-8/멀티문장 JS 직렬화 유틸
└── inappwebview_inspector.dart
```

### 주요 설계 특징
- **인터페이스 기반 반응형 설계**: `InAppWebViewInspectorInterface`에 `config` 및 5종 Stream을 직접 노출해 구체 구현체 의존 없이 테스트·확장 가능
- **자동 Overlay 중복 방지**: 수동 위젯 마운트 감지 + 타이머 경합 방지 + `rootOverlay: true`로 단일 뷰 보장
- **Release 빌드 안전성**: 미초기화 상태에서 정적 편의 메서드 호출 시 안전하게 no-op 처리
- **안전한 JS 실행 엔진**: 유니코드 스마트 따옴표 정규화, `TextDecoder('utf-8')` 기반 Base64 디코딩, 표현식·멀티라인 문장·`return` 지원 및 `WeakSet` 순환 참조 보호

## 🎨 주요 기능

- **실시간 콘솔 모니터링**: `LOG`, `WARN`, `ERROR`, `DEBUG` 레벨별 색상 코딩, 타임스탬프, 최대 로그 수 제한(`maxConsoleLogCount`)
- **JavaScript 실행**: DOM 요소(`querySelector`, `querySelectorAll`, `classList`, `style`), 함수, 일반/순환 객체 직렬화, `enableAutoResultLogging` 제어
- **스크립트 히스토리**: 15개 기본 스니펫, 사용 빈도·최신순 정렬, `enableScriptHistory` / `maxScriptHistoryCount` 설정 지원
- **멀티 WebView 관리**: 여러 WebView 등록·전환 및 URL 상태 실시간 반영
- **8개 국어 다국어 지원**: English, Korean, Japanese, Spanish, French, German, Chinese (Simplified), Portuguese 및 BCP-47 태그 파싱
- **Android Built-in Kotlin (AGP 9.0+) 호환**: 순수 Dart 패키지 + `example/android/` AGP 9.0.1 / Gradle 9.1.0 / Built-in Kotlin 검증 완료

## 📦 요구사항 및 의존성

- **Flutter**: `>= 3.27.0`
- **Dart**: `^3.6.0`
- **런타임 의존성**: `flutter`, `flutter_inappwebview: ^6.1.5`
- **개발 의존성**: `flutter_test`, `flutter_lints: ^6.0.0`

## ✅ 품질 및 배포 상태

- [x] 핵심 로직 및 모듈형 UI 컴포넌트 구현 완료
- [x] 단위 및 위젯 테스트 구축 (`flutter test` / `cd example && flutter test`)
- [x] GitHub Actions CI 파이프라인 구축 (format, analyze, test, `pub publish --dry-run`)
- [x] 다국어 문서화 (`README.md`, `README_ko.md`, `README_ja.md`, `CHANGELOG.md`)
- [x] pub.dev 패키지 메타데이터(`topics`, `.pubignore`) 정비 완료

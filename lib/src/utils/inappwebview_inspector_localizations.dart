import 'package:flutter/widgets.dart';
import 'inappwebview_inspector_constants.dart';

/// Localization support for WebView Inspector
class InAppWebViewInspectorLocalizations {
  final String activeWebView;
  final String javascriptPlaceholder;
  final String execute;
  final String history;
  final String consoleOutput;
  final String noHistory;
  final String noWebViewAvailable;
  final String title;
  final String consoleLabel;
  final String minimizeTooltip;
  final String mediumTooltip;
  final String maximizeTooltip;
  final String closeTooltip;
  final String clearConsoleTooltip;
  final String loadingUrl;
  final String noUrl;
  final String usageCountSuffix;
  final String justNow;
  final String minutesAgoSuffix;
  final String hoursAgoSuffix;
  final String daysAgoSuffix;
  final String filterAll;
  final String filterBookmarks;
  final String searchPlaceholder;
  final String noLogs;
  final String noMatchingLogs;
  final String copied;
  final String copyTooltip;
  final String bookmarkTooltip;
  final String searchTooltip;
  final String treeViewLabel;
  final String rawViewLabel;
  final String tabConsole;
  final String tabNetwork;
  final String tabStorage;
  final String tabInfo;
  final String refreshTooltip;
  final String addEntryTooltip;
  final String clearAllTooltip;
  final String editTooltip;
  final String deleteTooltip;
  final String keyPlaceholder;
  final String valuePlaceholder;
  final String save;
  final String cancel;
  final String noStorageEntries;
  final String storageSearchPlaceholder;
  final String storageLoadFailed;
  final String urlPlaceholder;
  final String goTooltip;
  final String backTooltip;
  final String forwardTooltip;
  final String reloadTooltip;
  final String pageInfoTitle;
  final String pageTitleLabel;
  final String pageUrlLabel;
  final String readyStateLabel;
  final String viewportLabel;
  final String domNodesLabel;
  final String loadTimeLabel;
  final String userAgentLabel;
  final String networkMonitoringDisabledTitle;
  final String networkMonitoringDisabledDescription;
  final String startMonitoring;
  final String monitoringActive;
  final String noNetworkLogs;
  final String noMatchingRequests;
  final String networkSearchPlaceholder;
  final String copyCurlTooltip;
  final String slowBadge;
  final String failedRequestsSummary;
  final String requestHeadersLabel;
  final String requestBodyLabel;
  final String responseHeadersLabel;
  final String responseBodyLabel;
  final String clearNetworkTooltip;
  final String stopMonitoring;
  final String autoStartLabel;
  final String autoStartTooltip;
  final String parseLargeJsonLabel;
  final String tabElements;
  final String inspectElementTooltip;
  final String pickElement;
  final String pickElementBannerText;
  final String clearHighlightTooltip;
  final String noElementSelected;
  final String boxModelTitle;
  final String attributesTitle;
  final String computedStylesTitle;
  final String styleSearchPlaceholder;
  final String parentNodeLabel;
  final String childrenNodesLabel;
  final String useInConsoleLabel;
  final String hideElement;
  final String showElement;
  final String duplicateElement;
  final String deleteElement;
  final String undoDelete;
  final String editText;
  final String addChildHtml;

  const InAppWebViewInspectorLocalizations({
    required this.activeWebView,
    required this.javascriptPlaceholder,
    required this.execute,
    required this.history,
    required this.consoleOutput,
    required this.noHistory,
    required this.noWebViewAvailable,
    this.title = 'WebView Inspector',
    this.consoleLabel = 'Console:',
    this.minimizeTooltip = 'Minimize',
    this.mediumTooltip = 'Medium',
    this.maximizeTooltip = 'Maximize',
    this.closeTooltip = 'Hide Inspector',
    this.clearConsoleTooltip = 'Clear Console',
    this.loadingUrl = 'Loading...',
    this.noUrl = 'No URL',
    this.usageCountSuffix = 'x',
    this.justNow = 'Just now',
    this.minutesAgoSuffix = 'm ago',
    this.hoursAgoSuffix = 'h ago',
    this.daysAgoSuffix = 'd ago',
    this.filterAll = 'All',
    this.filterBookmarks = 'Saved',
    this.searchPlaceholder = 'Search logs...',
    this.noLogs = 'No console logs yet.',
    this.noMatchingLogs = 'No matching logs.',
    this.copied = 'Copied',
    this.copyTooltip = 'Copy',
    this.bookmarkTooltip = 'Bookmark',
    this.searchTooltip = 'Search',
    this.treeViewLabel = 'Tree',
    this.rawViewLabel = 'Raw',
    this.tabConsole = 'Console',
    this.tabNetwork = 'Network',
    this.tabStorage = 'Storage',
    this.tabInfo = 'Info',
    this.refreshTooltip = 'Refresh',
    this.addEntryTooltip = 'Add Entry',
    this.clearAllTooltip = 'Clear All',
    this.editTooltip = 'Edit',
    this.deleteTooltip = 'Delete',
    this.keyPlaceholder = 'Key',
    this.valuePlaceholder = 'Value',
    this.save = 'Save',
    this.cancel = 'Cancel',
    this.noStorageEntries = 'No entries found.',
    this.storageSearchPlaceholder = 'Filter by key or value...',
    this.storageLoadFailed = 'Failed to load storage.',
    this.urlPlaceholder = 'Enter URL (e.g. https://flutter.dev)',
    this.goTooltip = 'Go',
    this.backTooltip = 'Back',
    this.forwardTooltip = 'Forward',
    this.reloadTooltip = 'Reload',
    this.pageInfoTitle = 'Page & Environment',
    this.pageTitleLabel = 'Title',
    this.pageUrlLabel = 'URL',
    this.readyStateLabel = 'Ready State',
    this.viewportLabel = 'Viewport',
    this.domNodesLabel = 'DOM Nodes',
    this.loadTimeLabel = 'Load Time',
    this.userAgentLabel = 'User Agent',
    this.networkMonitoringDisabledTitle = 'Network monitoring is off',
    this.networkMonitoringDisabledDescription =
        'Opt-in to capture fetch & XHR requests for this WebView.',
    this.startMonitoring = 'Start Monitoring',
    this.monitoringActive = 'Live',
    this.noNetworkLogs = 'No network requests captured yet.',
    this.noMatchingRequests = 'No matching requests.',
    this.networkSearchPlaceholder = 'Filter by URL, method, or status...',
    this.copyCurlTooltip = 'Copy cURL',
    this.slowBadge = 'SLOW',
    this.failedRequestsSummary = 'failed',
    this.requestHeadersLabel = 'Request Headers',
    this.requestBodyLabel = 'Request Body',
    this.responseHeadersLabel = 'Response Headers',
    this.responseBodyLabel = 'Response Body',
    this.clearNetworkTooltip = 'Clear Network',
    this.stopMonitoring = 'Stop',
    this.autoStartLabel = 'Auto-start',
    this.autoStartTooltip =
        'Auto-start network monitoring on new WebViews & navigation',
    this.parseLargeJsonLabel = 'Parse JSON',
    this.tabElements = 'Elements',
    this.inspectElementTooltip = 'Inspect element',
    this.pickElement = 'Pick Element',
    this.pickElementBannerText =
        'Touch & drag on the page to inspect an element',
    this.clearHighlightTooltip = 'Clear highlight',
    this.noElementSelected =
        'Tap "Pick Element" to inspect any HTML element on the page.',
    this.boxModelTitle = 'Box Model',
    this.attributesTitle = 'Attributes',
    this.computedStylesTitle = 'Computed Styles',
    this.styleSearchPlaceholder = 'Filter styles...',
    this.parentNodeLabel = 'Parent',
    this.childrenNodesLabel = 'Children',
    this.useInConsoleLabel = r'Use $0 in Console',
    this.hideElement = 'Hide',
    this.showElement = 'Show',
    this.duplicateElement = 'Duplicate',
    this.deleteElement = 'Delete',
    this.undoDelete = 'Undo',
    this.editText = 'Edit Text',
    this.addChildHtml = '+ HTML',
  });

  /// Format usage count for display in history list.
  String formatUsageCount(int count) => '$count$usageCountSuffix';

  /// Format relative time ago string for history items.
  String formatTimeAgo(DateTime timestamp, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final difference = reference.difference(timestamp);

    if (difference.inMinutes < InAppWebViewInspectorConstants.oneMinute) {
      return justNow;
    } else if (difference.inHours < InAppWebViewInspectorConstants.oneHour) {
      return '${difference.inMinutes}$minutesAgoSuffix';
    } else if (difference.inDays < InAppWebViewInspectorConstants.oneDay) {
      return '${difference.inHours}$hoursAgoSuffix';
    } else {
      return '${difference.inDays}$daysAgoSuffix';
    }
  }

  /// English localization (default)
  static const InAppWebViewInspectorLocalizations english =
      InAppWebViewInspectorLocalizations(
    activeWebView: 'Active WebView:',
    javascriptPlaceholder: 'Enter JavaScript...',
    execute: 'Execute',
    history: 'History',
    consoleOutput: 'Console Output',
    noHistory: 'No history available.',
    noWebViewAvailable: 'No WebView available',
    title: 'WebView Inspector',
    consoleLabel: 'Console:',
    minimizeTooltip: 'Minimize',
    mediumTooltip: 'Medium',
    maximizeTooltip: 'Maximize',
    closeTooltip: 'Hide Inspector',
    clearConsoleTooltip: 'Clear Console',
    loadingUrl: 'Loading...',
    noUrl: 'No URL',
    usageCountSuffix: 'x',
    justNow: 'Just now',
    minutesAgoSuffix: 'm ago',
    hoursAgoSuffix: 'h ago',
    daysAgoSuffix: 'd ago',
    filterAll: 'All',
    filterBookmarks: 'Saved',
    searchPlaceholder: 'Search logs...',
    noLogs: 'No console logs yet.',
    noMatchingLogs: 'No matching logs.',
    copied: 'Copied',
    copyTooltip: 'Copy',
    bookmarkTooltip: 'Bookmark',
    searchTooltip: 'Search',
    treeViewLabel: 'Tree',
    rawViewLabel: 'Raw',
    tabConsole: 'Console',
    tabNetwork: 'Network',
    tabStorage: 'Storage',
    tabInfo: 'Info',
    refreshTooltip: 'Refresh',
    addEntryTooltip: 'Add Entry',
    clearAllTooltip: 'Clear All',
    editTooltip: 'Edit',
    deleteTooltip: 'Delete',
    keyPlaceholder: 'Key',
    valuePlaceholder: 'Value',
    save: 'Save',
    cancel: 'Cancel',
    noStorageEntries: 'No entries found.',
    storageSearchPlaceholder: 'Filter by key or value...',
    storageLoadFailed: 'Failed to load storage.',
    urlPlaceholder: 'Enter URL (e.g. https://flutter.dev)',
    goTooltip: 'Go',
    backTooltip: 'Back',
    forwardTooltip: 'Forward',
    reloadTooltip: 'Reload',
    pageInfoTitle: 'Page & Environment',
    pageTitleLabel: 'Title',
    pageUrlLabel: 'URL',
    readyStateLabel: 'Ready State',
    viewportLabel: 'Viewport',
    domNodesLabel: 'DOM Nodes',
    loadTimeLabel: 'Load Time',
    userAgentLabel: 'User Agent',
    networkMonitoringDisabledTitle: 'Network monitoring is off',
    networkMonitoringDisabledDescription:
        'Opt-in to capture fetch & XHR requests for this WebView.',
    startMonitoring: 'Start Monitoring',
    monitoringActive: 'Live',
    noNetworkLogs: 'No network requests captured yet.',
    noMatchingRequests: 'No matching requests.',
    networkSearchPlaceholder: 'Filter by URL, method, or status...',
    copyCurlTooltip: 'Copy cURL',
    slowBadge: 'SLOW',
    failedRequestsSummary: 'failed',
    requestHeadersLabel: 'Request Headers',
    requestBodyLabel: 'Request Body',
    responseHeadersLabel: 'Response Headers',
    responseBodyLabel: 'Response Body',
    clearNetworkTooltip: 'Clear Network',
    stopMonitoring: 'Stop',
    autoStartLabel: 'Auto-start',
    autoStartTooltip:
        'Auto-start network monitoring on new WebViews & navigation',
    parseLargeJsonLabel: 'Parse JSON',
    tabElements: 'Elements',
    inspectElementTooltip: 'Inspect element',
    pickElement: 'Pick Element',
    pickElementBannerText: 'Touch & drag on the page to inspect an element',
    clearHighlightTooltip: 'Clear highlight',
    noElementSelected:
        'Tap "Pick Element" to inspect any HTML element on the page.',
    boxModelTitle: 'Box Model',
    attributesTitle: 'Attributes',
    computedStylesTitle: 'Computed Styles',
    styleSearchPlaceholder: 'Filter styles...',
    parentNodeLabel: 'Parent',
    childrenNodesLabel: 'Children',
    useInConsoleLabel: r'Use $0 in Console',
    hideElement: 'Hide',
    showElement: 'Show',
    duplicateElement: 'Duplicate',
    deleteElement: 'Delete',
    undoDelete: 'Undo',
    editText: 'Edit Text',
    addChildHtml: '+ HTML',
  );

  /// Korean localization
  static const InAppWebViewInspectorLocalizations korean =
      InAppWebViewInspectorLocalizations(
    activeWebView: '활성화된 웹뷰:',
    javascriptPlaceholder: 'JavaScript를 입력해주세요...',
    execute: '실행',
    history: '히스토리',
    consoleOutput: '콘솔 출력',
    noHistory: '히스토리가 없습니다.',
    noWebViewAvailable: '웹뷰가 없습니다',
    title: 'WebView Inspector',
    consoleLabel: '콘솔:',
    minimizeTooltip: '최소화',
    mediumTooltip: '중간',
    maximizeTooltip: '최대',
    closeTooltip: '인스펙터 숨기기',
    clearConsoleTooltip: '콘솔 지우기',
    loadingUrl: '읽는 중...',
    noUrl: 'URL 없음',
    usageCountSuffix: '회',
    justNow: '방금 전',
    minutesAgoSuffix: '분 전',
    hoursAgoSuffix: '시간 전',
    daysAgoSuffix: '일 전',
    filterAll: '전체',
    filterBookmarks: '북마크',
    searchPlaceholder: '로그 검색...',
    noLogs: '콘솔 로그가 아직 없습니다.',
    noMatchingLogs: '일치하는 로그가 없습니다.',
    copied: '복사됨',
    copyTooltip: '복사',
    bookmarkTooltip: '북마크',
    searchTooltip: '검색',
    treeViewLabel: '트리',
    rawViewLabel: '원본',
    tabConsole: '콘솔',
    tabNetwork: '네트워크',
    tabStorage: '스토리지',
    tabInfo: '정보',
    refreshTooltip: '새로고침',
    addEntryTooltip: '항목 추가',
    clearAllTooltip: '전체 삭제',
    editTooltip: '수정',
    deleteTooltip: '삭제',
    keyPlaceholder: '키',
    valuePlaceholder: '값',
    save: '저장',
    cancel: '취소',
    noStorageEntries: '저장된 항목이 없습니다.',
    storageSearchPlaceholder: '키 또는 값으로 검색...',
    storageLoadFailed: '스토리지를 불러오지 못했습니다.',
    urlPlaceholder: 'URL 입력 (예: https://flutter.dev)',
    goTooltip: '이동',
    backTooltip: '뒤로',
    forwardTooltip: '앞으로',
    reloadTooltip: '새로고침',
    pageInfoTitle: '페이지 및 환경 정보',
    pageTitleLabel: '제목',
    pageUrlLabel: 'URL',
    readyStateLabel: '로드 상태',
    viewportLabel: '뷰포트',
    domNodesLabel: 'DOM 노드',
    loadTimeLabel: '로드 시간',
    userAgentLabel: 'User Agent',
    networkMonitoringDisabledTitle: '네트워크 모니터링이 꺼져 있습니다',
    networkMonitoringDisabledDescription:
        '활성화하면 이 웹뷰의 fetch / XHR 요청을 실시간으로 캡처합니다.',
    startMonitoring: '모니터링 시작',
    monitoringActive: '수집 중',
    noNetworkLogs: '캡처된 네트워크 요청이 아직 없습니다.',
    noMatchingRequests: '일치하는 요청이 없습니다.',
    networkSearchPlaceholder: 'URL, 메서드 또는 상태로 검색...',
    copyCurlTooltip: 'cURL 복사',
    slowBadge: 'SLOW',
    failedRequestsSummary: '실패',
    requestHeadersLabel: '요청 헤더',
    requestBodyLabel: '요청 본문',
    responseHeadersLabel: '응답 헤더',
    responseBodyLabel: '응답 본문',
    clearNetworkTooltip: '네트워크 지우기',
    stopMonitoring: '정지',
    autoStartLabel: '자동 시작',
    autoStartTooltip: '새 웹뷰 및 페이지 이동 시 네트워크 모니터링 자동 시작',
    parseLargeJsonLabel: 'JSON 펼치기',
    tabElements: '요소',
    inspectElementTooltip: '요소 선택',
    pickElement: '요소 선택',
    pickElementBannerText: '페이지에서 요소를 터치·드래그해 선택하세요',
    clearHighlightTooltip: '하이라이트 지우기',
    noElementSelected: '"요소 선택"을 눌러 페이지의 HTML 요소를 검사하세요.',
    boxModelTitle: '박스 모델',
    attributesTitle: '속성',
    computedStylesTitle: '계산된 스타일',
    styleSearchPlaceholder: '스타일 필터...',
    parentNodeLabel: '부모',
    childrenNodesLabel: '자식',
    useInConsoleLabel: r'콘솔에서 $0 사용',
    hideElement: '숨기기',
    showElement: '보이기',
    duplicateElement: '복제',
    deleteElement: '삭제',
    undoDelete: '되돌리기',
    editText: '텍스트 수정',
    addChildHtml: '+ HTML',
  );

  /// Japanese localization
  static const InAppWebViewInspectorLocalizations japanese =
      InAppWebViewInspectorLocalizations(
    activeWebView: 'アクティブWebView:',
    javascriptPlaceholder: 'JavaScriptを入力してください...',
    execute: '実行',
    history: '履歴',
    consoleOutput: 'コンソール出力',
    noHistory: '履歴がありません。',
    noWebViewAvailable: 'WebViewがありません',
    title: 'WebView Inspector',
    consoleLabel: 'コンソール:',
    minimizeTooltip: '最小化',
    mediumTooltip: '中サイズ',
    maximizeTooltip: '最大化',
    closeTooltip: 'インスペクターを隠す',
    clearConsoleTooltip: 'コンソールをクリア',
    loadingUrl: '読み込み中...',
    noUrl: 'URLなし',
    usageCountSuffix: '回',
    justNow: 'たった今',
    minutesAgoSuffix: '分前',
    hoursAgoSuffix: '時間前',
    daysAgoSuffix: '日前',
    filterAll: 'すべて',
    filterBookmarks: '保存済み',
    searchPlaceholder: 'ログを検索...',
    noLogs: 'コンソールログはまだありません。',
    noMatchingLogs: '一致するログがありません。',
    copied: 'コピーしました',
    copyTooltip: 'コピー',
    bookmarkTooltip: 'ブックマーク',
    searchTooltip: '検索',
    treeViewLabel: 'ツリー',
    rawViewLabel: 'Raw',
    tabConsole: 'コンソール',
    tabNetwork: 'ネットワーク',
    tabStorage: 'ストレージ',
    tabInfo: '情報',
    refreshTooltip: '更新',
    addEntryTooltip: '項目を追加',
    clearAllTooltip: 'すべて削除',
    editTooltip: '編集',
    deleteTooltip: '削除',
    keyPlaceholder: 'キー',
    valuePlaceholder: '値',
    save: '保存',
    cancel: 'キャンセル',
    noStorageEntries: '項目がありません。',
    storageSearchPlaceholder: 'キーまたは値で検索...',
    storageLoadFailed: 'ストレージの読み込みに失敗しました。',
    urlPlaceholder: 'URLを入力 (例: https://flutter.dev)',
    goTooltip: '移動',
    backTooltip: '戻る',
    forwardTooltip: '進む',
    reloadTooltip: '再読み込み',
    pageInfoTitle: 'ページ・環境情報',
    pageTitleLabel: 'タイトル',
    pageUrlLabel: 'URL',
    readyStateLabel: '読み込み状態',
    viewportLabel: 'ビューポート',
    domNodesLabel: 'DOMノード数',
    loadTimeLabel: '読み込み時間',
    userAgentLabel: 'User Agent',
    networkMonitoringDisabledTitle: 'ネットワーク監視はオフです',
    networkMonitoringDisabledDescription:
        '有効にすると、このWebViewの fetch / XHR リクエストをキャプチャします。',
    startMonitoring: '監視を開始',
    monitoringActive: '監視中',
    noNetworkLogs: 'キャプチャされたリクエストはまだありません。',
    noMatchingRequests: '一致するリクエストがありません。',
    networkSearchPlaceholder: 'URL・メソッド・ステータスで検索...',
    copyCurlTooltip: 'cURLをコピー',
    slowBadge: 'SLOW',
    failedRequestsSummary: 'エラー',
    requestHeadersLabel: 'リクエストヘッダー',
    requestBodyLabel: 'リクエストボディ',
    responseHeadersLabel: 'レスポンスヘッダー',
    responseBodyLabel: 'レスポンスボディ',
    clearNetworkTooltip: 'ネットワークをクリア',
    stopMonitoring: '停止',
    autoStartLabel: '自動開始',
    autoStartTooltip: '新しいWebViewやページ遷移時にネットワーク監視を自動開始',
    parseLargeJsonLabel: 'JSONを展開',
    tabElements: '要素',
    inspectElementTooltip: '要素を選択',
    pickElement: '要素を選択',
    pickElementBannerText: 'ページ上の要素をタッチ＆ドラッグで選択',
    clearHighlightTooltip: 'ハイライトを消去',
    noElementSelected: '「要素を選択」をタップしてページ上のHTML要素を検査します。',
    boxModelTitle: 'ボックスモデル',
    attributesTitle: '属性',
    computedStylesTitle: '計算済みスタイル',
    styleSearchPlaceholder: 'スタイルを絞り込み...',
    parentNodeLabel: '親',
    childrenNodesLabel: '子要素',
    useInConsoleLabel: r'コンソールで $0 を使う',
    hideElement: '非表示',
    showElement: '表示',
    duplicateElement: '複製',
    deleteElement: '削除',
    undoDelete: '元に戻す',
    editText: 'テキスト編集',
    addChildHtml: '+ HTML',
  );

  /// Spanish localization
  static const InAppWebViewInspectorLocalizations spanish =
      InAppWebViewInspectorLocalizations(
    activeWebView: 'WebView Activo:',
    javascriptPlaceholder: 'Ingrese JavaScript...',
    execute: 'Ejecutar',
    history: 'Historial',
    consoleOutput: 'Salida de Consola',
    noHistory: 'No hay historial disponible.',
    noWebViewAvailable: 'WebView no disponible',
    title: 'WebView Inspector',
    consoleLabel: 'Consola:',
    minimizeTooltip: 'Minimizar',
    mediumTooltip: 'Mediano',
    maximizeTooltip: 'Maximizar',
    closeTooltip: 'Ocultar Inspector',
    clearConsoleTooltip: 'Limpiar Consola',
    loadingUrl: 'Cargando...',
    noUrl: 'Sin URL',
    usageCountSuffix: 'x',
    justNow: 'Ahora mismo',
    minutesAgoSuffix: ' min',
    hoursAgoSuffix: ' h',
    daysAgoSuffix: ' d',
    filterAll: 'Todo',
    filterBookmarks: 'Guardados',
    searchPlaceholder: 'Buscar logs...',
    noLogs: 'Aún no hay logs.',
    noMatchingLogs: 'Sin resultados.',
    copied: 'Copiado',
    copyTooltip: 'Copiar',
    bookmarkTooltip: 'Marcador',
    searchTooltip: 'Buscar',
    treeViewLabel: 'Árbol',
    rawViewLabel: 'Texto',
    tabConsole: 'Consola',
    tabNetwork: 'Red',
    tabStorage: 'Almacen.',
    tabInfo: 'Info',
    refreshTooltip: 'Actualizar',
    addEntryTooltip: 'Añadir',
    clearAllTooltip: 'Borrar todo',
    editTooltip: 'Editar',
    deleteTooltip: 'Eliminar',
    keyPlaceholder: 'Clave',
    valuePlaceholder: 'Valor',
    save: 'Guardar',
    cancel: 'Cancelar',
    noStorageEntries: 'No hay entradas.',
    storageSearchPlaceholder: 'Filtrar por clave o valor...',
    storageLoadFailed: 'Error al cargar almacenamiento.',
    urlPlaceholder: 'Ingrese URL (ej. https://flutter.dev)',
    goTooltip: 'Ir',
    backTooltip: 'Atrás',
    forwardTooltip: 'Adelante',
    reloadTooltip: 'Recargar',
    pageInfoTitle: 'Página y Entorno',
    pageTitleLabel: 'Título',
    pageUrlLabel: 'URL',
    readyStateLabel: 'Estado',
    viewportLabel: 'Viewport',
    domNodesLabel: 'Nodos DOM',
    loadTimeLabel: 'Carga',
    userAgentLabel: 'User Agent',
    networkMonitoringDisabledTitle: 'Monitoreo de red desactivado',
    networkMonitoringDisabledDescription:
        'Activa para capturar peticiones fetch y XHR de este WebView.',
    startMonitoring: 'Iniciar monitoreo',
    monitoringActive: 'Activo',
    noNetworkLogs: 'Aún no hay peticiones capturadas.',
    noMatchingRequests: 'Sin peticiones coincidentes.',
    networkSearchPlaceholder: 'Filtrar por URL, método o estado...',
    copyCurlTooltip: 'Copiar cURL',
    slowBadge: 'LENTO',
    failedRequestsSummary: 'con error',
    requestHeadersLabel: 'Encabezados de solicitud',
    requestBodyLabel: 'Cuerpo de solicitud',
    responseHeadersLabel: 'Encabezados de respuesta',
    responseBodyLabel: 'Cuerpo de respuesta',
    clearNetworkTooltip: 'Limpiar red',
    stopMonitoring: 'Detener',
    autoStartLabel: 'Auto-inicio',
    autoStartTooltip:
        'Iniciar monitoreo automáticamente en nuevas WebViews y navegaciones',
    parseLargeJsonLabel: 'Analizar JSON',
    tabElements: 'Elementos',
    inspectElementTooltip: 'Inspeccionar elemento',
    pickElement: 'Elegir elemento',
    pickElementBannerText: 'Toca y arrastra en la página para inspeccionar',
    clearHighlightTooltip: 'Quitar resaltado',
    noElementSelected:
        'Toca "Elegir elemento" para inspeccionar cualquier elemento HTML.',
    boxModelTitle: 'Modelo de caja',
    attributesTitle: 'Atributos',
    computedStylesTitle: 'Estilos calculados',
    styleSearchPlaceholder: 'Filtrar estilos...',
    parentNodeLabel: 'Padre',
    childrenNodesLabel: 'Hijos',
    useInConsoleLabel: r'Usar $0 en Consola',
    hideElement: 'Ocultar',
    showElement: 'Mostrar',
    duplicateElement: 'Duplicar',
    deleteElement: 'Eliminar',
    undoDelete: 'Deshacer',
    editText: 'Editar texto',
    addChildHtml: '+ HTML',
  );

  /// French localization
  static const InAppWebViewInspectorLocalizations french =
      InAppWebViewInspectorLocalizations(
    activeWebView: 'WebView Active:',
    javascriptPlaceholder: 'Entrez du JavaScript...',
    execute: 'Exécuter',
    history: 'Historique',
    consoleOutput: 'Sortie Console',
    noHistory: 'Aucun historique disponible.',
    noWebViewAvailable: 'Aucune WebView disponible',
    title: 'WebView Inspector',
    consoleLabel: 'Console:',
    minimizeTooltip: 'Réduire',
    mediumTooltip: 'Moyen',
    maximizeTooltip: 'Agrandir',
    closeTooltip: 'Masquer l\'inspecteur',
    clearConsoleTooltip: 'Effacer la console',
    loadingUrl: 'Chargement...',
    noUrl: 'Aucune URL',
    usageCountSuffix: 'x',
    justNow: 'À l\'instant',
    minutesAgoSuffix: ' min',
    hoursAgoSuffix: ' h',
    daysAgoSuffix: ' j',
    filterAll: 'Tout',
    filterBookmarks: 'Favoris',
    searchPlaceholder: 'Rechercher...',
    noLogs: 'Aucun journal pour le moment.',
    noMatchingLogs: 'Aucun résultat.',
    copied: 'Copié',
    copyTooltip: 'Copier',
    bookmarkTooltip: 'Favori',
    searchTooltip: 'Rechercher',
    treeViewLabel: 'Arbre',
    rawViewLabel: 'Brut',
    tabConsole: 'Console',
    tabNetwork: 'Réseau',
    tabStorage: 'Stockage',
    tabInfo: 'Info',
    refreshTooltip: 'Actualiser',
    addEntryTooltip: 'Ajouter',
    clearAllTooltip: 'Tout effacer',
    editTooltip: 'Modifier',
    deleteTooltip: 'Supprimer',
    keyPlaceholder: 'Clé',
    valuePlaceholder: 'Valeur',
    save: 'Enregistrer',
    cancel: 'Annuler',
    noStorageEntries: 'Aucune entrée.',
    storageSearchPlaceholder: 'Filtrer par clé ou valeur...',
    storageLoadFailed: 'Échec du chargement du stockage.',
    urlPlaceholder: 'URL (ex. https://flutter.dev)',
    goTooltip: 'Aller',
    backTooltip: 'Retour',
    forwardTooltip: 'Avancer',
    reloadTooltip: 'Recharger',
    pageInfoTitle: 'Page et Environnement',
    pageTitleLabel: 'Titre',
    pageUrlLabel: 'URL',
    readyStateLabel: 'État',
    viewportLabel: 'Viewport',
    domNodesLabel: 'Nœuds DOM',
    loadTimeLabel: 'Temps',
    userAgentLabel: 'User Agent',
    networkMonitoringDisabledTitle: 'Surveillance réseau désactivée',
    networkMonitoringDisabledDescription:
        'Activez la capture des requêtes fetch et XHR pour cette WebView.',
    startMonitoring: 'Activer',
    monitoringActive: 'Actif',
    noNetworkLogs: 'Aucune requête capturée.',
    noMatchingRequests: 'Aucune requête correspondante.',
    networkSearchPlaceholder: 'Filtrer par URL, méthode ou statut...',
    copyCurlTooltip: 'Copier cURL',
    slowBadge: 'LENT',
    failedRequestsSummary: 'échecs',
    requestHeadersLabel: 'En-têtes de requête',
    requestBodyLabel: 'Corps de requête',
    responseHeadersLabel: 'En-têtes de réponse',
    responseBodyLabel: 'Corps de réponse',
    clearNetworkTooltip: 'Effacer le réseau',
    stopMonitoring: 'Arrêter',
    autoStartLabel: 'Auto',
    autoStartTooltip:
        'Démarrer automatiquement la surveillance sur les nouvelles WebViews',
    parseLargeJsonLabel: 'Analyser JSON',
    tabElements: 'Éléments',
    inspectElementTooltip: 'Inspecter un élément',
    pickElement: 'Choisir un élément',
    pickElementBannerText: 'Touchez et glissez sur la page pour inspecter',
    clearHighlightTooltip: 'Effacer la surbrillance',
    noElementSelected:
        'Appuyez sur « Choisir un élément » pour inspecter un élément HTML.',
    boxModelTitle: 'Modèle de boîte',
    attributesTitle: 'Attributs',
    computedStylesTitle: 'Styles calculés',
    styleSearchPlaceholder: 'Filtrer les styles...',
    parentNodeLabel: 'Parent',
    childrenNodesLabel: 'Enfants',
    useInConsoleLabel: r'Utiliser $0 en Console',
    hideElement: 'Masquer',
    showElement: 'Afficher',
    duplicateElement: 'Dupliquer',
    deleteElement: 'Supprimer',
    undoDelete: 'Annuler',
    editText: 'Modifier le texte',
    addChildHtml: '+ HTML',
  );

  /// German localization
  static const InAppWebViewInspectorLocalizations german =
      InAppWebViewInspectorLocalizations(
    activeWebView: 'Aktive WebView:',
    javascriptPlaceholder: 'JavaScript eingeben...',
    execute: 'Ausführen',
    history: 'Verlauf',
    consoleOutput: 'Konsolen-Ausgabe',
    noHistory: 'Kein Verlauf verfügbar.',
    noWebViewAvailable: 'Keine WebView verfügbar',
    title: 'WebView Inspector',
    consoleLabel: 'Konsole:',
    minimizeTooltip: 'Minimieren',
    mediumTooltip: 'Mittel',
    maximizeTooltip: 'Maximieren',
    closeTooltip: 'Inspektor ausblenden',
    clearConsoleTooltip: 'Konsole leeren',
    loadingUrl: 'Lädt...',
    noUrl: 'Keine URL',
    usageCountSuffix: 'x',
    justNow: 'Gerade eben',
    minutesAgoSuffix: ' Min.',
    hoursAgoSuffix: ' Std.',
    daysAgoSuffix: ' T.',
    filterAll: 'Alle',
    filterBookmarks: 'Gemerkt',
    searchPlaceholder: 'Logs durchsuchen...',
    noLogs: 'Noch keine Konsolen-Logs.',
    noMatchingLogs: 'Keine Treffer.',
    copied: 'Kopiert',
    copyTooltip: 'Kopieren',
    bookmarkTooltip: 'Lesezeichen',
    searchTooltip: 'Suchen',
    treeViewLabel: 'Baum',
    rawViewLabel: 'Roh',
    tabConsole: 'Konsole',
    tabNetwork: 'Netzwerk',
    tabStorage: 'Speicher',
    tabInfo: 'Info',
    refreshTooltip: 'Aktualisieren',
    addEntryTooltip: 'Hinzufügen',
    clearAllTooltip: 'Alle löschen',
    editTooltip: 'Bearbeiten',
    deleteTooltip: 'Löschen',
    keyPlaceholder: 'Schlüssel',
    valuePlaceholder: 'Wert',
    save: 'Speichern',
    cancel: 'Abbrechen',
    noStorageEntries: 'Keine Einträge.',
    storageSearchPlaceholder: 'Nach Schlüssel/Wert filtern...',
    storageLoadFailed: 'Speicher konnte nicht geladen werden.',
    urlPlaceholder: 'URL eingeben (z. B. https://flutter.dev)',
    goTooltip: 'Öffnen',
    backTooltip: 'Zurück',
    forwardTooltip: 'Vorwärts',
    reloadTooltip: 'Neu laden',
    pageInfoTitle: 'Seite & Umgebung',
    pageTitleLabel: 'Titel',
    pageUrlLabel: 'URL',
    readyStateLabel: 'Status',
    viewportLabel: 'Viewport',
    domNodesLabel: 'DOM-Knoten',
    loadTimeLabel: 'Ladezeit',
    userAgentLabel: 'User Agent',
    networkMonitoringDisabledTitle: 'Netzwerküberwachung aus',
    networkMonitoringDisabledDescription:
        'Aktivieren, um fetch- & XHR-Anfragen dieser WebView aufzuzeichnen.',
    startMonitoring: 'Starten',
    monitoringActive: 'Aktiv',
    noNetworkLogs: 'Noch keine Anfragen aufgezeichnet.',
    noMatchingRequests: 'Keine passenden Anfragen.',
    networkSearchPlaceholder: 'Nach URL, Methode oder Status filtern...',
    copyCurlTooltip: 'cURL kopieren',
    slowBadge: 'SLOW',
    failedRequestsSummary: 'fehlgeschlagen',
    requestHeadersLabel: 'Anfrage-Header',
    requestBodyLabel: 'Anfrage-Body',
    responseHeadersLabel: 'Antwort-Header',
    responseBodyLabel: 'Antwort-Body',
    clearNetworkTooltip: 'Netzwerk leeren',
    stopMonitoring: 'Stoppen',
    autoStartLabel: 'Auto-Start',
    autoStartTooltip:
        'Netzwerküberwachung bei neuen WebViews & Navigation automatisch starten',
    parseLargeJsonLabel: 'JSON parsen',
    tabElements: 'Elemente',
    inspectElementTooltip: 'Element untersuchen',
    pickElement: 'Element wählen',
    pickElementBannerText: 'Auf der Seite tippen & ziehen zum Prüfen',
    clearHighlightTooltip: 'Markierung entfernen',
    noElementSelected:
        'Tippe auf „Element wählen“, um ein HTML-Element zu prüfen.',
    boxModelTitle: 'Box-Modell',
    attributesTitle: 'Attribute',
    computedStylesTitle: 'Berechnete Stile',
    styleSearchPlaceholder: 'Stile filtern...',
    parentNodeLabel: 'Eltern',
    childrenNodesLabel: 'Kinder',
    useInConsoleLabel: r'$0 in Konsole nutzen',
    hideElement: 'Ausblenden',
    showElement: 'Einblenden',
    duplicateElement: 'Duplizieren',
    deleteElement: 'Löschen',
    undoDelete: 'Rückgängig',
    editText: 'Text bearbeiten',
    addChildHtml: '+ HTML',
  );

  /// Chinese Simplified localization
  static const InAppWebViewInspectorLocalizations chineseSimplified =
      InAppWebViewInspectorLocalizations(
    activeWebView: '活动WebView:',
    javascriptPlaceholder: '输入JavaScript...',
    execute: '执行',
    history: '历史记录',
    consoleOutput: '控制台输出',
    noHistory: '没有历史记录。',
    noWebViewAvailable: '没有可用的WebView',
    title: 'WebView Inspector',
    consoleLabel: '控制台:',
    minimizeTooltip: '最小化',
    mediumTooltip: '中等',
    maximizeTooltip: '最大化',
    closeTooltip: '隐藏检查器',
    clearConsoleTooltip: '清空控制台',
    loadingUrl: '加载中...',
    noUrl: '无URL',
    usageCountSuffix: '次',
    justNow: '刚刚',
    minutesAgoSuffix: '分钟前',
    hoursAgoSuffix: '小时前',
    daysAgoSuffix: '天前',
    filterAll: '全部',
    filterBookmarks: '收藏',
    searchPlaceholder: '搜索日志...',
    noLogs: '暂无控制台日志。',
    noMatchingLogs: '没有匹配的日志。',
    copied: '已复制',
    copyTooltip: '复制',
    bookmarkTooltip: '收藏',
    searchTooltip: '搜索',
    treeViewLabel: '树形',
    rawViewLabel: '原文',
    tabConsole: '控制台',
    tabNetwork: '网络',
    tabStorage: '存储',
    tabInfo: '信息',
    refreshTooltip: '刷新',
    addEntryTooltip: '新增项',
    clearAllTooltip: '全部清空',
    editTooltip: '编辑',
    deleteTooltip: '删除',
    keyPlaceholder: '键',
    valuePlaceholder: '值',
    save: '保存',
    cancel: '取消',
    noStorageEntries: '暂无数据项。',
    storageSearchPlaceholder: '按键或值筛选...',
    storageLoadFailed: '加载存储失败。',
    urlPlaceholder: '输入 URL (例如 https://flutter.dev)',
    goTooltip: '前往',
    backTooltip: '后退',
    forwardTooltip: '前进',
    reloadTooltip: '重新加载',
    pageInfoTitle: '页面与环境信息',
    pageTitleLabel: '标题',
    pageUrlLabel: 'URL',
    readyStateLabel: '加载状态',
    viewportLabel: '视口',
    domNodesLabel: 'DOM 节点',
    loadTimeLabel: '加载耗时',
    userAgentLabel: 'User Agent',
    networkMonitoringDisabledTitle: '网络监控未开启',
    networkMonitoringDisabledDescription: '按需开启以捕获此 WebView 的 fetch 与 XHR 请求。',
    startMonitoring: '开启监控',
    monitoringActive: '监控中',
    noNetworkLogs: '暂未捕获到网络请求。',
    noMatchingRequests: '没有匹配的请求。',
    networkSearchPlaceholder: '按 URL、方法或状态筛选...',
    copyCurlTooltip: '复制 cURL',
    slowBadge: '慢',
    failedRequestsSummary: '失败',
    requestHeadersLabel: '请求头',
    requestBodyLabel: '请求体',
    responseHeadersLabel: '响应头',
    responseBodyLabel: '响应体',
    clearNetworkTooltip: '清空网络记录',
    stopMonitoring: '停止',
    autoStartLabel: '自动开启',
    autoStartTooltip: '新建 WebView 和页面跳转时自动开启网络监控',
    parseLargeJsonLabel: '解析 JSON',
    tabElements: '元素',
    inspectElementTooltip: '检查元素',
    pickElement: '选择元素',
    pickElementBannerText: '在页面上触摸并拖动以检查元素',
    clearHighlightTooltip: '清除高亮',
    noElementSelected: '点击“选择元素”以检查页面上的任意 HTML 元素。',
    boxModelTitle: '盒模型',
    attributesTitle: '属性',
    computedStylesTitle: '计算样式',
    styleSearchPlaceholder: '过滤样式...',
    parentNodeLabel: '父级',
    childrenNodesLabel: '子元素',
    useInConsoleLabel: r'在控制台使用 $0',
    hideElement: '隐藏',
    showElement: '显示',
    duplicateElement: '复制',
    deleteElement: '删除',
    undoDelete: '撤销',
    editText: '编辑文本',
    addChildHtml: '+ HTML',
  );

  /// Portuguese localization
  static const InAppWebViewInspectorLocalizations portuguese =
      InAppWebViewInspectorLocalizations(
    activeWebView: 'WebView Ativa:',
    javascriptPlaceholder: 'Digite JavaScript...',
    execute: 'Executar',
    history: 'Histórico',
    consoleOutput: 'Saída do Console',
    noHistory: 'Nenhum histórico disponível.',
    noWebViewAvailable: 'WebView não disponível',
    title: 'WebView Inspector',
    consoleLabel: 'Console:',
    minimizeTooltip: 'Minimizar',
    mediumTooltip: 'Médio',
    maximizeTooltip: 'Maximizar',
    closeTooltip: 'Ocultar Inspetor',
    clearConsoleTooltip: 'Limpar Console',
    loadingUrl: 'Carregando...',
    noUrl: 'Sem URL',
    usageCountSuffix: 'x',
    justNow: 'Agora mesmo',
    minutesAgoSuffix: ' min',
    hoursAgoSuffix: ' h',
    daysAgoSuffix: ' d',
    filterAll: 'Todos',
    filterBookmarks: 'Salvos',
    searchPlaceholder: 'Buscar logs...',
    noLogs: 'Nenhum log no console ainda.',
    noMatchingLogs: 'Nenhum log correspondente.',
    copied: 'Copiado',
    copyTooltip: 'Copiar',
    bookmarkTooltip: 'Favoritar',
    searchTooltip: 'Buscar',
    treeViewLabel: 'Árvore',
    rawViewLabel: 'Bruto',
    tabConsole: 'Console',
    tabNetwork: 'Rede',
    tabStorage: 'Storage',
    tabInfo: 'Info',
    refreshTooltip: 'Atualizar',
    addEntryTooltip: 'Adicionar',
    clearAllTooltip: 'Limpar tudo',
    editTooltip: 'Editar',
    deleteTooltip: 'Excluir',
    keyPlaceholder: 'Chave',
    valuePlaceholder: 'Valor',
    save: 'Salvar',
    cancel: 'Cancelar',
    noStorageEntries: 'Nenhuma entrada.',
    storageSearchPlaceholder: 'Filtrar por chave ou valor...',
    storageLoadFailed: 'Falha ao carregar storage.',
    urlPlaceholder: 'Digite a URL (ex. https://flutter.dev)',
    goTooltip: 'Ir',
    backTooltip: 'Voltar',
    forwardTooltip: 'Avançar',
    reloadTooltip: 'Recarregar',
    pageInfoTitle: 'Página e Ambiente',
    pageTitleLabel: 'Título',
    pageUrlLabel: 'URL',
    readyStateLabel: 'Estado',
    viewportLabel: 'Viewport',
    domNodesLabel: 'Nós DOM',
    loadTimeLabel: 'Carregamento',
    userAgentLabel: 'User Agent',
    networkMonitoringDisabledTitle: 'Monitoramento de rede desligado',
    networkMonitoringDisabledDescription:
        'Ative para capturar requisições fetch e XHR desta WebView.',
    startMonitoring: 'Iniciar',
    monitoringActive: 'Ativo',
    noNetworkLogs: 'Nenhuma requisição capturada ainda.',
    noMatchingRequests: 'Nenhuma requisição correspondente.',
    networkSearchPlaceholder: 'Filtrar por URL, método ou status...',
    copyCurlTooltip: 'Copiar cURL',
    slowBadge: 'LENTO',
    failedRequestsSummary: 'com erro',
    requestHeadersLabel: 'Cabeçalhos da requisição',
    requestBodyLabel: 'Corpo da requisição',
    responseHeadersLabel: 'Cabeçalhos da resposta',
    responseBodyLabel: 'Corpo da resposta',
    clearNetworkTooltip: 'Limpar rede',
    stopMonitoring: 'Parar',
    autoStartLabel: 'Auto-iniciar',
    autoStartTooltip:
        'Iniciar monitoramento automaticamente em novas WebViews e navegações',
    parseLargeJsonLabel: 'Analisar JSON',
    tabElements: 'Elementos',
    inspectElementTooltip: 'Inspecionar elemento',
    pickElement: 'Escolher elemento',
    pickElementBannerText: 'Toque e arraste na página para inspecionar',
    clearHighlightTooltip: 'Limpar destaque',
    noElementSelected:
        'Toque em "Escolher elemento" para inspecionar qualquer elemento HTML.',
    boxModelTitle: 'Modelo de caixa',
    attributesTitle: 'Atributos',
    computedStylesTitle: 'Estilos computados',
    styleSearchPlaceholder: 'Filtrar estilos...',
    parentNodeLabel: 'Pai',
    childrenNodesLabel: 'Filhos',
    useInConsoleLabel: r'Usar $0 no Console',
    hideElement: 'Ocultar',
    showElement: 'Mostrar',
    duplicateElement: 'Duplicar',
    deleteElement: 'Excluir',
    undoDelete: 'Desfazer',
    editText: 'Editar texto',
    addChildHtml: '+ HTML',
  );

  /// Supported language codes mapped to their built-in localization presets.
  static const Map<String, InAppWebViewInspectorLocalizations>
      supportedPresets = <String, InAppWebViewInspectorLocalizations>{
    'en': english,
    'ko': korean,
    'ja': japanese,
    'es': spanish,
    'fr': french,
    'de': german,
    'zh': chineseSimplified,
    'pt': portuguese,
  };

  /// Get localization by [Locale].
  static InAppWebViewInspectorLocalizations fromLocale(Locale locale) {
    return getByLanguageCode(locale.toLanguageTag());
  }

  /// Resolves localization automatically from the current platform locale.
  ///
  /// Falls back to [english] if the platform binding is not yet initialized or
  /// the locale language is unsupported.
  static InAppWebViewInspectorLocalizations fromPlatformLocale() {
    try {
      final locale = WidgetsBinding.instance.platformDispatcher.locale;
      return fromLocale(locale);
    } catch (_) {
      return english;
    }
  }

  /// Resolves localization from the ambient [Localizations] locale of [context],
  /// falling back to [fromPlatformLocale].
  static InAppWebViewInspectorLocalizations fromContext(BuildContext context) {
    final locale = Localizations.maybeLocaleOf(context);
    if (locale != null) {
      return fromLocale(locale);
    }
    return fromPlatformLocale();
  }

  /// Get localization by language code or BCP-47 locale tag (e.g., `ko`, `ko_KR`, `ko-KR`, `zh-Hans-CN`).
  static InAppWebViewInspectorLocalizations getByLanguageCode(
    String languageCode,
  ) {
    final primarySubtag =
        languageCode.trim().toLowerCase().split(RegExp(r'[-_]')).first;

    switch (primarySubtag) {
      case 'ko':
        return korean;
      case 'ja':
        return japanese;
      case 'es':
        return spanish;
      case 'fr':
        return french;
      case 'de':
        return german;
      case 'zh':
        return chineseSimplified;
      case 'pt':
        return portuguese;
      case 'en':
      default:
        return english;
    }
  }
}

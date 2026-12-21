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
  );

  /// Get localization by language code or BCP-47 locale tag (e.g., `ko`, `ko_KR`, `ko-KR`, `zh-Hans-CN`).
  static InAppWebViewInspectorLocalizations getByLanguageCode(
      String languageCode) {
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

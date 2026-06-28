/// 导航 API
/// 提供小程序页面导航功能
class NavigationAPI {
  final List<String> _pageStack = [];
  final Map<String, Map<String, dynamic>> _pageParams = {};
  
  /// 导航到页面
  Future<bool> navigateTo({
    required String url,
    Map<String, dynamic>? params,
  }) async {
    _pageStack.add(url);
    if (params != null) {
      _pageParams[url] = params;
    }
    return true;
  }
  
  /// 关闭当前页面，跳转到应用内的某个页面
  Future<bool> redirectTo({
    required String url,
    Map<String, dynamic>? params,
  }) async {
    if (_pageStack.isNotEmpty) {
      _pageStack.removeLast();
    }
    _pageStack.add(url);
    if (params != null) {
      _pageParams[url] = params;
    }
    return true;
  }
  
  /// 关闭当前页面，返回上一页面或多级页面
  Future<bool> navigateBack({
    int delta = 1,
  }) async {
    for (var i = 0; i < delta && _pageStack.isNotEmpty; i++) {
      final page = _pageStack.removeLast();
      _pageParams.remove(page);
    }
    return true;
  }
  
  /// 关闭所有页面，打开到应用内的某个页面
  Future<bool> reLaunch({
    required String url,
    Map<String, dynamic>? params,
  }) async {
    _pageStack.clear();
    _pageParams.clear();
    _pageStack.add(url);
    if (params != null) {
      _pageParams[url] = params;
    }
    return true;
  }
  
  /// 跳转到 tabBar 页面
  Future<bool> switchTab({
    required String url,
    Map<String, dynamic>? params,
  }) async {
    // 清理页面栈，只保留 tabBar 页面
    final tabBarPages = _getTabBarPages();
    _pageStack.clear();
    _pageStack.addAll(tabBarPages);
    
    if (!tabBarPages.contains(url)) {
      _pageStack.add(url);
    }
    
    if (params != null) {
      _pageParams[url] = params;
    }
    return true;
  }
  
  /// 获取当前页面路径
  String? getCurrentPage() {
    if (_pageStack.isEmpty) return null;
    return _pageStack.last;
  }
  
  /// 获取当前页面参数
  Map<String, dynamic>? getCurrentPageParams() {
    final page = getCurrentPage();
    if (page == null) return null;
    return _pageParams[page];
  }
  
  /// 获取页面栈
  List<String> getPageStack() {
    return List.unmodifiable(_pageStack);
  }
  
  /// 获取页面参数
  Map<String, dynamic>? getPageParams(String url) {
    return _pageParams[url];
  }
  
  /// 设置页面栈
  void setPageStack(List<String> pages) {
    _pageStack.clear();
    _pageStack.addAll(pages);
  }
  
  /// 清空页面栈
  void clearPageStack() {
    _pageStack.clear();
    _pageParams.clear();
  }
  
  /// 获取 TabBar 页面列表
  List<String> _getTabBarPages() {
    // 从配置中获取 TabBar 页面
    return [];
  }
  
  /// 检查是否为 TabBar 页面
  bool isTabBarPage(String url) {
    final tabBarPages = _getTabBarPages();
    return tabBarPages.contains(url);
  }
  
  /// 预加载页面
  Future<void> preloadPage(String url) async {
    // 预加载页面资源
  }
  
  /// 获取页面信息
  Future<Map<String, dynamic>> getPageInfo(String url) async {
    return {
      'url': url,
      'params': _pageParams[url],
      'index': _pageStack.indexOf(url),
    };
  }
}

/// 页面路径工具
class PagePathUtils {
  /// 构建页面路径
  static String buildPath(String page, {Map<String, dynamic>? params}) {
    if (params == null || params.isEmpty) {
      return page;
    }
    
    final queryString = params.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value.toString())}')
        .join('&');
    
    return '$page?$queryString';
  }
  
  /// 解析页面路径
  static Map<String, String> parsePath(String path) {
    final uri = Uri.parse(path);
    return {
      'path': uri.path,
      'query': uri.query,
    };
  }
  
  /// 解析查询参数
  static Map<String, String> parseQuery(String query) {
    final params = <String, String>{};
    for (final pair in query.split('&')) {
      final parts = pair.split('=');
      if (parts.length == 2) {
        params[parts[0]] = Uri.decodeComponent(parts[1]);
      }
    }
    return params;
  }
}

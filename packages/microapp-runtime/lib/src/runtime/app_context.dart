import '../api/storage_api.dart';
import '../api/ui_api.dart';
import '../api/navigation_api.dart';
import '../api/network_api.dart';
import '../api/system_api.dart';
import '../js_engine/js_engine.dart';

/// App 上下文
/// 整个小程序的全局上下文
class AppContext {
  /// App 实例 ID
  final String id;
  
  /// App 配置
  final Map<String, dynamic> config;
  
  /// 全局数据
  final Map<String, dynamic> globalData = {};
  
  /// 全局样式
  final Map<String, Map<String, dynamic>> globalStyles = {};
  
  /// App 级别 API
  final StorageAPI storage;
  final UIAPI ui;
  final NavigationAPI navigation;
  final NetworkAPI network;
  final SystemAPI system;
  
  /// JS 引擎
  final JsEngine jsEngine;
  
  /// App 生命周期状态
  AppLifecycleState lifecycleState = AppLifecycleState.resumed;
  
  /// App 事件处理器
  final Map<String, Function> _appHandlers = {};
  
  AppContext({
    required this.id,
    this.config = const {},
    JsEngine? jsEngine,
  })  : storage = StorageAPI(),
        ui = UIAPI(),
        navigation = NavigationAPI(),
        network = NetworkAPI(),
        system = SystemAPI(),
        jsEngine = jsEngine ?? QuickJsEngine();
  
  /// 初始化 App
  Future<void> initialize() async {
    await jsEngine.initialize();
    _registerGlobalAPIs();
    _executeAppScript();
  }
  
  /// 注册全局 API
  void _registerGlobalAPIs() {
    // 注册存储 API
    jsEngine.setGlobalProperty('wx.setStorage', storage.setStorage);
    jsEngine.setGlobalProperty('wx.getStorage', storage.getStorage);
    jsEngine.setGlobalProperty('wx.getStorageInfo', storage.getStorageInfo);
    jsEngine.setGlobalProperty('wx.removeStorage', storage.removeStorage);
    jsEngine.setGlobalProperty('wx.clearStorage', storage.clearStorage);
    
    // 注册导航 API
    jsEngine.setGlobalProperty('wx.navigateTo', navigation.navigateTo);
    jsEngine.setGlobalProperty('wx.redirectTo', navigation.redirectTo);
    jsEngine.setGlobalProperty('wx.navigateBack', navigation.navigateBack);
    jsEngine.setGlobalProperty('wx.reLaunch', navigation.reLaunch);
    jsEngine.setGlobalProperty('wx.switchTab', navigation.switchTab);
    
    // 注册网络 API
    jsEngine.setGlobalProperty('wx.request', network.request);
    jsEngine.setGlobalProperty('wx.downloadFile', network.downloadFile);
    jsEngine.setGlobalProperty('wx.uploadFile', network.uploadFile);
    
    // 注册系统 API
    jsEngine.setGlobalProperty('wx.getSystemInfo', system.getSystemInfo);
    jsEngine.setGlobalProperty('wx.getDeviceInfo', system.getDeviceInfo);
    jsEngine.setGlobalProperty('wx.getNetworkType', system.getNetworkType);
    jsEngine.setGlobalProperty('wx.getClipboardData', system.getClipboardData);
    jsEngine.setGlobalProperty('wx.setClipboardData', system.setClipboardData);
    jsEngine.setGlobalProperty('wx.makePhoneCall', system.makePhoneCall);
  }
  
  /// 执行 App 脚本
  void _executeAppScript() {
    // 执行 App.js
  }
  
  /// 设置全局数据
  void setGlobalData(String key, dynamic value) {
    globalData[key] = value;
  }
  
  /// 获取全局数据
  dynamic getGlobalData(String key) {
    return globalData[key];
  }
  
  /// 设置全局样式
  void setGlobalStyle(String selector, Map<String, dynamic> style) {
    globalStyles[selector] = style;
  }
  
  /// 获取全局样式
  Map<String, dynamic>? getGlobalStyle(String selector) {
    return globalStyles[selector];
  }
  
  /// 注册 App 事件处理
  void on(String event, Function handler) {
    _appHandlers[event] = handler;
  }
  
  /// 触发 App 事件
  void emit(String event, [dynamic data]) {
    final handler = _appHandlers[event];
    if (handler != null) {
      handler(data);
    }
  }
  
  /// 生命周期钩子：onLaunch
  void onLaunch() {
    emit('launch');
  }
  
  /// 生命周期钩子：onShow
  void onShow() {
    lifecycleState = AppLifecycleState.resumed;
    emit('show');
  }
  
  /// 生命周期钩子：onHide
  void onHide() {
    lifecycleState = AppLifecycleState.paused;
    emit('hide');
  }
  
  /// 生命周期钩子：onError
  void onError(String error) {
    emit('error', error);
  }
  
  /// 生命周期钩子：onPageNotFound
  void onPageNotFound(String page) {
    emit('pageNotFound', page);
  }
  
  /// 清理资源
  Future<void> dispose() async {
    await jsEngine.dispose();
    _appHandlers.clear();
    globalData.clear();
    globalStyles.clear();
  }
}

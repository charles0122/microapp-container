import 'package:flutter/material.dart';
import 'js_engine/js_engine.dart';
import 'js_engine/quickjs_engine.dart';
import 'rendering/wxml_parser.dart';
import 'rendering/component_mapper.dart';
import 'rendering/data_binding.dart';
import 'rendering/event_dispatcher.dart';
import 'rendering/virtual_dom.dart';
import 'api/storage_api.dart';
import 'api/navigation_api.dart';

/// MicroApp Runtime
/// 小程序运行时引擎核心类
class MicroAppRuntime {
  /// 小程序 ID
  final String appId;

  /// 小程序名称
  final String appName;

  /// 是否为调试模式
  final bool debug;

  /// JS 引擎
  late final QuickJsEngine _jsEngine;

  /// WXML 解析器
  late final WxmlParser _wxmlParser;

  /// 数据绑定引擎
  late final DataBindingEngine _dataBinding;

  /// 事件分发器
  late final EventDispatcher _eventDispatcher;

  /// 存储 API
  late final StorageAPI _storageAPI;

  /// 导航 API
  late final NavigationAPI _navigationAPI;

  /// 应用数据
  Map<String, dynamic> _appData = {};

  /// 应用配置
  Map<String, dynamic> _config = {};

  /// 页面数据
  final Map<String, Map<String, dynamic>> _pageData = {};

  /// 是否已初始化
  bool _initialized = false;

  /// 是否已销毁
  bool _disposed = false;

  /// 构造函数
  MicroAppRuntime({
    required this.appId,
    required this.appName,
    this.debug = false,
  });

  /// 初始化运行时
  Future<void> initialize() async {
    if (_initialized) {
      print('[MicroAppRuntime] Already initialized');
      return;
    }

    if (_disposed) {
      throw StateError('MicroAppRuntime has been disposed');
    }

    print('[MicroAppRuntime] Initializing for app: $appName ($appId)');

    // 初始化 JS 引擎
    _jsEngine = QuickJsEngine();
    await _jsEngine.initialize();

    // 初始化解析器
    _wxmlParser = WxmlParser();

    // 初始化数据绑定引擎
    _dataBinding = DataBindingEngine();

    // 初始化事件分发器
    _eventDispatcher = EventDispatcher();

    // 初始化存储 API
    _storageAPI = StorageAPI();

    // 初始化导航 API
    _navigationAPI = NavigationAPI();

    // 注册内置对象
    await _registerBuiltins();

    // 注册 API
    await _registerAPIs();

    _initialized = true;
    print('[MicroAppRuntime] Initialized successfully');
  }

  /// 注册内置对象
  Future<void> _registerBuiltins() async {
    // 注册 console
    await _jsEngine.setGlobalProperty('console', {
      'log': (dynamic args) {
        final message = _formatConsoleArgs(args);
        print('[JS] $message');
      },
      'warn': (dynamic args) {
        final message = _formatConsoleArgs(args);
        debug ? print('[JS WARN] $message') : null;
      },
      'error': (dynamic args) {
        final message = _formatConsoleArgs(args);
        print('[JS ERROR] $message');
      },
    });

    // 注册 wx 对象（微信小程序 API）
    await _jsEngine.setGlobalProperty('wx', {
      // 存储 API
      'setStorage': (String key, dynamic data) => _storageAPI.setStorage(key: key, data: data),
      'getStorage': (String key) => _storageAPI.getStorage(key),
      'getStorageSync': (String key) => _storageAPI.getStorageSync(key),
      'removeStorage': (String key) => _storageAPI.removeStorage(key),
      'clearStorage': () => _storageAPI.clearStorage(),
      'getStorageInfo': () => _storageAPI.getStorageInfo(),

      // 导航 API
      'navigateTo': (String url, Map<String, dynamic>? params) =>
          _navigationAPI.navigateTo(url: url, params: params),
      'redirectTo': (String url, Map<String, dynamic>? params) =>
          _navigationAPI.redirectTo(url: url, params: params),
      'navigateBack': (int delta) => _navigationAPI.navigateBack(delta: delta),
      'reLaunch': (String url, Map<String, dynamic>? params) =>
          _navigationAPI.reLaunch(url: url, params: params),
      'switchTab': (String url, Map<String, dynamic>? params) =>
          _navigationAPI.switchTab(url: url, params: params),

      // 显示 API
      'showToast': (Map<String, dynamic> options) => _showToast(options),
      'showModal': (Map<String, dynamic> options) => _showModal(options),
      'showLoading': (Map<String, dynamic> options) => _showLoading(options),
      'hideLoading': () => _hideLoading(),
      'showActionSheet': (Map<String, dynamic> options) => _showActionSheet(options),
    });

    // 注册 Page
    await _jsEngine.setGlobalProperty('Page', (Map<String, dynamic> config) {
      return _registerPage(config);
    });

    // 注册 App
    await _jsEngine.setGlobalProperty('App', (Map<String, dynamic> config) {
      return _registerApp(config);
    });

    print('[MicroAppRuntime] Built-in objects registered');
  }

  /// 注册 API
  Future<void> _registerAPIs() async {
    // 注册更多 API...
  }

  /// 注册页面
  Map<String, dynamic> _registerPage(Map<String, dynamic> config) {
    final pageInstance = <String, dynamic>{
      'data': config['data'] ?? {},
      'setData': (Map<String, dynamic> newData) {
        _mergeData(pageInstance['data'] as Map<String, dynamic>, newData);
        // 触发 UI 更新
        _onDataChanged();
      },
    };

    // 执行 onLoad
    if (config['onLoad'] != null) {
      Function.apply(config['onLoad'], []);
    }

    // 执行 onReady
    if (config['onReady'] != null) {
      Function.apply(config['onReady'], []);
    }

    return pageInstance;
  }

  /// 注册应用
  Map<String, dynamic> _registerApp(Map<String, dynamic> config) {
    final appInstance = <String, dynamic>{
      'globalData': config['globalData'] ?? {},
    };

    // 执行 onLaunch
    if (config['onLaunch'] != null) {
      Function.apply(config['onLaunch'], []);
    }

    return appInstance;
  }

  /// 合并数据
  void _mergeData(Map<String, dynamic> target, Map<String, dynamic> source) {
    for (final key in source.keys) {
      if (source[key] is Map && target[key] is Map) {
        _mergeData(
          target[key] as Map<String, dynamic>,
          source[key] as Map<String, dynamic>,
        );
      } else {
        target[key] = source[key];
      }
    }
  }

  /// 数据变化回调
  void _onDataChanged() {
    // 通知所有监听器
  }

  /// 设置应用数据
  Future<void> setData(Map<String, dynamic> data) async {
    if (!_initialized) {
      throw StateError('MicroAppRuntime not initialized');
    }

    _appData = data;

    // 同步到 JS 引擎
    await _jsEngine.setGlobalProperty('data', data);
  }

  /// 获取应用数据
  Map<String, dynamic> get data => Map<String, dynamic>.from(_appData);

  /// 设置配置
  Future<void> setConfig(Map<String, dynamic> config) async {
    _config = config;
  }

  /// 获取配置
  Map<String, dynamic> get config => Map<String, dynamic>.from(_config);

  /// 执行 JavaScript 代码
  Future<JsResult> evaluate(String code, {String? sourceName}) async {
    if (!_initialized) {
      return JsResult.error('MicroAppRuntime not initialized');
    }

    return await _jsEngine.evaluate(code, sourceName: sourceName);
  }

  /// 解析 WXML
  WxmlNode parseWxml(String wxml) {
    return _wxmlParser.parse(wxml);
  }

  /// 渲染 WXML 为 Widget
  Widget renderWxml(String wxml, {
    Map<String, dynamic>? pageData,
    Function(String event, Map<String, dynamic>? data)? onEvent,
  }) {
    // 解析 WXML
    final root = parseWxml(wxml);

    // 获取组件映射器
    final mapper = ComponentMapperRegistry.get(root.tag);
    if (mapper == null) {
      return const Text('Unknown component: ${this}');
    }

    // 渲染组件
    return mapper.mapToWidget(
      VNode.fromWxml(root),
      null as BuildContext,
      pageData: pageData ?? _appData,
      onEvent: onEvent,
    );
  }

  /// 销毁运行时
  Future<void> dispose() async {
    if (_disposed) return;

    print('[MicroAppRuntime] Disposing...');

    // 销毁 JS 引擎
    await _jsEngine.dispose();

    // 清理数据
    _appData.clear();
    _config.clear();
    _pageData.clear();

    _disposed = true;
    _initialized = false;

    print('[MicroAppRuntime] Disposed successfully');
  }

  /// 格式化控制台参数
  String _formatConsoleArgs(dynamic args) {
    if (args == null) return 'null';
    if (args is String) return args;
    if (args is List) {
      return args.map((e) => e?.toString() ?? 'null').join(' ');
    }
    return args.toString();
  }

  // 显示 API 实现（简化版）
  Future<void> _showToast(Map<String, dynamic> options) async {
    debug ? print('[Toast] ${options['title']}') : null;
  }

  Future<Map<String, dynamic>> _showModal(Map<String, dynamic> options) async {
    debug ? print('[Modal] ${options['title']}') : null;
    return {'confirm': true};
  }

  Future<void> _showLoading(Map<String, dynamic> options) async {
    debug ? print('[Loading] ${options['title']}') : null;
  }

  Future<void> _hideLoading() async {
    debug ? print('[Loading] Hide') : null;
  }

  Future<Map<String, dynamic>> _showActionSheet(Map<String, dynamic> options) async {
    debug ? print('[ActionSheet] ${options['itemList']}') : null;
    return {'tapIndex': 0};
  }
}

/// 扩展 WxmlNode 到 VNode
extension WxmlNodeToVNode on WxmlNode {
  VNode toVNode() {
    return VNode.element(
      type,
      attrs: attributes,
      children: children.map((child) => child.toVNode()).toList(),
    );
  }
}

/// 全局 MicroAppRuntime 实例管理
class MicroAppRuntimeManager {
  static final Map<String, MicroAppRuntime> _runtimes = {};

  /// 创建运行时
  static Future<MicroAppRuntime> create({
    required String appId,
    required String appName,
    bool debug = false,
  }) async {
    if (_runtimes.containsKey(appId)) {
      return _runtimes[appId]!;
    }

    final runtime = MicroAppRuntime(
      appId: appId,
      appName: appName,
      debug: debug,
    );

    await runtime.initialize();
    _runtimes[appId] = runtime;

    return runtime;
  }

  /// 获取运行时
  static MicroAppRuntime? get(String appId) {
    return _runtimes[appId];
  }

  /// 销毁运行时
  static Future<void> destroy(String appId) async {
    final runtime = _runtimes[appId];
    if (runtime != null) {
      await runtime.dispose();
      _runtimes.remove(appId);
    }
  }

  /// 销毁所有运行时
  static Future<void> destroyAll() async {
    for (final runtime in _runtimes.values) {
      await runtime.dispose();
    }
    _runtimes.clear();
  }
}

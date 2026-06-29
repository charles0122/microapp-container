import 'package:flutter/foundation.dart';
import '../js_engine/js_engine.dart';
import '../rendering/wxml_parser.dart';
import '../rendering/component_mapper.dart';

/// 页面上下文
/// 管理页面的数据、生命周期和渲染
class PageContext {
  /// 页面 ID
  final String pagePath;

  /// 页面名称
  final String pageName;

  /// WXML 内容
  final String wxml;

  /// WXSS 内容
  final String wxss;

  /// JSON 配置
  final Map<String, dynamic> json;

  /// JS 引擎
  final QuickJsEngine jsEngine;

  /// 页面数据
  Map<String, dynamic> _data = {};

  /// 页面实例
  dynamic _pageInstance;

  /// 是否已加载
  bool _loaded = false;

  /// 生命周期状态
  bool _onLoadCalled = false;
  bool _onReadyCalled = false;
  bool _onShowCalled = false;
  bool _onHideCalled = false;

  /// 数据变化监听器
  final List<VoidCallback> _dataListeners = [];

  /// WXML 解析器
  final WxmlParser _wxmlParser = WxmlParser();

  /// 构造函数
  PageContext({
    required this.pagePath,
    required this.pageName,
    required this.wxml,
    required this.wxss,
    required this.jsEngine,
    this.json = const {},
  });

  /// 初始化页面
  Future<void> initialize() async {
    if (_loaded) return;

    // 初始化 JS 引擎
    await jsEngine.initialize();

    // 注册页面实例
    _pageInstance = _createPageInstance();
    await jsEngine.setGlobalProperty('Page', (Map<String, dynamic> config) {
      return _registerPage(config);
    });

    // 注册 App
    await jsEngine.setGlobalProperty('getApp', () => _getApp());

    _loaded = true;
  }

  /// 创建页面实例
  dynamic _createPageInstance() {
    return PageInstance(this);
  }

  /// 注册页面配置
  dynamic _registerPage(Map<String, dynamic> config) {
    // 获取生命周期方法
    final onLoad = config['onLoad'];
    final onShow = config['onShow'];
    final onReady = config['onReady'];
    final onHide = config['onHide'];
    final onUnload = config['onUnload'];

    // 获取初始数据
    if (config.containsKey('data')) {
      _data = Map<String, dynamic>.from(config['data']);
    }

    // 创建页面实例
    _pageInstance = {
      'data': _data,
      'setData': (Map<String, dynamic> newData) => _setData(newData),
      'onLoad': onLoad,
      'onShow': onShow,
      'onReady': onReady,
      'onHide': onHide,
      'onUnload': onUnload,
      'selectComponent': (String selector) => _selectComponent(selector),
      'createSelectorQuery': () => _createSelectorQuery(),
    };

    return _pageInstance;
  }

  /// 获取 App 实例
  dynamic _getApp() {
    // 简化实现，返回全局对象
    return {};
  }

  /// 设置数据
  void _setData(Map<String, dynamic> newData) {
    // 深度合并数据
    _mergeData(_data, newData);

    // 通知监听器
    _notifyDataListeners();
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

  /// 通知数据监听器
  void _notifyDataListeners() {
    for (final listener in _dataListeners) {
      listener();
    }
  }

  /// 添加数据监听器
  void addDataListener(VoidCallback listener) {
    _dataListeners.add(listener);
  }

  /// 移除数据监听器
  void removeDataListener(VoidCallback listener) {
    _dataListeners.remove(listener);
  }

  /// 执行 onLoad
  Future<void> onLoad([Map<String, dynamic>? options]) async {
    if (_onLoadCalled) return;
    _onLoadCalled = true;

    if (_pageInstance is Map) {
      final onLoad = _pageInstance['onLoad'];
      if (onLoad is Function) {
        await Function.apply(onLoad, [options ?? {}]);
      }
    }
  }

  /// 执行 onShow
  Future<void> onShow() async {
    if (_onHideCalled) {
      // 页面从隐藏状态恢复
    }
    _onShowCalled = true;

    if (_pageInstance is Map) {
      final onShow = _pageInstance['onShow'];
      if (onShow is Function) {
        await onShow();
      }
    }
  }

  /// 执行 onReady
  Future<void> onReady() async {
    if (_onReadyCalled) return;
    _onReadyCalled = true;

    if (_pageInstance is Map) {
      final onReady = _pageInstance['onReady'];
      if (onReady is Function) {
        await onReady();
      }
    }
  }

  /// 执行 onHide
  Future<void> onHide() async {
    _onHideCalled = true;

    if (_pageInstance is Map) {
      final onHide = _pageInstance['onHide'];
      if (onHide is Function) {
        await onHide();
      }
    }
  }

  /// 执行 onUnload
  Future<void> onUnload() async {
    if (_pageInstance is Map) {
      final onUnload = _pageInstance['onUnload'];
      if (onUnload is Function) {
        await onUnload();
      }
    }

    // 清理资源
    _dataListeners.clear();
    _data.clear();
  }

  /// 选择组件
  dynamic _selectComponent(String selector) {
    // 简化实现
    return {
      'dataset': {},
      'id': '',
    };
  }

  /// 创建选择器查询
  dynamic _createSelectorQuery() {
    // 简化实现
    return {
      'select': (String selector) => _selectComponent(selector),
      'selectAll': (String selector) => [],
      'selectViewport': () => {},
    };
  }

  /// 解析 WXML
  dynamic parseWxml() {
    return _wxmlParser.parse(wxml);
  }

  /// 获取页面数据
  Map<String, dynamic> get data => _data;

  /// 获取页面实例
  dynamic get instance => _pageInstance;

  /// 检查是否已加载
  bool get isLoaded => _loaded;

  /// 获取生命周期状态
  bool get isOnLoadCalled => _onLoadCalled;
  bool get isOnReadyCalled => _onReadyCalled;
  bool get isOnShowCalled => _onShowCalled;
  bool get isOnHideCalled => _onHideCalled;
}

/// 页面实例
class PageInstance {
  final PageContext _context;

  PageInstance(this._context);

  /// 获取数据
  Map<String, dynamic> get data => _context.data;

  /// 设置数据
  void setData(Map<String, dynamic> newData) {
    _context._setData(newData);
  }
}

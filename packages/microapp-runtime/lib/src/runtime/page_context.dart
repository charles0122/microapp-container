import 'package:flutter/material.dart';
import '../rendering/wxml_parser.dart';
import '../rendering/virtual_dom.dart';
import '../rendering/style_parser.dart';
import '../rendering/data_binding.dart';
import '../rendering/event_dispatcher.dart';
import '../rendering/component_mapper.dart';
import '../js_engine/js_engine.dart';
import 'app_context.dart';

/// Page 上下文
/// 单个小程序页面的上下文
class PageContext {
  /// Page 实例 ID
  final String id;
  
  /// 页面路径
  final String pagePath;
  
  /// 页面 URL
  final String url;
  
  /// 所属 App 上下文
  final AppContext appContext;
  
  /// 页面数据
  final Map<String, dynamic> data = {};
  
  /// 页面配置
  final Map<String, dynamic> config = {};
  
  /// 页面路由信息
  final Map<String, dynamic> routeInfo = {};
  
  /// WXML 解析器
  late final WxmlParser _parser;
  
  /// 样式计算器
  late final StyleCalculator _styleCalculator;
  
  /// 数据绑定
  late final DataBinding _dataBinding;
  
  /// 事件分发器
  late final EventDispatcher _eventDispatcher;
  
  /// 页面生命周期状态
  PageLifecycleState lifecycleState = PageLifecycleState.unmounted;
  
  /// 页面事件处理器
  final Map<String, String> _eventBindings = {};
  
  /// 页面方法
  final Map<String, Function> _pageMethods = {};
  
  /// JS 上下文
  late final JsContext _jsContext;
  
  /// 当前 VDOM
  VNode? _currentVDom;
  
  PageContext({
    required this.id,
    required this.pagePath,
    required this.appContext,
    String? url,
  }) : url = url ?? pagePath {
    _parser = WxmlParser();
    _styleCalculator = StyleCalculator(globalStyles: appContext.globalStyles);
    _dataBinding = DataBinding(scope: data, globalScope: appContext.globalData);
    _eventDispatcher = EventDispatcher();
    _jsContext = JsContext(id: id, engine: appContext.jsEngine);
  }
  
  /// 初始化页面
  Future<void> initialize({
    required String wxml,
    String? wxss,
    String? js,
  }) async {
    lifecycleState = PageLifecycleState.loading;
    
    // 注册组件
    ComponentMapperRegistry.registerDefaultComponents();
    
    // 注册页面 API
    _registerPageAPIs();
    
    // 执行页面脚本
    if (js != null) {
      await _jsContext.initialize();
      await _jsContext.evaluate(js);
    }
    
    // 调用 onLoad
    _callLifecycleHook('onLoad', routeInfo);
    
    lifecycleState = PageLifecycleState.ready;
  }
  
  /// 注册页面 API
  void _registerPageAPIs() {
    // 页面数据操作
    _pageMethods['setData'] = _setData;
    _pageMethods['getData'] = _getData;
    
    // 页面导航
    _pageMethods['navigateTo'] = appContext.navigation.navigateTo;
    _pageMethods['redirectTo'] = appContext.navigation.redirectTo;
    _pageMethods['navigateBack'] = appContext.navigation.navigateBack;
    _pageMethods['reLaunch'] = appContext.navigation.reLaunch;
    _pageMethods['switchTab'] = appContext.navigation.switchTab;
    
    // 样式计算
    _pageMethods['createSelectorQuery'] = _createSelectorQuery;
    
    // 事件处理
    _pageMethods['on'] = _onEvent;
    _pageMethods['off'] = _offEvent;
    _pageMethods['emit'] = _emitEvent;
  }
  
  /// 设置数据
  void _setData(Map<String, dynamic> newData) {
    _updateData(newData);
  }
  
  void _updateData(Map<String, dynamic> newData) {
    // 递归更新数据
    _updateDataRecursive(data, newData);
    
    // 触发重新渲染
    _dataBinding.updateScope(newData);
  }
  
  void _updateDataRecursive(Map<String, dynamic> target, Map<String, dynamic> source) {
    for (final entry in source.entries) {
      if (entry.value is Map && target[entry.key] is Map) {
        _updateDataRecursive(
          target[entry.key] as Map<String, dynamic>,
          entry.value as Map<String, dynamic>,
        );
      } else {
        target[entry.key] = entry.value;
      }
    }
  }
  
  /// 获取数据
  dynamic _getData(String key) {
    return data[key];
  }
  
  /// 创建选择器查询
  Map<String, dynamic> _createSelectorQuery() {
    return {
      'select': (String selector) => _querySelector(selector),
      'selectAll': (String selector) => _querySelectorAll(selector),
    };
  }
  
  Map<String, dynamic>? _querySelector(String selector) {
    // 查询单个节点
    return null;
  }
  
  List<Map<String, dynamic>> _querySelectorAll(String selector) {
    // 查询所有匹配的节点
    return [];
  }
  
  /// 注册事件
  void _onEvent(String eventName, String handlerName) {
    _eventBindings[eventName] = handlerName;
    _eventDispatcher.bind(eventName, handlerName);
  }
  
  /// 注销事件
  void _offEvent(String eventName, [String? handlerName]) {
    if (handlerName != null) {
      _eventDispatcher.unbind(eventName);
    } else {
      _eventDispatcher.unbind(eventName);
    }
  }
  
  /// 触发事件
  void _emitEvent(String eventName, [Map<String, dynamic>? data]) {
    final event = MpEvent(
      type: eventName,
      targetId: id,
      currentTargetId: id,
      detail: data ?? {},
    );
    _eventDispatcher.dispatch(event);
  }
  
  /// 调用页面方法
  dynamic callMethod(String name, [List<dynamic>? args]) {
    final method = _pageMethods[name];
    if (method != null) {
      return Function.apply(method, args ?? []);
    }
    return _jsContext.callMethod(name, args);
  }
  
  /// 检查方法是否存在
  bool hasMethod(String name) {
    return _pageMethods.containsKey(name) || _jsContext.methods.has(name);
  }
  
  /// 解析 WXML 为 VDOM
  VNode parseWxml(String wxml) {
    final ast = _parser.parse(wxml);
    return _wxmlToVdom(ast);
  }
  
  /// 将 WXML AST 转换为 VDOM
  VNode _wxmlToVdom(WxmlNode node) {
    if (node is WxmlText) {
      return VNode.text(node.textContent ?? '');
    }
    
    if (node is WxmlInterpolation) {
      final value = _dataBinding.evaluate(node.expression);
      return VNode.text(value?.toString() ?? '');
    }
    
    if (node is WxmlElement) {
      // 解析样式
      final className = node.attributes['class'] ?? '';
      final inlineStyle = node.attributes['style'] ?? '';
      final classes = className.split(' ').where((c) => c.isNotEmpty).toList();
      final computedStyle = _styleCalculator.computeStyle(
        classes: classes,
        inlineStyle: inlineStyle,
        elementAttrs: node.attributes,
      );
      
      // 处理事件绑定
      final attrs = Map<String, dynamic>.from(node.attributes);
      attrs['style'] = computedStyle;
      
      // 提取事件绑定
      final eventBindings = EventUtils.extractEventBindings(node.attributes);
      for (final entry in eventBindings.entries) {
        attrs['bind:${entry.value['eventName']}'] = entry.value['handlerName'];
      }
      
      // 转换子节点
      final children = node.children.map(_wxmlToVdom).toList();
      
      return VNode.element(
        node.type,
        attrs: attrs,
        children: children,
        key: node.attributes['id'],
      );
    }
    
    return VNode.element('view', children: []);
  }
  
  /// 计算样式
  Map<String, dynamic> computeStyle({
    required List<String> classes,
    String? inlineStyle,
    Map<String, dynamic>? elementAttrs,
  }) {
    return _styleCalculator.computeStyle(
      classes: classes,
      inlineStyle: inlineStyle,
      elementAttrs: elementAttrs,
    );
  }
  
  /// 评估数据绑定表达式
  dynamic evaluateBinding(String expression) {
    return _dataBinding.evaluate(expression);
  }
  
  /// 处理事件
  void handleEvent(MpEvent event) {
    final handlerName = _eventBindings[event.type];
    if (handlerName != null) {
      callMethod(handlerName, [event]);
    }
  }
  
  /// 生命周期钩子：onLoad
  void _callLifecycleHook(String hook, [dynamic data]) {
    if (hasMethod(hook)) {
      callMethod(hook, data != null ? [data] : []);
    }
  }
  
  /// 生命周期钩子：onReady
  void onReady() {
    lifecycleState = PageLifecycleState.ready;
    _callLifecycleHook('onReady');
  }
  
  /// 生命周期钩子：onShow
  void onShow() {
    lifecycleState = PageLifecycleState.visible;
    _callLifecycleHook('onShow');
  }
  
  /// 生命周期钩子：onHide
  void onHide() {
    lifecycleState = PageLifecycleState.inactive;
    _callLifecycleHook('onHide');
  }
  
  /// 生命周期钩子：onUnload
  void onUnload() {
    lifecycleState = PageLifecycleState.destroyed;
    _callLifecycleHook('onUnload');
    _eventDispatcher.clear();
    _pageMethods.clear();
    _eventBindings.clear();
  }
  
  /// 获取当前 VDOM
  VNode? get currentVDom => _currentVDom;
  
  /// 设置当前 VDOM
  void setCurrentVDom(VNode vdom) {
    _currentVDom = vdom;
  }
  
  /// 清理资源
  Future<void> dispose() async {
    onUnload();
    await _jsContext.dispose();
  }
}

/// 页面生命周期状态
enum PageLifecycleState {
  unmounted,
  loading,
  ready,
  visible,
  inactive,
  destroyed,
}

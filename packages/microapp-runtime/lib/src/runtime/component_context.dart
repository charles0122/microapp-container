import '../rendering/wxml_parser.dart';
import '../rendering/virtual_dom.dart';
import '../rendering/style_parser.dart';
import '../rendering/data_binding.dart';
import '../rendering/event_dispatcher.dart';
import '../rendering/component_mapper.dart';

/// Component 上下文
/// 自定义组件的上下文
class ComponentContext {
  /// Component 实例 ID
  final String id;
  
  /// 组件名称
  final String name;
  
  /// 组件数据
  final Map<String, dynamic> data = {};
  
  /// 组件属性
  final Map<String, dynamic> properties = {};
  
  /// 组件配置
  final Map<String, dynamic> config = {};
  
  /// 组件样式
  final Map<String, Map<String, dynamic>> styles = {};
  
  /// 父组件上下文
  final ComponentContext? parent;
  
  /// 子组件上下文列表
  final List<ComponentContext> children = [];
  
  /// WXML 解析器
  late final WxmlParser _parser;
  
  /// 样式计算器
  late final StyleCalculator _styleCalculator;
  
  /// 数据绑定
  late final DataBinding _dataBinding;
  
  /// 事件分发器
  late final EventDispatcher _eventDispatcher;
  
  /// 组件方法
  final Map<String, Function> _componentMethods = {};
  
  /// 组件生命周期状态
  ComponentLifecycleState lifecycleState = ComponentLifecycleState.created;
  
  /// 组件事件绑定
  final Map<String, String> _eventBindings = {};
  
  ComponentContext({
    required this.id,
    required this.name,
    this.parent,
    Map<String, dynamic>? properties,
  }) : properties = properties ?? {} {
    _parser = WxmlParser();
    _styleCalculator = StyleCalculator();
    _dataBinding = DataBinding(scope: data);
    _eventDispatcher = EventDispatcher();
  }
  
  /// 初始化组件
  void initialize({
    required String wxml,
    String? wxss,
    String? js,
  }) {
    lifecycleState = ComponentLifecycleState.created;
    
    // 注册组件
    ComponentMapperRegistry.registerDefaultComponents();
    
    // 注册组件方法
    _registerComponentMethods();
    
    // 调用 created 钩子
    _callLifecycleHook('created');
    
    lifecycleState = ComponentLifecycleState.attached;
  }
  
  /// 注册组件方法
  void _registerComponentMethods() {
    _componentMethods['setData'] = _setData;
    _componentMethods['getData'] = _getData;
    _componentMethods['hasMethod'] = _hasMethod;
    _componentMethods['getRelation'] = _getRelation;
    _componentMethods['createSelectorQuery'] = _createSelectorQuery;
  }
  
  /// 设置数据
  void _setData(Map<String, dynamic> newData) {
    _updateData(newData);
  }
  
  void _updateData(Map<String, dynamic> newData) {
    _updateDataRecursive(data, newData);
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
  
  /// 检查方法是否存在
  bool _hasMethod(String name) {
    return _componentMethods.containsKey(name);
  }
  
  /// 获取关系
  Map<String, dynamic>? _getRelation(String path, String relation) {
    // 获取组件关系
    return null;
  }
  
  /// 创建选择器查询
  Map<String, dynamic> _createSelectorQuery() {
    return {
      'select': (String selector) => _querySelector(selector),
      'selectAll': (String selector) => _querySelectorAll(selector),
    };
  }
  
  Map<String, dynamic>? _querySelector(String selector) {
    return null;
  }
  
  List<Map<String, dynamic>> _querySelectorAll(String selector) {
    return [];
  }
  
  /// 注册组件方法
  void registerMethod(String name, Function method) {
    _componentMethods[name] = method;
  }
  
  /// 调用组件方法
  dynamic callMethod(String name, [List<dynamic>? args]) {
    final method = _componentMethods[name];
    if (method != null) {
      return Function.apply(method, args ?? []);
    }
    return null;
  }
  
  /// 设置属性
  void setProperties(Map<String, dynamic> newProperties) {
    properties.addAll(newProperties);
    
    // 触发属性更新
    _callObservers();
  }
  
  /// 获取属性值
  dynamic getProperty(String name) {
    return properties[name];
  }
  
  /// 属性观察器
  final Map<String, Function> _observers = {};
  
  /// 添加属性观察器
  void addObserver(String property, Function observer) {
    _observers[property] = observer;
  }
  
  /// 移除属性观察器
  void removeObserver(String property) {
    _observers.remove(property);
  }
  
  /// 调用观察器
  void _callObservers() {
    for (final entry in _observers.entries) {
      final propertyName = entry.key;
      final observer = entry.value;
      if (properties.containsKey(propertyName)) {
        observer(properties[propertyName]);
      }
    }
  }
  
  /// 设置样式
  void setStyle(String selector, Map<String, dynamic> style) {
    styles[selector] = style;
  }
  
  /// 获取样式
  Map<String, dynamic>? getStyle(String selector) {
    return styles[selector];
  }
  
  /// 注册事件
  void on(String eventName, String handlerName) {
    _eventBindings[eventName] = handlerName;
    _eventDispatcher.bind(eventName, handlerName);
  }
  
  /// 注销事件
  void off(String eventName) {
    _eventBindings.remove(eventName);
    _eventDispatcher.unbind(eventName);
  }
  
  /// 触发事件
  void triggerEvent(String eventName, [Map<String, dynamic>? detail]) {
    final event = MpEvent(
      type: eventName,
      targetId: id,
      currentTargetId: id,
      detail: detail ?? {},
    );
    _eventDispatcher.dispatch(event);
  }
  
  /// 选择器查询
  VNode? querySelector(String selector) {
    // 根据选择器查找节点
    return null;
  }
  
  /// 选择所有匹配节点
  List<VNode> querySelectorAll(String selector) {
    return [];
  }
  
  /// 获取 VDOM
  VNode? getCurrentVDom() {
    return null;
  }
  
  /// 设置 VDOM
  void setCurrentVDom(VNode vdom) {
    // 更新 VDOM
  }
  
  /// 解析 WXML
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
      final className = node.attributes['class'] ?? '';
      final inlineStyle = node.attributes['style'] ?? '';
      final classes = className.split(' ').where((c) => c.isNotEmpty).toList();
      final computedStyle = _styleCalculator.computeStyle(
        classes: classes,
        inlineStyle: inlineStyle,
        elementAttrs: node.attributes,
      );
      
      final attrs = Map<String, dynamic>.from(node.attributes);
      attrs['style'] = computedStyle;
      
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
  
  /// 生命周期钩子：created
  void _callLifecycleHook(String hook) {
    final method = _componentMethods[hook];
    if (method != null) {
      method();
    }
  }
  
  /// 生命周期钩子：attached
  void attached() {
    lifecycleState = ComponentLifecycleState.attached;
    _callLifecycleHook('attached');
  }
  
  /// 生命周期钩子：ready
  void ready() {
    lifecycleState = ComponentLifecycleState.ready;
    _callLifecycleHook('ready');
  }
  
  /// 生命周期钩子：detached
  void detached() {
    lifecycleState = ComponentLifecycleState.detached;
    _callLifecycleHook('detached');
    _eventDispatcher.clear();
    _componentMethods.clear();
    _eventBindings.clear();
  }
  
  /// 生命周期钩子：moved
  void moved() {
    _callLifecycleHook('moved');
  }
  
  /// 添加子组件
  void addChild(ComponentContext child) {
    children.add(child);
  }
  
  /// 移除子组件
  void removeChild(ComponentContext child) {
    children.remove(child);
  }
  
  /// 获取子组件
  List<ComponentContext> getChildren() {
    return List.unmodifiable(children);
  }
  
  /// 获取父组件
  ComponentContext? getParent() {
    return parent;
  }
  
  /// 清理资源
  void dispose() {
    detached();
    children.clear();
    data.clear();
    properties.clear();
    styles.clear();
  }
}

/// 组件生命周期状态
enum ComponentLifecycleState {
  created,
  attached,
  ready,
  detached,
  moved,
}

/// Behavior
/// 类似于 mixins 的功能
class Behavior {
  final String name;
  final Map<String, dynamic> definition;
  
  const Behavior({
    required this.name,
    required this.definition,
  });
  
  /// 创建 Behavior
  static Behavior create(Map<String, dynamic> definition) {
    return Behavior(
      name: definition['name'] as String? ?? 'anonymous',
      definition: definition,
    );
  }
  
  /// 合并 Behavior
  static Map<String, dynamic> merge(List<Behavior> behaviors) {
    final merged = <String, dynamic>{};
    
    for (final behavior in behaviors) {
      merged.addAll(behavior.definition);
    }
    
    return merged;
  }
}

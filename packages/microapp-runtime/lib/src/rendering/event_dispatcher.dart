import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';

/// 事件类型枚举
enum EventType {
  tap,
  longpress,
  longpressstart,
  longpressend,
  touchstart,
  touchmove,
  touchend,
  touchcancel,
  input,
  change,
  focus,
  blur,
  confirm,
  submit,
  reset,
  scroll,
  scrolltoupper,
  scrolltolower,
  scrolltolower,
  reachbottom,
  reachtop,
  pullrefresh,
  loadmore,
  resize,
  error,
  // 表单事件
  checkchange,
  // 媒体事件
  play,
  pause,
  ended,
  timeupdate,
  fullscreenchange,
  // 导航事件
  navigationtap,
  // 自定义事件
  custom,
}

/// 事件类型到字符串的映射
class EventTypeMapping {
  static const Map<String, EventType> stringToEventType = {
    'tap': EventType.tap,
    'longpress': EventType.longpress,
    'longpressstart': EventType.longpressstart,
    'longpressend': EventType.longpressend,
    'touchstart': EventType.touchstart,
    'touchmove': EventType.touchmove,
    'touchend': EventType.touchend,
    'touchcancel': EventType.touchcancel,
    'input': EventType.input,
    'change': EventType.change,
    'focus': EventType.focus,
    'blur': EventType.blur,
    'confirm': EventType.confirm,
    'submit': EventType.submit,
    'reset': EventType.reset,
    'scroll': EventType.scroll,
    'scrolltoupper': EventType.scrolltoupper,
    'scrolltolower': EventType.scrolltolower,
    'reachbottom': EventType.reachbottom,
    'reachtop': EventType.reachtop,
    'pullrefresh': EventType.pullrefresh,
    'loadmore': EventType.loadmore,
    'resize': EventType.resize,
    'error': EventType.error,
    'checkchange': EventType.checkchange,
    'play': EventType.play,
    'pause': EventType.pause,
    'ended': EventType.ended,
    'timeupdate': EventType.timeupdate,
    'fullscreenchange': EventType.fullscreenchange,
    'navigationtap': EventType.navigationtap,
  };
  
  static String eventTypeToString(EventType type) {
    return type.name;
  }
}

/// 小程序事件
class MpEvent {
  final String type;
  final String targetId;
  final String currentTargetId;
  final Map<String, dynamic> detail;
  final List<Map<String, dynamic>> touches;
  final String? timeStamp;
  final bool bubbles;
  
  const MpEvent({
    required this.type,
    required this.targetId,
    required this.currentTargetId,
    this.detail = const {},
    this.touches = const [],
    this.timeStamp,
    this.bubbles = false,
  });
  
  /// 创建点击事件
  factory MpEvent.fromTap({
    required String targetId,
    required String currentTargetId,
    TapUpDetails? details,
  }) {
    return MpEvent(
      type: 'tap',
      targetId: targetId,
      currentTargetId: currentTargetId,
      timeStamp: DateTime.now().millisecondsSinceEpoch.toString(),
      touches: details != null
          ? [
              {
                'x': details.localPosition.dx,
                'y': details.localPosition.dy,
                'pageX': details.globalPosition.dx,
                'pageY': details.globalPosition.dy,
              }
            ]
          : [],
    );
  }
  
  /// 创建输入事件
  factory MpEvent.fromInput({
    required String targetId,
    required String currentTargetId,
    required String value,
  }) {
    return MpEvent(
      type: 'input',
      targetId: targetId,
      currentTargetId: currentTargetId,
      detail: {'value': value},
      timeStamp: DateTime.now().millisecondsSinceEpoch.toString(),
    );
  }
  
  /// 创建变化事件
  factory MpEvent.fromChange({
    required String targetId,
    required String currentTargetId,
    required dynamic value,
  }) {
    return MpEvent(
      type: 'change',
      targetId: targetId,
      currentTargetId: currentTargetId,
      detail: {'value': value},
      timeStamp: DateTime.now().millisecondsSinceEpoch.toString(),
    );
  }
  
  /// 创建焦点事件
  factory MpEvent.fromFocus({
    required String targetId,
    required String currentTargetId,
    required bool hasFocus,
  }) {
    return MpEvent(
      type: hasFocus ? 'focus' : 'blur',
      targetId: targetId,
      currentTargetId: currentTargetId,
      detail: {'value': hasFocus},
      timeStamp: DateTime.now().millisecondsSinceEpoch.toString(),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'target': {
        'id': targetId,
      },
      'currentTarget': {
        'id': currentTargetId,
      },
      'detail': detail,
      'touches': touches,
      'timeStamp': timeStamp,
    };
  }
  
  @override
  String toString() {
    return 'MpEvent(type: $type, targetId: $targetId, currentTargetId: $currentTargetId)';
  }
}

/// 事件处理器
typedef EventHandler = void Function(MpEvent event);

/// 事件分发器
class EventDispatcher {
  final Map<String, List<EventHandler>> _handlers = {};
  final Map<String, String> _eventBindings = {};
  final List<String> _catchBindings = [];
  
  /// 注册事件处理器
  void on(String eventName, EventHandler handler) {
    _handlers[eventName] ??= [];
    _handlers[eventName]!.add(handler);
  }
  
  /// 注册一次性事件处理器
  void once(String eventName, EventHandler handler) {
    void wrappedHandler(MpEvent event) {
      handler(event);
      off(eventName, wrappedHandler);
    }
    on(eventName, wrappedHandler);
  }
  
  /// 移除事件处理器
  void off(String eventName, [EventHandler? handler]) {
    if (handler == null) {
      _handlers.remove(eventName);
    } else {
      _handlers[eventName]?.remove(handler);
    }
  }
  
  /// 触发事件
  void dispatch(MpEvent event) {
    final handlers = _handlers[event.type];
    if (handlers != null) {
      for (final handler in handlers) {
        try {
          handler(event);
        } catch (e) {
          debugPrint('Error handling event ${event.type}: $e');
        }
      }
    }
    
    // 冒泡处理
    if (event.bubbles) {
      _dispatchBubble(event);
    }
  }
  
  void _dispatchBubble(MpEvent event) {
    // 冒泡事件处理
  }
  
  /// 绑定事件
  void bind(String eventName, String handlerName) {
    _eventBindings[eventName] = handlerName;
  }
  
  /// 解绑事件
  void unbind(String eventName) {
    _eventBindings.remove(eventName);
  }
  
  /// 捕获事件
  void catchEvent(String eventName) {
    if (!_catchBindings.contains(eventName)) {
      _catchBindings.add(eventName);
    }
  }
  
  /// 获取已绑定的事件
  Map<String, String> get eventBindings => Map.unmodifiable(_eventBindings);
  
  /// 获取已捕获的事件
  List<String> get catchBindings => List.unmodifiable(_catchBindings);
  
  /// 清空所有事件
  void clear() {
    _handlers.clear();
    _eventBindings.clear();
    _catchBindings.clear();
  }
}

/// 页面事件上下文
class PageEventContext {
  final String pageId;
  final EventDispatcher _dispatcher = EventDispatcher();
  final Map<String, Function> _pageMethods = {};
  
  PageEventContext({required this.pageId});
  
  EventDispatcher get dispatcher => _dispatcher;
  
  /// 注册页面方法
  void registerMethod(String name, Function method) {
    _pageMethods[name] = method;
  }
  
  /// 调用页面方法
  dynamic callMethod(String name, [List<dynamic>? args]) {
    final method = _pageMethods[name];
    if (method != null) {
      return Function.apply(method, args ?? []);
    }
    return null;
  }
  
  /// 检查方法是否存在
  bool hasMethod(String name) => _pageMethods.containsKey(name);
  
  /// 绑定事件到处理方法
  void bindEvent(String eventName, String handlerName) {
    _dispatcher.bind(eventName, handlerName);
  }
  
  /// 触发事件
  void emit(MpEvent event) {
    _dispatcher.dispatch(event);
  }
}

/// 手势事件转换器
class GestureEventConverter {
  /// 将 Flutter 手势事件转换为小程序事件
  static MpEvent convertTap(
    TapUpDetails details,
    String targetId,
    String currentTargetId,
  ) {
    return MpEvent.fromTap(
      targetId: targetId,
      currentTargetId: currentTargetId,
      details: details,
    );
  }
  
  /// 将 Flutter 按下事件转换为小程序事件
  static MpEvent convertTouchStart(
    TouchStartDetails details,
    String targetId,
    String currentTargetId,
  ) {
    return MpEvent(
      type: 'touchstart',
      targetId: targetId,
      currentTargetId: currentTargetId,
      touches: [
        {
          'x': details.localPosition.dx,
          'y': details.localPosition.dy,
          'pageX': details.globalPosition.dx,
          'pageY': details.globalPosition.dy,
          'identifier': 0,
        }
      ],
      timeStamp: DateTime.now().millisecondsSinceEpoch.toString(),
    );
  }
  
  /// 将 Flutter 移动事件转换为小程序事件
  static MpEvent convertTouchMove(
    TouchMoveDetails details,
    String targetId,
    String currentTargetId,
  ) {
    return MpEvent(
      type: 'touchmove',
      targetId: targetId,
      currentTargetId: currentTargetId,
      touches: [
        {
          'x': details.localPosition.dx,
          'y': details.localPosition.dy,
          'pageX': details.globalPosition.dx,
          'pageY': details.globalPosition.dy,
          'identifier': 0,
        }
      ],
      timeStamp: DateTime.now().millisecondsSinceEpoch.toString(),
    );
  }
  
  /// 将 Flutter 释放事件转换为小程序事件
  static MpEvent convertTouchEnd(
    TouchEndDetails details,
    String targetId,
    String currentTargetId,
  ) {
    return MpEvent(
      type: 'touchend',
      targetId: targetId,
      currentTargetId: currentTargetId,
      touches: [],
      timeStamp: DateTime.now().millisecondsSinceEpoch.toString(),
    );
  }
  
  /// 将 Flutter 长按事件转换为小程序事件
  static MpEvent convertLongPress(
    String targetId,
    String currentTargetId,
  ) {
    return MpEvent(
      type: 'longpress',
      targetId: targetId,
      currentTargetId: currentTargetId,
      timeStamp: DateTime.now().millisecondsSinceEpoch.toString(),
    );
  }
}

/// 事件处理器构建器
class EventHandlerBuilder {
  final Map<String, dynamic> _eventTypes = {};
  String? _targetId;
  String? _currentTargetId;
  final Map<String, dynamic> _additionalData = {};
  
  /// 设置目标 ID
  EventHandlerBuilder setTargetId(String id) {
    _targetId = id;
    return this;
  }
  
  /// 设置当前目标 ID
  EventHandlerBuilder setCurrentTargetId(String id) {
    _currentTargetId = id;
    return this;
  }
  
  /// 添加额外数据
  EventHandlerBuilder addData(String key, dynamic value) {
    _additionalData[key] = value;
    return this;
  }
  
  /// 设置事件类型
  EventHandlerBuilder setEventType(String type) {
    _eventTypes['type'] = type;
    return this;
  }
  
  /// 构建事件
  MpEvent build() {
    return MpEvent(
      type: _eventTypes['type'] as String? ?? 'tap',
      targetId: _targetId ?? '',
      currentTargetId: _currentTargetId ?? '',
      detail: Map<String, dynamic>.from(_additionalData),
      timeStamp: DateTime.now().millisecondsSinceEpoch.toString(),
    );
  }
}

/// 事件工具类
class EventUtils {
  /// 检查字符串是否为有效的事件名
  static bool isValidEventName(String name) {
    return EventTypeMapping.stringToEventType.containsKey(name);
  }
  
  /// 获取事件类型
  static EventType? getEventType(String name) {
    return EventTypeMapping.stringToEventType[name];
  }
  
  /// 解析事件绑定字符串
  /// 例如: bindtap="handlerName" -> {eventName: 'tap', handlerName: 'handlerName'}
  static Map<String, String>? parseEventBinding(String binding) {
    if (binding.startsWith('bind')) {
      final eventAndHandler = binding.substring(4);
      final equalIndex = eventAndHandler.indexOf('=');
      if (equalIndex != -1) {
        final eventName = eventAndHandler.substring(0, equalIndex);
        final handlerName = eventAndHandler.substring(equalIndex + 1);
        return {
          'eventName': eventName,
          'handlerName': handlerName,
        };
      }
    }
    
    if (binding.startsWith('catch')) {
      final eventAndHandler = binding.substring(4);
      final equalIndex = eventAndHandler.indexOf('=');
      if (equalIndex != -1) {
        final eventName = eventAndHandler.substring(0, equalIndex);
        final handlerName = eventAndHandler.substring(equalIndex + 1);
        return {
          'eventName': eventName,
          'handlerName': handlerName,
          'capture': 'true',
        };
      }
    }
    
    return null;
  }
  
  /// 从属性中提取事件绑定
  static Map<String, Map<String, String>> extractEventBindings(Map<String, String> attributes) {
    final bindings = <String, Map<String, String>>{};
    
    for (final entry in attributes.entries) {
      final attrName = entry.key;
      final attrValue = entry.value;
      
      if (attrName.startsWith('bind') || attrName.startsWith('catch')) {
        final parsed = parseEventBinding('$attrName="$attrValue"');
        if (parsed != null) {
          bindings[attrName] = parsed;
        }
      }
      
      // 处理 bind:tap 格式
      if (attrName.contains(':')) {
        final parts = attrName.split(':');
        if (parts.length == 2 && (parts[0] == 'bind' || parts[0] == 'catch')) {
          bindings[attrName] = {
            'eventName': parts[1],
            'handlerName': attrValue,
            'capture': parts[0] == 'catch' ? 'true' : 'false',
          };
        }
      }
    }
    
    return bindings;
  }
  
  /// 合并事件详情
  static Map<String, dynamic> mergeEventDetail(
    Map<String, dynamic> original,
    Map<String, dynamic> additional,
  ) {
    return {...original, ...additional};
  }
}

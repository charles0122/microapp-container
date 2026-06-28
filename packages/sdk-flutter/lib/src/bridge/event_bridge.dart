/// 事件桥接层 - 处理JavaScript和原生之间的事件通信

import 'dart:async';
import '../utils/logger.dart';

class EventListener {
  final String id;
  final String event;
  final Function(dynamic) callback;

  EventListener({required this.id, required this.event, required this.callback});
}

class EventBridge {
  final Logger _logger = Logger();
  final Map<String, List<EventListener>> _listeners = {};
  final List<Map<String, dynamic>> _eventQueue = [];

  String addEventListener(String event, Function(dynamic) callback) {
    _logger.debug('Adding event listener: $event');

    final listenerId = _generateListenerId();
    final listener = EventListener(
      id: listenerId,
      event: event,
      callback: callback,
    );

    _listeners.putIfAbsent(event, () => []);
    _listeners[event]!.add(listener);

    return listenerId;
  }

  void removeEventListener(String listenerId) {
    _logger.debug('Removing event listener: $listenerId');

    for (final entry in _listeners.entries) {
      final index = entry.value.indexWhere((l) => l.id == listenerId);
      if (index != -1) {
        entry.value.removeAt(index);
        return;
      }
    }
  }

  void emitEvent(String type, dynamic data) {
    _logger.debug('Emitting event: $type');

    final event = {
      'type': type,
      'data': data,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };

    _eventQueue.add(event);
    _processEventQueue();
  }

  void _processEventQueue() {
    while (_eventQueue.isNotEmpty) {
      final event = _eventQueue.removeAt(0);
      _dispatchEvent(event);
    }
  }

  void _dispatchEvent(Map<String, dynamic> event) {
    final type = event['type'] as String;
    final data = event['data'];

    final listeners = _listeners[type];
    if (listeners == null || listeners.isEmpty) {
      return;
    }

    for (final listener in listeners) {
      try {
        listener.callback(data);
      } catch (e, stackTrace) {
        _logger.error('Event callback failed: $type', e, stackTrace);
      }
    }
  }

  List<String> getRegisteredEvents() {
    return _listeners.keys.toList();
  }

  List<EventListener> getEventListeners(String event) {
    return _listeners[event] ?? [];
  }

  void clearAllListeners() {
    _logger.info('Clearing all event listeners');
    _listeners.clear();
  }

  String _generateListenerId() {
    return 'listener_${DateTime.now().millisecondsSinceEpoch}_${DateTime.now().microsecond}';
  }

  // Lifecycle events
  void emitLifecycleEvent(String lifecycle, String appletId, [Map<String, dynamic>? data]) {
    emitEvent('lifecycle:$lifecycle', {
      'appletId': appletId,
      ...?data,
    });
  }

  // Error events
  void emitErrorEvent(String appletId, Error error) {
    emitEvent('error', {
      'appletId': appletId,
      'error': {
        'message': error.toString(),
      },
    });
  }

  // Performance events
  void emitPerformanceEvent(String appletId, Map<String, dynamic> metrics) {
    emitEvent('performance', {
      'appletId': appletId,
      'metrics': metrics,
    });
  }
}

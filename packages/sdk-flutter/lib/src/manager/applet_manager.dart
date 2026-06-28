/// 小程序管理器 - 管理小程序生命周期

import 'dart:async';
import '../core/config.dart';
import '../models/applet.dart';
import '../utils/logger.dart';
import '../utils/performance.dart';
import '../bridge/event_bridge.dart';
import '../engine/js_engine.dart';
import '../engine/render_engine.dart';

class AppletManager {
  final SDKConfig config;
  final Logger _logger = Logger();
  final PerformanceTracker _perf = PerformanceTracker();
  final EventBridge _eventBridge = EventBridge();
  
  final Map<String, AppletInfo> _activeApplets = {};
  final JSEngine _jsEngine = JSEngine();
  final RenderEngine _renderEngine = RenderEngine();

  AppletManager(this.config);

  Future<void> init() async {
    _logger.info('Applet manager initialized');
    await _jsEngine.init();
    await _renderEngine.init();
  }

  Future<AppletInfo> getAppletInfo(String appletId) async {
    _logger.debug('Getting applet info: $appletId');
    
    // 模拟数据，实际应该从服务器获取
    return AppletInfo(
      id: appletId,
      name: 'Todo 小程序',
      version: '1.0.0',
      icon: 'https://picsum.photos/128/128',
      description: '一个简单的待办事项小程序',
      status: 'approved',
      category: '工具',
      downloads: 1000,
      rating: 4.5,
      developer: 'MicroApp Team',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  Future<void> startApplet(AppletInfo appletInfo, LaunchOptions options) async {
    _logger.info('Starting applet: ${appletInfo.name}');
    final startTime = _perf.startMeasure('applet_launch');

    try {
      // 创建JS上下文
      await _jsEngine.createContext(appletInfo.id);
      
      // 创建渲染上下文
      await _renderEngine.createContext(appletInfo.id);

      _activeApplets[appletInfo.id] = appletInfo;

      // 触发生命周期事件
      _eventBridge.emitLifecycleEvent('onLaunch', appletInfo.id, {
        'query': options.query,
        'scene': options.scene,
      });

      _eventBridge.emitLifecycleEvent('onShow', appletInfo.id);

      final duration = _perf.endMeasure('applet_launch', startTime);
      _logger.info('Applet launched in ${duration}ms: ${appletInfo.name}');
    } catch (e, stackTrace) {
      _logger.error('Failed to start applet: ${appletInfo.name}', e, stackTrace);
      _eventBridge.emitErrorEvent(appletInfo.id, e as Error);
      rethrow;
    }
  }

  Future<void> closeApplet(String appletId) async {
    _logger.info('Closing applet: $appletId');

    _eventBridge.emitLifecycleEvent('onHide', appletId);
    _eventBridge.emitLifecycleEvent('onUnload', appletId);

    await _jsEngine.destroyContext(appletId);
    await _renderEngine.destroyContext(appletId);

    _activeApplets.remove(appletId);
    _logger.info('Applet closed: $appletId');
  }

  List<AppletInfo> getActiveApplets() {
    return _activeApplets.values.toList();
  }

  AppletInfo? getCurrentApplet() {
    if (_activeApplets.isEmpty) return null;
    return _activeApplets.values.last;
  }

  EventBridge get eventBridge => _eventBridge;
  JSEngine get jsEngine => _jsEngine;
  RenderEngine get renderEngine => _renderEngine;

  Future<void> destroy() async {
    _logger.info('Destroying applet manager');
    
    for (final appletId in _activeApplets.keys.toList()) {
      await closeApplet(appletId);
    }
    
    await _jsEngine.destroy();
    await _renderEngine.destroy();
    _eventBridge.clearAllListeners();
  }
}

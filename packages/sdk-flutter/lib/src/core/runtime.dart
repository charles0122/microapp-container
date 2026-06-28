/// 核心运行时

import 'config.dart';
import '../models/applet.dart';
import '../engine/js_engine.dart';
import '../engine/render_engine.dart';
import '../manager/applet_manager.dart';
import '../manager/package_manager.dart';
import '../utils/logger.dart';
import '../utils/performance.dart';

class RuntimeState {
  bool initialized = false;
  AppletInfo? currentApplet;
  List<AppletInfo> installedApplets = [];
  Map<String, dynamic> cachedPackages = {};
}

class MicroAppRuntime {
  final Logger _logger = Logger();
  final PerformanceTracker _perf = PerformanceTracker();
  final RuntimeState _state = RuntimeState();

  late final AppletManager _appletManager;
  late final PackageManager _packageManager;
  late final JSEngine _jsEngine;
  late final RenderEngine _renderEngine;

  Future<void> init(SDKConfig config) async {
    _logger.info('Initializing MicroApp Runtime');
    final startTime = _perf.startMeasure('runtime_init');

    // 设置日志级别
    _logger.setLevel(config.debug ? LogLevel.debug : config.logLevel);

    // 初始化JS引擎
    _jsEngine = JSEngine();
    await _jsEngine.init();

    // 初始化渲染引擎
    _renderEngine = RenderEngine();
    await _renderEngine.init();

    // 初始化小程序管理器
    _appletManager = AppletManager(config);
    await _appletManager.init();

    // 初始化包管理器
    _packageManager = PackageManager(config);
    await _packageManager.init();

    _state.initialized = true;
    final duration = _perf.endMeasure('runtime_init', startTime);
    _logger.info('MicroApp Runtime initialized in ${duration}ms');
  }

  Future<void> launchApplet(LaunchOptions options) async {
    if (!_state.initialized) {
      throw StateError('Runtime not initialized');
    }

    _logger.info('Launching applet: ${options.appletId}');
    final startTime = _perf.startMeasure('applet_launch');

    try {
      // 获取小程序信息
      final appletInfo = await _appletManager.getAppletInfo(options.appletId);

      // 加载小程序包
      await _packageManager.loadPackage(options.appletId, options.version);

      // 启动小程序
      await _appletManager.startApplet(appletInfo, options);

      _state.currentApplet = appletInfo;
      final duration = _perf.endMeasure('applet_launch', startTime);
      _logger.info('Applet launched in ${duration}ms: ${appletInfo.name}');
    } catch (e) {
      _logger.error('Failed to launch applet', e);
      rethrow;
    }
  }

  Future<void> closeApplet() async {
    if (_state.currentApplet == null) return;

    _logger.info('Closing current applet');
    final appletId = _state.currentApplet!.id;
    await _appletManager.closeApplet(appletId);
    _state.currentApplet = null;
  }

  Future<void> preloadApplet(String appletId, [String? version]) async {
    _logger.info('Preloading applet: $appletId');
    await _packageManager.preloadPackage(appletId, version);
  }

  Future<void> clearCache() async {
    _logger.info('Clearing all caches');
    await _packageManager.clearCache();
    _state.cachedPackages.clear();
  }

  List<AppletInfo> getInstalledApplets() {
    return _state.installedApplets;
  }

  AppletInfo? getCurrentApplet() {
    return _state.currentApplet;
  }

  RuntimeState getState() => _state;

  AppletManager get appletManager => _appletManager;
  PackageManager get packageManager => _packageManager;
  JSEngine get jsEngine => _jsEngine;
  RenderEngine get renderEngine => _renderEngine;

  Future<void> destroy() async {
    _logger.info('Destroying runtime');

    if (_state.currentApplet != null) {
      await closeApplet();
    }

    await _appletManager.destroy();
    await _packageManager.destroy();
    await _jsEngine.destroy();
    await _renderEngine.destroy();

    _state.initialized = false;
  }
}

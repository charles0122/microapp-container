/// JavaScript引擎 - 小程序代码执行环境

import '../utils/logger.dart';
import '../bridge/api_bridge.dart';

class JSContext {
  final String id;
  final APIBridge apiBridge;
  final Map<String, dynamic> _globals = {};

  JSContext(this.id) : apiBridge = APIBridge();

  void init() {
    apiBridge.init(id);
    _injectGlobalAPIs();
  }

  void _injectGlobalAPIs() {
    _globals['console'] = {
      'log': (List<dynamic> args) {
        Logger().info('App console.log: ${args.join(' ')}');
      },
      'warn': (List<dynamic> args) {
        Logger().warn('App console.warn: ${args.join(' ')}');
      },
      'error': (List<dynamic> args) {
        Logger().error('App console.error: ${args.join(' ')}');
      },
    };

    _globals['wx'] = WXAPI(apiBridge);
  }

  void setGlobal(String name, dynamic value) {
    _globals[name] = value;
  }

  dynamic getGlobal(String name) {
    return _globals[name];
  }

  Future<dynamic> execute(String code) async {
    Logger().debug('Executing JS code in context: $id');
    return null;
  }

  Future<dynamic> callFunction(String name, List<dynamic> args) async {
    Logger().debug('Calling function: $name with args: $args');
    return null;
  }

  void dispose() {
    _globals.clear();
  }
}

class WXAPI {
  final APIBridge _bridge;

  WXAPI(this._bridge);

  Future<dynamic> call(String api, Map<String, dynamic> params) {
    return _bridge.callAPI(api, params);
  }
}

class JSEngine {
  final Logger _logger = Logger();
  final Map<String, JSContext> _contexts = {};

  Future<void> init() async {
    _logger.info('Initializing JavaScript engine');
  }

  Future<JSContext> createContext(String appletId) async {
    _logger.debug('Creating JS context for applet: $appletId');
    final context = JSContext(appletId);
    context.init();
    _contexts[appletId] = context;
    return context;
  }

  Future<void> destroyContext(String appletId) async {
    _logger.debug('Destroying JS context for applet: $appletId');
    final context = _contexts[appletId];
    if (context != null) {
      context.dispose();
      _contexts.remove(appletId);
    }
  }

  Future<void> destroy() async {
    _logger.info('Destroying JavaScript engine');
    for (final context in _contexts.values) {
      context.dispose();
    }
    _contexts.clear();
  }

  List<String> getActiveContexts() {
    return _contexts.keys.toList();
  }
}

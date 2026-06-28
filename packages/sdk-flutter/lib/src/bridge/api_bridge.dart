/// API桥接层 - 连接小程序API和原生实现

import 'dart:async';
import '../utils/logger.dart';
import '../manager/storage_manager.dart';

typedef APIHandler = Future<dynamic> Function(Map<String, dynamic> params);

class APIBridge {
  final Logger _logger = Logger();
  final Map<String, APIHandler> _apiRegistry = {};
  final Map<String, List<String>> _permissionRegistry = {};
  late final StorageManager _storage;

  void init(String appletId) {
    _storage = StorageManager(appletId);
    _initializeStandardAPIs();
  }

  void registerAPI(String name, APIHandler handler, [List<String> permissions = const []]) {
    _logger.debug('Registering API: $name');
    _apiRegistry[name] = handler;
    _permissionRegistry[name] = permissions;
  }

  void unregisterAPI(String name) {
    _logger.debug('Unregistering API: $name');
    _apiRegistry.remove(name);
    _permissionRegistry.remove(name);
  }

  Future<dynamic> callAPI(String name, Map<String, dynamic> params) async {
    _logger.debug('Calling API: $name, params: $params');

    final handler = _apiRegistry[name];
    if (handler == null) {
      throw Exception('API not found: $name');
    }

    try {
      final result = await handler(params);
      _logger.debug('API call successful: $name');
      return result;
    } catch (e, stackTrace) {
      _logger.error('API call failed: $name', e, stackTrace);
      rethrow;
    }
  }

  List<String> getAvailableAPIs() {
    return _apiRegistry.keys.toList();
  }

  void _initializeStandardAPIs() {
    _logger.info('Initializing standard APIs');

    // Storage APIs
    registerAPI('setStorage', _handleSetStorage);
    registerAPI('getStorage', _handleGetStorage);
    registerAPI('removeStorage', _handleRemoveStorage);
    registerAPI('clearStorage', _handleClearStorage);
    registerAPI('getStorageInfo', _handleGetStorageInfo);

    // UI APIs
    registerAPI('showToast', _handleShowToast);
    registerAPI('showModal', _handleShowModal);
    registerAPI('showLoading', _handleShowLoading);
    registerAPI('hideLoading', _handleHideLoading);
    registerAPI('setNavigationBarTitle', _handleSetNavigationBarTitle);

    // System APIs
    registerAPI('getSystemInfo', _handleGetSystemInfo);
    registerAPI('getNetworkType', _handleGetNetworkType);

    // Device APIs
    registerAPI('vibrateShort', _handleVibrateShort);
    registerAPI('vibrateLong', _handleVibrateLong);

    // Navigation APIs
    registerAPI('navigateTo', _handleNavigateTo);
    registerAPI('navigateBack', _handleNavigateBack);
    registerAPI('redirectTo', _handleRedirectTo);
    registerAPI('switchTab', _handleSwitchTab);
    registerAPI('reLaunch', _handleReLaunch);

    // Network APIs
    registerAPI('request', _handleRequest);
    registerAPI('downloadFile', _handleDownloadFile);

    // Data APIs
    registerAPI('getApp', _handleGetApp);
    registerAPI('getCurrentPages', _handleGetCurrentPages);

    _logger.info('Standard APIs initialized');
  }

  // Storage API Handlers
  Future<dynamic> _handleSetStorage(Map<String, dynamic> params) async {
    await _storage.setItem(params['key'] as String, params['data']);
    return {};
  }

  Future<dynamic> _handleGetStorage(Map<String, dynamic> params) async {
    final value = await _storage.getItem(params['key'] as String);
    return {'data': value};
  }

  Future<dynamic> _handleRemoveStorage(Map<String, dynamic> params) async {
    await _storage.removeItem(params['key'] as String);
    return {};
  }

  Future<dynamic> _handleClearStorage(Map<String, dynamic> params) async {
    await _storage.clear();
    return {};
  }

  Future<dynamic> _handleGetStorageInfo(Map<String, dynamic> params) async {
    final keys = await _storage.getAllKeys();
    return {
      'keys': keys,
      'currentSize': keys.length,
      'limitSize': 10240,
    };
  }

  // UI API Handlers
  Future<dynamic> _handleShowToast(Map<String, dynamic> params) async {
    _logger.info('Toast: ${params['title']}');
    return {};
  }

  Future<dynamic> _handleShowModal(Map<String, dynamic> params) async {
    _logger.info('Modal: ${params['title']} - ${params['content']}');
    return {
      'confirm': true,
      'cancel': false,
    };
  }

  Future<dynamic> _handleShowLoading(Map<String, dynamic> params) async {
    _logger.info('Loading: ${params['title']}');
    return {};
  }

  Future<dynamic> _handleHideLoading(Map<String, dynamic> params) async {
    return {};
  }

  Future<dynamic> _handleSetNavigationBarTitle(Map<String, dynamic> params) async {
    _logger.info('Set nav title: ${params['title']}');
    return {};
  }

  // System API Handlers
  Future<dynamic> _handleGetSystemInfo(Map<String, dynamic> params) async {
    return {
      'brand': 'MicroApp',
      'model': 'Flutter Device',
      'pixelRatio': 3.0,
      'screenWidth': 375,
      'screenHeight': 812,
      'windowWidth': 375,
      'windowHeight': 812,
      'statusBarHeight': 20,
      'language': 'zh_CN',
      'version': '1.0.0',
      'system': 'Flutter OS',
      'platform': 'devtools',
      'SDKVersion': '1.0.0',
    };
  }

  Future<dynamic> _handleGetNetworkType(Map<String, dynamic> params) async {
    return {'networkType': 'wifi'};
  }

  // Device API Handlers
  Future<dynamic> _handleVibrateShort(Map<String, dynamic> params) async {
    return {};
  }

  Future<dynamic> _handleVibrateLong(Map<String, dynamic> params) async {
    return {};
  }

  // Navigation API Handlers
  Future<dynamic> _handleNavigateTo(Map<String, dynamic> params) async {
    _logger.info('Navigate to: ${params['url']}');
    return {};
  }

  Future<dynamic> _handleNavigateBack(Map<String, dynamic> params) async {
    _logger.info('Navigate back: ${params['delta'] ?? 1}');
    return {};
  }

  Future<dynamic> _handleRedirectTo(Map<String, dynamic> params) async {
    _logger.info('Redirect to: ${params['url']}');
    return {};
  }

  Future<dynamic> _handleSwitchTab(Map<String, dynamic> params) async {
    _logger.info('Switch tab: ${params['url']}');
    return {};
  }

  Future<dynamic> _handleReLaunch(Map<String, dynamic> params) async {
    _logger.info('ReLaunch: ${params['url']}');
    return {};
  }

  // Network API Handlers
  Future<dynamic> _handleRequest(Map<String, dynamic> params) async {
    _logger.info('Request: ${params['url']}');
    return {
      'data': {},
      'statusCode': 200,
      'header': {},
    };
  }

  Future<dynamic> _handleDownloadFile(Map<String, dynamic> params) async {
    _logger.info('Download: ${params['url']}');
    return {'tempFilePath': ''};
  }

  // Data API Handlers
  Future<dynamic> _handleGetApp(Map<String, dynamic> params) async {
    return {};
  }

  Future<dynamic> _handleGetCurrentPages(Map<String, dynamic> params) async {
    return [];
  }
}

/// MicroApp SDK 入口类

import 'package:flutter/material.dart';
import 'config.dart';
import 'runtime.dart';
import '../models/applet.dart';
import '../widgets/applet_container.dart';

class MicroAppSDK {
  static final MicroAppSDK _instance = MicroAppSDK._internal();
  factory MicroAppSDK() => _instance;
  MicroAppSDK._internal();

  static MicroAppSDK get instance => _instance;

  final MicroAppRuntime _runtime = MicroAppRuntime();
  SDKConfig? _config;

  static Future<void> init({
    required String appId,
    required String appSecret,
    required String serverUrl,
    bool debug = false,
    LogLevel logLevel = LogLevel.info,
    int timeout = 30000,
    int maxConcurrentApplets = 3,
  }) async {
    final config = SDKConfig(
      appId: appId,
      appSecret: appSecret,
      serverUrl: serverUrl,
      debug: debug,
      logLevel: logLevel,
      timeout: timeout,
      maxConcurrentApplets: maxConcurrentApplets,
    );
    _instance._config = config;
    await _instance._runtime.init(config);
  }

  static Future<void> launchApplet({
    required String appletId,
    String? version,
    Map<String, String>? query,
    int? scene,
    String? initialPage,
  }) async {
    await _instance._runtime.launchApplet(
      LaunchOptions(
        appletId: appletId,
        version: version,
        query: query,
        scene: scene,
        initialPage: initialPage,
      ),
    );
  }

  static Future<void> closeApplet() async {
    await _instance._runtime.closeApplet();
  }

  static Future<void> preloadApplet(String appletId, [String? version]) async {
    await _instance._runtime.preloadApplet(appletId, version);
  }

  static Future<void> clearCache() async {
    await _instance._runtime.clearCache();
  }

  static AppletInfo? get currentApplet {
    return _instance._runtime.getCurrentApplet();
  }

  static bool get isInitialized {
    return _instance._runtime.getState().initialized;
  }

  static MicroAppRuntime get runtime {
    return _instance._runtime;
  }

  static SDKConfig? get config {
    return _instance._config;
  }
}

Widget microAppletContainer({
  required String appletId,
  String? initialPage,
  Map<String, String>? query,
}) {
  return MicroAppletContainer(
    appletId: appletId,
    initialPage: initialPage,
    query: query,
  );
}

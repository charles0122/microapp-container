/// SDK 配置类

enum LogLevel {
  error,
  warn,
  info,
  debug,
}

class SDKConfig {
  final String appId;
  final String appSecret;
  final String serverUrl;
  final bool debug;
  final LogLevel logLevel;
  final int timeout;
  final int maxConcurrentApplets;

  const SDKConfig({
    required this.appId,
    required this.appSecret,
    required this.serverUrl,
    this.debug = false,
    this.logLevel = LogLevel.info,
    this.timeout = 30000,
    this.maxConcurrentApplets = 3,
  });

  factory SDKConfig.fromJson(Map<String, dynamic> json) {
    return SDKConfig(
      appId: json['appId'] as String,
      appSecret: json['appSecret'] as String,
      serverUrl: json['serverUrl'] as String,
      debug: json['debug'] ?? false,
      logLevel: LogLevel.values.firstWhere(
        (e) => e.name == json['logLevel'],
        orElse: () => LogLevel.info,
      ),
      timeout: json['timeout'] ?? 30000,
      maxConcurrentApplets: json['maxConcurrentApplets'] ?? 3,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'appId': appId,
      'appSecret': appSecret,
      'serverUrl': serverUrl,
      'debug': debug,
      'logLevel': logLevel.name,
      'timeout': timeout,
      'maxConcurrentApplets': maxConcurrentApplets,
    };
  }
}

class LaunchOptions {
  final String appletId;
  final String? version;
  final Map<String, String>? query;
  final int? scene;
  final bool preloaded;
  final String? initialPage;

  const LaunchOptions({
    required this.appletId,
    this.version,
    this.query,
    this.scene,
    this.preloaded = false,
    this.initialPage,
  });

  factory LaunchOptions.fromJson(Map<String, dynamic> json) {
    return LaunchOptions(
      appletId: json['appletId'] as String,
      version: json['version'] as String?,
      query: (json['query'] as Map<String, dynamic>?)?.cast<String, String>(),
      scene: json['scene'] as int?,
      preloaded: json['preloaded'] ?? false,
      initialPage: json['initialPage'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'appletId': appletId,
      'version': version,
      'query': query,
      'scene': scene,
      'preloaded': preloaded,
      'initialPage': initialPage,
    };
  }
}

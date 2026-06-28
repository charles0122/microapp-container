/// 包管理器 - 处理小程序包的下载和管理

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:crypto/crypto.dart';
import '../core/config.dart';
import '../utils/logger.dart';
import '../utils/performance.dart';

class PackageInfo {
  final String url;
  final int size;
  final String hash;
  final String? localPath;
  final DateTime? downloadedAt;

  PackageInfo({
    required this.url,
    required this.size,
    required this.hash,
    this.localPath,
    this.downloadedAt,
  });
}

class PackageManager {
  final SDKConfig config;
  final Logger _logger = Logger();
  final PerformanceTracker _perf = PerformanceTracker();
  final Map<String, PackageInfo> _downloadedPackages = {};
  String? _cacheDir;

  PackageManager(this.config);

  Future<void> init() async {
    _logger.info('Package manager initialized');
    final dir = await getApplicationSupportDirectory();
    _cacheDir = '${dir.path}/microapp_packages';
  }

  Future<PackageInfo> loadPackage(String appletId, [String? version]) async {
    _logger.info('Loading package: $appletId, version: $version');
    final startTime = _perf.startMeasure('package_load');

    // 检查本地缓存
    final cacheKey = version != null ? '$appletId@$version' : appletId;
    final cached = _downloadedPackages[cacheKey];
    if (cached != null) {
      _logger.info('Package found in cache: $cacheKey');
      _perf.endMeasure('package_load', startTime);
      return cached;
    }

    // 从服务器下载（模拟）
    final packageInfo = await _fetchPackageInfo(appletId, version);
    
    _downloadedPackages[cacheKey] = packageInfo;
    final duration = _perf.endMeasure('package_load', startTime);
    _logger.info('Package loaded in ${duration}ms: $cacheKey');

    return packageInfo;
  }

  Future<PackageInfo> _fetchPackageInfo(String appletId, String? version) async {
    // 模拟从服务器获取包信息
    final url = '${config.serverUrl}/api/applets/$appletId/package';
    if (version != null) {
      url.replaceAll('package', 'versions/$version/package');
    }

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'X-App-Id': config.appId,
          'X-App-Secret': config.appSecret,
        },
      ).timeout(Duration(milliseconds: config.timeout));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return PackageInfo(
          url: data['packageUrl'] ?? '',
          size: data['packageSize'] ?? 0,
          hash: data['packageHash'] ?? '',
          downloadedAt: DateTime.now(),
        );
      }
    } catch (e) {
      _logger.warn('Failed to fetch package info: $e, using mock data');
    }

    // 返回模拟数据
    return PackageInfo(
      url: '${config.serverUrl}/applets/$appletId/package.zip',
      size: 102400,
      hash: _generateHash('$appletId:$version'),
      downloadedAt: DateTime.now(),
    );
  }

  String _generateHash(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<void> preloadPackage(String appletId, [String? version]) async {
    _logger.info('Preloading package: $appletId');
    await loadPackage(appletId, version);
  }

  Future<void> clearCache() async {
    _logger.info('Clearing package cache');
    _downloadedPackages.clear();
  }

  Future<void> destroy() async {
    _logger.info('Destroying package manager');
    _downloadedPackages.clear();
  }

  bool isPackageCached(String appletId, [String? version]) {
    final cacheKey = version != null ? '$appletId@$version' : appletId;
    return _downloadedPackages.containsKey(cacheKey);
  }
}

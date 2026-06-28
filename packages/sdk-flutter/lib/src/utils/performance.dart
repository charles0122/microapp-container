/// 性能追踪工具

import 'logger.dart';

class PerformanceTracker {
  final Logger _logger = Logger();
  final Map<String, List<int>> _metrics = {};

  int startMeasure(String name) {
    return DateTime.now().millisecondsSinceEpoch;
  }

  int endMeasure(String name, int startTime) {
    final duration = DateTime.now().millisecondsSinceEpoch - startTime;
    _logger.debug('Performance metric: $name took ${duration}ms');

    _metrics.putIfAbsent(name, () => []);
    _metrics[name]!.add(duration);

    return duration;
  }

  Map<String, dynamic>? getMetrics(String name) {
    final values = _metrics[name];
    if (values == null || values.isEmpty) return null;

    final avg = values.reduce((a, b) => a + b) / values.length;
    final min = values.reduce((a, b) => a < b ? a : b);
    final max = values.reduce((a, b) => a > b ? a : b);

    return {
      'avg': avg,
      'min': min,
      'max': max,
      'count': values.length,
    };
  }

  void clearMetrics() {
    _metrics.clear();
  }
}

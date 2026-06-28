import Foundation
import UIKit

/// 性能追踪器
final class PerformanceTracker {
    
    /// 性能数据点
    private var dataPoints: [String: [PerformancePoint]] = [:]
    
    /// 追踪的开始时间
    private var startTimes: [String: Date] = [:]
    
    /// 性能数据锁
    private let lock = NSLock()
    
    init() {}
    
    // MARK: - 追踪控制
    
    /// 开始追踪
    func beginTracking(_ name: String) {
        lock.lock()
        defer { lock.unlock() }
        
        startTimes[name] = Date()
        Logger.log("Performance tracking started: \(name)", level: .debug)
    }
    
    /// 结束追踪
    func endTracking(_ name: String) {
        lock.lock()
        defer { lock.unlock() }
        
        guard let startTime = startTimes[name] else {
            Logger.log("Performance tracking not started: \(name)", level: .warning)
            return
        }
        
        let duration = Date().timeIntervalSince(startTime)
        addPoint(name: name, duration: duration)
        startTimes.removeValue(forKey: name)
        
        Logger.log("Performance tracking ended: \(name), duration: \(duration * 1000)ms", level: .debug)
    }
    
    /// 记录性能点
    func markPoint(_ name: String, duration: TimeInterval) {
        lock.lock()
        defer { lock.unlock() }
        
        addPoint(name: name, duration: duration)
    }
    
    // MARK: - 数据管理
    
    /// 添加数据点
    private func addPoint(name: String, duration: TimeInterval) {
        if dataPoints[name] == nil {
            dataPoints[name] = []
        }
        
        let point = PerformancePoint(
            name: name,
            duration: duration,
            timestamp: Date()
        )
        
        dataPoints[name]?.append(point)
        
        // 保持最近100个数据点
        if let count = dataPoints[name]?.count, count > 100 {
            dataPoints[name]?.removeFirst(count - 100)
        }
    }
    
    /// 获取数据
    func getData() -> [String: Any] {
        lock.lock()
        defer { lock.unlock() }
        
        var result: [String: Any] = [:]
        
        for (name, points) in dataPoints {
            if !points.isEmpty {
                let durations = points.map { $0.duration }
                result[name] = [
                    "count": points.count,
                    "total": durations.reduce(0, +),
                    "average": durations.reduce(0, +) / Double(durations.count),
                    "min": durations.min() ?? 0,
                    "max": durations.max() ?? 0
                ]
            }
        }
        
        return result
    }
    
    /// 获取指定名称的数据
    func getData(for name: String) -> PerformanceData? {
        lock.lock()
        defer { lock.unlock() }
        
        guard let points = dataPoints[name], !points.isEmpty else {
            return nil
        }
        
        let durations = points.map { $0.duration }
        return PerformanceData(
            name: name,
            count: points.count,
            total: durations.reduce(0, +),
            average: durations.reduce(0, +) / Double(durations.count),
            min: durations.min() ?? 0,
            max: durations.max() ?? 0
        )
    }
    
    /// 获取所有数据
    func getAllData() -> [PerformanceData] {
        lock.lock()
        defer { lock.unlock() }
        
        return dataPoints.compactMap { name, points -> PerformanceData? in
            guard !points.isEmpty else { return nil }
            let durations = points.map { $0.duration }
            return PerformanceData(
                name: name,
                count: points.count,
                total: durations.reduce(0, +),
                average: durations.reduce(0, +) / Double(durations.count),
                min: durations.min() ?? 0,
                max: durations.max() ?? 0
            )
        }
    }
    
    /// 清除数据
    func clear() {
        lock.lock()
        defer { lock.unlock() }
        
        dataPoints.removeAll()
        startTimes.removeAll()
        Logger.log("Performance data cleared", level: .debug)
    }
    
    /// 清除指定名称的数据
    func clear(_ name: String) {
        lock.lock()
        defer { lock.unlock() }
        
        dataPoints.removeValue(forKey: name)
        startTimes.removeValue(forKey: name)
    }
    
    // MARK: - 自动追踪
    
    /// 自动追踪代码块执行
    func track<T>(_ name: String, block: () throws -> T) rethrows -> T {
        beginTracking(name)
        defer { endTracking(name) }
        return try block()
    }
    
    /// 自动追踪异步代码块执行
    func track<T>(_ name: String, block: () async throws -> T) async rethrows -> T {
        beginTracking(name)
        defer { endTracking(name) }
        return try await block()
    }
}

// MARK: - Supporting Types

/// 性能数据点
struct PerformancePoint {
    let name: String
    let duration: TimeInterval
    let timestamp: Date
}

/// 性能数据
struct PerformanceData {
    let name: String
    let count: Int
    let total: TimeInterval
    let average: TimeInterval
    let min: TimeInterval
    let max: TimeInterval
    
    var formattedAverage: String {
        return String(format: "%.2fms", average * 1000)
    }
    
    var formattedTotal: String {
        return String(format: "%.2fms", total * 1000)
    }
    
    var formattedMin: String {
        return String(format: "%.2fms", min * 1000)
    }
    
    var formattedMax: String {
        return String(format: "%.2fms", max * 1000)
    }
}

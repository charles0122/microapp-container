import Foundation
import os.log

/// 日志工具
public final class Logger {
    
    /// 日志级别
    public enum Level: Int, Comparable {
        case debug = 0
        case info = 1
        case warning = 2
        case error = 3
        
        var prefix: String {
            switch self {
            case .debug: return "🔍 [DEBUG]"
            case .info: return "ℹ️ [INFO]"
            case .warning: return "⚠️ [WARNING]"
            case .error: return "❌ [ERROR]"
            }
        }
        
        public static func < (lhs: Level, rhs: Level) -> Bool {
            return lhs.rawValue < rhs.rawValue
        }
    }
    
    /// 是否启用日志
    public static var enabled: Bool = true
    
    /// 当前日志级别
    public static var logLevel: Level = .debug
    
    /// 日期格式
    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss.SSS"
        return formatter
    }()
    
    /// OSLog实例
    private static let osLog = OSLog(subsystem: "com.microapp.sdk", category: "MicroAppSDK")
    
    /// 输出日志
    public static func log(_ message: String, level: Level = .info, file: String = #file, function: String = #function, line: Int = #line) {
        guard enabled else { return }
        guard level >= logLevel else { return }
        
        let fileName = (file as NSString).lastPathComponent
        let timestamp = dateFormatter.string(from: Date())
        
        #if DEBUG
        let logMessage = "\(timestamp) \(level.prefix) [\(fileName):\(line)] \(function) - \(message)"
        print(logMessage)
        #endif
        
        // 使用OSLog输出
        let osLogType: OSLogType
        switch level {
        case .debug: osLogType = .debug
        case .info: osLogType = .info
        case .warning: osLogType = .default
        case .error: osLogType = .error
        }
        
        os_log("%{public}@", log: osLog, type: osLogType, message)
    }
    
    /// 调试日志
    public static func debug(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        log(message, level: .debug, file: file, function: function, line: line)
    }
    
    /// 信息日志
    public static func info(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        log(message, level: .info, file: file, function: function, line: line)
    }
    
    /// 警告日志
    public static func warning(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        log(message, level: .warning, file: file, function: function, line: line)
    }
    
    /// 错误日志
    public static func error(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        log(message, level: .error, file: file, function: function, line: line)
    }
    
    /// 分组开始
    public static func beginGroup(_ name: String) {
        #if DEBUG
        print("━━━━━━━ \(name) ━━━━━━━")
        #endif
    }
    
    /// 分组结束
    public static func endGroup() {
        #if DEBUG
        print("━━━━━━━━━━━━━━━━━━━━━━")
        #endif
    }
}

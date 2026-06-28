import UIKit

/// UIColor 十六进制扩展
extension UIColor {
    
    /// 从十六进制字符串创建颜色
    /// 支持格式: #RGB, #RRGGBB, #AARRGGBB, RGB, RRGGBB, AARRGGBB
    public static func fromHex(_ hex: String) -> UIColor {
        return mp_fromHex(hex)
    }
    
    /// 从十六进制整数创建颜色
    public static func fromHex(_ hex: Int) -> UIColor {
        return mp_fromHex(hex)
    }
    
    /// 转换为十六进制字符串
    func toHex(includeAlpha: Bool = false) -> String {
        var r: CGFloat = 0
        var g: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0
        
        getRed(&r, green: &g, blue: &b, alpha: &a)
        
        if includeAlpha {
            return String(format: "#%02X%02X%02X%02X",
                          Int(a * 255),
                          Int(r * 255),
                          Int(g * 255),
                          Int(b * 255))
        } else {
            return String(format: "#%02X%02X%02X",
                          Int(r * 255),
                          Int(g * 255),
                          Int(b * 255))
        }
    }
    
    /// 获取 RGBA 组件
    func rgbaComponents() -> (red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        var r: CGFloat = 0
        var g: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0
        getRed(&r, green: &g, blue: &b, alpha: &a)
        return (r, g, b, a)
    }
    
    /// 获取 HSBA 组件
    func hsbaComponents() -> (hue: CGFloat, saturation: CGFloat, brightness: CGFloat, alpha: CGFloat) {
        var h: CGFloat = 0
        var s: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0
        getHue(&h, saturation: &s, brightness: &b, alpha: &a)
        return (h, s, b, a)
    }
    
    /// 调整亮度
    func adjustingBrightness(by factor: CGFloat) -> UIColor {
        let (h, s, b, a) = hsbaComponents()
        let newBrightness = max(0, min(1, b + factor))
        return UIColor(hue: h, saturation: s, brightness: newBrightness, alpha: a)
    }
    
    /// 变亮
    func lighter(by percentage: CGFloat = 0.2) -> UIColor {
        return adjustingBrightness(by: percentage)
    }
    
    /// 变暗
    func darker(by percentage: CGFloat = 0.2) -> UIColor {
        return adjustingBrightness(by: -percentage)
    }
    
    /// 设置透明度
    func withAlpha(_ alpha: CGFloat) -> UIColor {
        return withAlphaComponent(alpha)
    }
}

// MARK: - 预定义颜色

extension UIColor {
    
    /// 微信绿色
    public static let wxGreen = UIColor(red: 0, green: 0.686, blue: 0.078, alpha: 1)
    
    /// 微信主题色
    public static let wxPrimary = UIColor(red: 0, green: 0.478, blue: 1, alpha: 1)
    
    /// 警告红色
    public static let warningRed = UIColor(red: 1, green: 0.078, blue: 0.078, alpha: 1)
    
    /// 成功绿色
    public static let successGreen = UIColor(red: 0.039, green: 0.784, blue: 0.176, alpha: 1)
    
    /// 信息蓝色
    public static let infoBlue = UIColor(red: 0, green: 0.478, blue: 1, alpha: 1)
    
    /// 文字灰色
    public static let textGray = UIColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1)
    
    /// 边框灰色
    public static let borderGray = UIColor(red: 0.8, green: 0.8, blue: 0.8, alpha: 1)
    
    /// 背景灰色
    public static let backgroundGray = UIColor(red: 0.95, green: 0.95, blue: 0.95, alpha: 1)
}

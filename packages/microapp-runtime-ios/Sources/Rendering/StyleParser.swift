import UIKit

/// WXSS 样式解析器
public class StyleParser {
    
    public init() {}
    
    /// 解析 WXSS 样式
    public func parse(_ wxss: String) -> [String: [String: Any]] {
        var styles: [String: [String: Any]] = [:]
        
        // 分割选择器和样式
        let pattern = #"([^{}]+)\{([^{}]*)\}"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else {
            return styles
        }
        
        let matches = regex.matches(in: wxss, options: [], range: NSRange(wxss.startIndex..., in: wxss))
        
        for match in matches {
            guard let selectorRange = Range(match.range(at: 1), in: wxss),
                  let styleRange = Range(match.range(at: 2), in: wxss) else {
                continue
            }
            
            let selector = String(wxss[selectorRange]).trimmingCharacters(in: .whitespacesAndNewlines)
            let styleString = String(wxss[styleRange])
            
            styles[selector] = parseStyleDeclaration(styleString)
        }
        
        return styles
    }
    
    /// 解析样式声明
    public func parseStyleDeclaration(_ styleString: String) -> [String: Any] {
        var styles: [String: Any] = [:]
        
        let declarations = styleString.split(separator: ";")
        for declaration in declarations {
            let parts = declaration.split(separator: ":", maxSplits: 1)
            if parts.count == 2 {
                let property = parts[0].trimmingCharacters(in: .whitespaces)
                    .replacingOccurrences(of: "-", with: "")
                    .lowercased()
                let value = parts[1].trimmingCharacters(in: .whitespaces)
                styles[property] = convertValue(property: property, value: value)
            }
        }
        
        return styles
    }
    
    /// 转换属性值
    public func convertValue(property: String, value: String) -> Any {
        switch property {
        case "color", "backgroundcolor", "bordercolor":
            return UIColor.mp_fromHex(value)
        case "fontsize":
            return convertUnit(value)
        case "width", "height", "margin", "padding", "margintop", "marginbottom", "marginleft", "marginright", "paddingtop", "paddingbottom", "paddingleft", "paddingright":
            return convertUnit(value)
        case "display":
            return value
        case "flexdirection":
            return value == "column" ? NSNumber(value: 1) : NSNumber(value: 0)
        case "justifycontent":
            return flexJustifyContent(value)
        case "alignitems":
            return flexAlignItems(value)
        case "flexwrap":
            return value == "wrap" ? true : false
        case "flexshr", "flexgrow":
            if let num = Double(value) {
                return NSNumber(value: num)
            }
            return NSNumber(value: 0)
        case "alignself":
            return flexAlignSelf(value)
        case "borderradius", "bordertopleftradius", "bordertoprightradius", "borderbottomleftradius", "borderbottomrightradius":
            return convertUnit(value)
        case "borderwidth", "bordertopwidth", "borderbottomwidth", "borderleftwidth", "borderrightwidth":
            return convertUnit(value)
        case "opacity":
            if let opacity = Double(value) {
                return CGFloat(opacity)
            }
            return CGFloat(1.0)
        case "zindex":
            if let zIndex = Int(value) {
                return zIndex
            }
            return 0
        case "textalign":
            return value
        case "lineheight":
            return convertUnit(value)
        case "letterSpacing", "letterspacing":
            return convertUnit(value)
        case "overflow":
            return value
        case "position":
            return value
        case "top", "left", "right", "bottom":
            return convertUnit(value)
        default:
            return value
        }
    }
    
    /// 转换单位
    public func convertUnit(_ value: String) -> CGFloat {
        if value.hasSuffix("rpx") {
            let number = Double(value.replacingOccurrences(of: "rpx", with: "")) ?? 0
            // 假设屏幕宽度为 750rpx
            return CGFloat(number * UIScreen.main.bounds.width / 750.0)
        } else if value.hasSuffix("px") {
            return CGFloat(Double(value.replacingOccurrences(of: "px", with: "")) ?? 0)
        } else if value.hasSuffix("%") {
            return CGFloat(Double(value.replacingOccurrences(of: "%", with: "")) ?? 0)
        } else if value == "auto" {
            return CGFloat(-1) // 特殊标记
        } else {
            return CGFloat(Double(value) ?? 0)
        }
    }
    
    /// Flex justify-content
    public func flexJustifyContent(_ value: String) -> NSNumber {
        switch value {
        case "flex-start": return 0
        case "center": return 1
        case "flex-end": return 2
        case "space-between": return 3
        case "space-around": return 4
        case "space-evenly": return 5
        default: return 0
        }
    }
    
    /// Flex align-items
    public func flexAlignItems(_ value: String) -> NSNumber {
        switch value {
        case "stretch": return 0
        case "flex-start": return 1
        case "flex-end": return 2
        case "center": return 3
        case "baseline": return 4
        default: return 0
        }
    }
    
    /// Flex align-self
    public func flexAlignSelf(_ value: String) -> NSNumber {
        switch value {
        case "auto": return 0
        case "flex-start": return 1
        case "flex-end": return 2
        case "center": return 3
        case "stretch": return 4
        case "baseline": return 5
        default: return 0
        }
    }
}

/// UIView 样式扩展
extension UIView {
    
    private static var mpStyleKey: UInt8 = 0
    
    /// 应用 WXSS 样式字符串
    public func mp_applyStyle(_ styleString: String) {
        let styles = StyleParser().parseStyleDeclaration(styleString)
        mp_applyStyles(styles)
    }
    
    /// 应用类名样式
    public func mp_applyClassName(_ className: String, context: PageContext) {
        let classNames = className.split(separator: " ")
        for name in classNames {
            let trimmed = String(name)
            if let styles = context.pageStyles[trimmed] {
                mp_applyStyles(styles)
            }
        }
    }
    
    /// 应用样式字典
    public func mp_applyStyles(_ styles: [String: Any]) {
        // 应用 flex 布局
        if let display = styles["display"] as? String, display == "flex" {
            applyFlexLayout(styles)
        }
        
        // 应用颜色
        if let color = styles["color"] as? UIColor {
            if let label = self as? UILabel {
                label.textColor = color
            } else if let button = self as? UIButton {
                button.setTitleColor(color, for: .normal)
            }
        }
        
        if let bgColor = styles["backgroundcolor"] as? UIColor {
            backgroundColor = bgColor
        }
        
        // 应用边框颜色
        if let borderColor = styles["bordercolor"] as? UIColor {
            layer.borderColor = borderColor.cgColor
        }
        
        // 应用边框宽度
        if let borderWidth = styles["borderwidth"] as? CGFloat {
            layer.borderWidth = borderWidth
        }
        
        // 应用字体大小
        if let fontSize = styles["fontsize"] as? CGFloat {
            if let label = self as? UILabel {
                label.font = UIFont.systemFont(ofSize: fontSize)
            } else if let button = self as? UIButton {
                button.titleLabel?.font = UIFont.systemFont(ofSize: fontSize)
            } else if let textField = self as? UITextField {
                textField.font = UIFont.systemFont(ofSize: fontSize)
            }
        }
        
        // 应用圆角
        if let borderRadius = styles["borderradius"] as? CGFloat {
            layer.cornerRadius = borderRadius
            clipsToBounds = true
        }
        
        // 应用透明度
        if let opacity = styles["opacity"] as? CGFloat {
            alpha = opacity
        }
        
        // 应用 Z-index
        if let zIndex = styles["zindex"] as? Int {
            layer.zPosition = CGFloat(zIndex)
        }
        
        // 应用位置
        if let position = styles["position"] as? String {
            applyPosition(position, styles: styles)
        }
    }
    
    /// 应用 Flexbox 布局
    public func applyFlexLayout(_ styles: [String: Any]) {
        // 创建 flex 容器
        if layer.sublayers == nil || !layer.sublayers!.contains(where: { $0 is FlexLayoutLayer }) {
            let flexLayer = FlexLayoutLayer()
            flexLayer.flexContainer = self
            layer.addSublayer(flexLayer)
        }
        
        // 获取 flex 属性
        let flexDirection = (styles["flexdirection"] as? NSNumber)?.intValue ?? 0
        let justifyContent = (styles["justifycontent"] as? NSNumber)?.intValue ?? 0
        let alignItems = (styles["alignitems"] as? NSNumber)?.intValue ?? 0
        let flexWrap = (styles["flexwrap"] as? Bool) ?? false
        
        // 应用布局约束
        applyFlexConstraints(
            direction: flexDirection,
            justify: justifyContent,
            align: alignItems,
            wrap: flexWrap,
            styles: styles
        )
    }
    
    private func applyFlexConstraints(direction: Int, justify: Int, align: Int, wrap: Bool, styles: [String: Any]) {
        // 使用 Masonry/SnapKit 进行布局的占位
        // 实际实现需要结合 Masonry
        
        translatesAutoresizingMaskIntoConstraints = false
        
        var constraints: [NSLayoutConstraint] = []
        
        // 主轴方向
        let isColumn = direction == 1
        
        // 应用 margin
        if let marginLeft = styles["marginleft"] as? CGFloat, marginLeft >= 0 {
            constraints.append(leadingAnchor.constraint(equalTo: superview!.leadingAnchor, constant: marginLeft))
        }
        if let marginRight = styles["marginright"] as? CGFloat, marginRight >= 0 {
            if let _ = styles["marginleft"] {
                // 已有 marginleft，忽略
            } else {
                // 计算右侧边距
            }
        }
        if let marginTop = styles["margintop"] as? CGFloat, marginTop >= 0 {
            constraints.append(topAnchor.constraint(equalTo: superview!.topAnchor, constant: marginTop))
        }
        if let marginBottom = styles["marginbottom"] as? CGFloat, marginBottom >= 0 {
            // 处理
        }
        
        // 应用 width/height
        if let width = styles["width"] as? CGFloat, width >= 0 {
            constraints.append(widthAnchor.constraint(equalToConstant: width))
        }
        if let height = styles["height"] as? CGFloat, height >= 0 {
            constraints.append(heightAnchor.constraint(equalToConstant: height))
        }
        
        // 应用 flex 属性
        if let flexGrow = styles["flexshr"] as? NSNumber {
            let priority: UILayoutPriority = flexGrow.doubleValue > 0 ? .defaultHigh : .defaultLow
            // 处理 flex-grow
        }
        
        NSLayoutConstraint.activate(constraints)
    }
    
    private func applyPosition(_ position: String, styles: [String: Any]) {
        switch position {
        case "relative":
            // 默认定位
            break
        case "absolute":
            translatesAutoresizingMaskIntoConstraints = false
            
            var constraints: [NSLayoutConstraint] = []
            
            if let top = styles["top"] as? CGFloat {
                constraints.append(topAnchor.constraint(equalTo: superview!.topAnchor, constant: top))
            }
            if let left = styles["left"] as? CGFloat {
                constraints.append(leadingAnchor.constraint(equalTo: superview!.leadingAnchor, constant: left))
            }
            if let right = styles["right"] as? CGFloat {
                constraints.append(trailingAnchor.constraint(equalTo: superview!.trailingAnchor, constant: -right))
            }
            if let bottom = styles["bottom"] as? CGFloat {
                constraints.append(bottomAnchor.constraint(equalTo: superview!.bottomAnchor, constant: -bottom))
            }
            
            NSLayoutConstraint.activate(constraints)
        default:
            break
        }
    }
}

/// Flex 布局 Layer
class FlexLayoutLayer: CALayer {
    weak var flexContainer: UIView?
    
    override func layoutSublayers() {
        super.layoutSublayers()
        // 实现 flex 布局逻辑
    }
}

/// UIColor 扩展
extension UIColor {
    /// 从十六进制字符串创建颜色
    public static func mp_fromHex(_ hex: String) -> UIColor {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        
        // 处理 rgba 格式
        if hexSanitized.count == 8 {
            var rgb: UInt64 = 0
            Scanner(string: hexSanitized).scanHexInt64(&rgb)
            
            let r = CGFloat((rgb & 0xFF000000) >> 24) / 255.0
            let g = CGFloat((rgb & 0x00FF0000) >> 16) / 255.0
            let b = CGFloat((rgb & 0x0000FF00) >> 8) / 255.0
            let a = CGFloat(rgb & 0x000000FF) / 255.0
            
            return UIColor(red: r, green: g, blue: b, alpha: a)
        }
        
        var rgb: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&rgb)
        
        let r: CGFloat
        let g: CGFloat
        let b: CGFloat
        
        switch hexSanitized.count {
        case 3: // RGB (12-bit)
            r = CGFloat((rgb & 0xF00) >> 8) / 15.0
            g = CGFloat((rgb & 0x0F0) >> 4) / 15.0
            b = CGFloat(rgb & 0x00F) / 15.0
        case 6: // RGB (24-bit)
            r = CGFloat((rgb & 0xFF0000) >> 16) / 255.0
            g = CGFloat((rgb & 0x00FF00) >> 8) / 255.0
            b = CGFloat(rgb & 0x0000FF) / 255.0
        default:
            r = 0
            g = 0
            b = 0
        }
        
        return UIColor(red: r, green: g, blue: b, alpha: 1.0)
    }
    
    /// 从十六进制整数创建颜色
    public static func mp_fromHex(_ hex: Int) -> UIColor {
        let r = CGFloat((hex >> 16) & 0xFF) / 255.0
        let g = CGFloat((hex >> 8) & 0xFF) / 255.0
        let b = CGFloat(hex & 0xFF) / 255.0
        return UIColor(red: r, green: g, blue: b, alpha: 1.0)
    }
}

import UIKit

/// 组件映射协议
public protocol ComponentMapper {
    func mapToView(_ node: VNode, context: PageContext) -> UIView
}

/// 组件映射管理器
public class ComponentMapperManager {
    public static let shared = ComponentMapperManager()
    
    private var mappers: [String: ComponentMapper] = [:]
    
    private init() {
        registerDefaultMappers()
    }
    
    private func registerDefaultMappers() {
        register("view", ViewMapper())
        register("text", TextMapper())
        register("button", ButtonMapper())
        register("image", ImageMapper())
        register("input", InputMapper())
        register("checkbox", CheckboxMapper())
        register("switch", SwitchMapper())
        register("scroll-view", ScrollViewMapper())
        register("swiper", SwiperMapper())
        register("navigator", NavigatorMapper())
        register("icon", IconMapper())
        register("progress", ProgressMapper())
        register("block", BlockMapper())
        register("template", TemplateMapper())
    }
    
    public func register(_ tag: String, _ mapper: ComponentMapper) {
        mappers[tag] = mapper
    }
    
    public func get(_ tag: String) -> ComponentMapper? {
        return mappers[tag]
    }
    
    public func unregister(_ tag: String) {
        mappers.removeValue(forKey: tag)
    }
}

// MARK: - View Mapper

public class ViewMapper: ComponentMapper {
    public func mapToView(_ node: VNode, context: PageContext) -> UIView {
        let view = MpView()
        view.mp_pageContext = context
        view.mp_tagName = node.tag
        
        // 设置样式
        if let style = node.attrs["style"] as? String {
            view.mp_applyStyle(style)
        }
        
        // 设置类名样式
        if let className = node.attrs["class"] as? String {
            view.mp_applyClassName(className, context: context)
        }
        
        // 设置 id
        if let id = node.attrs["id"] as? String {
            view.mp_id = id
        }
        
        // 设置 dataset
        if let datasetStr = node.attrs["data-*"] as? String {
            view.mp_dataset = parseDataset(datasetStr)
        }
        
        // 设置子视图
        for child in node.children {
            let childView = ComponentMapperManager.shared.get(child.tag)?.mapToView(child, context: context)
            if let childView = childView {
                view.addSubview(childView)
            }
        }
        
        // 处理 hidden
        if let hidden = node.attrs["hidden"] as? Bool, hidden {
            view.isHidden = true
        }
        
        return view
    }
    
    private func parseDataset(_ str: String) -> [String: Any] {
        var dataset: [String: Any] = [:]
        let pattern = #"data-([a-zA-Z0-9-]+)\s*=\s*[\"']([^\"']*)[\"']"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return dataset
        }
        
        let range = NSRange(str.startIndex..., in: str)
        let matches = regex.matches(in: str, range: range)
        
        for match in matches {
            guard let keyRange = Range(match.range(at: 1), in: str),
                  let valueRange = Range(match.range(at: 2), in: str) else {
                continue
            }
            let key = String(str[keyRange])
            let value = String(str[valueRange])
            dataset[key] = value
        }
        
        return dataset
    }
}

// MARK: - Text Mapper

public class TextMapper: ComponentMapper {
    public func mapToView(_ node: VNode, context: PageContext) -> UIView {
        let label = MpText()
        label.mp_pageContext = context
        label.mp_tagName = node.tag
        
        // 处理文本内容
        if let text = node.text {
            label.text = text
        } else {
            // 处理子节点（可能包含插值表达式）
            var content = ""
            for child in node.children {
                if child.tag == "text", let text = child.text {
                    content += text
                } else if let text = child.text {
                    // 处理插值
                    let value = context.evaluateExpression(text)
                    content += "\(value ?? "")"
                }
            }
            label.text = content
        }
        
        // 处理 selectable
        if let selectable = node.attrs["selectable"] as? Bool {
            label.isUserInteractionEnabled = selectable
        }
        
        // 处理 space
        if let space = node.attrs["space"] as? String {
            switch space {
            case "nbsp":
                label.text = label.text?.replacingOccurrences(of: " ", with: "\u{00A0}")
            case "ensp":
                label.text = label.text?.replacingOccurrences(of: " ", with: "\u{2002}")
            case "emsp":
                label.text = label.text?.replacingOccurrences(of: " ", with: "\u{2003}")
            default:
                break
            }
        }
        
        // 处理 decode
        if let decode = node.attrs["decode"] as? Bool, decode {
            label.text = label.text?.replacingOccurrences(of: "&nbsp;", with: "\u{00A0}")
                .replacingOccurrences(of: "&lt;", with: "<")
                .replacingOccurrences(of: "&gt;", with: ">")
                .replacingOccurrences(of: "&amp;", with: "&")
        }
        
        // 应用样式
        if let style = node.attrs["style"] as? String {
            label.mp_applyStyle(style)
        }
        
        return label
    }
}

// MARK: - Button Mapper

public class ButtonMapper: ComponentMapper {
    public func mapToView(_ node: VNode, context: PageContext) -> UIView {
        let button = MpButton()
        button.mp_pageContext = context
        button.mp_tagName = node.tag
        
        // 处理 size
        if let size = node.attrs["size"] as? String {
            switch size {
            case "mini":
                button.titleLabel?.font = UIFont.systemFont(ofSize: 13)
                button.contentEdgeInsets = UIEdgeInsets(top: 4, left: 8, bottom: 4, right: 8)
            default:
                break
            }
        }
        
        // 处理 type
        if let type = node.attrs["type"] as? String {
            switch type {
            case "primary":
                button.backgroundColor = UIColor(red: 0, green: 0.478, blue: 1, alpha: 1)
                button.setTitleColor(.white, for: .normal)
            case "default":
                button.backgroundColor = .white
                button.setTitleColor(.black, for: .normal)
                button.layer.borderWidth = 0.5
                button.layer.borderColor = UIColor.lightGray.cgColor
            case "warn":
                button.backgroundColor = UIColor(red: 1, green: 0.078, blue: 0.078, alpha: 1)
                button.setTitleColor(.white, for: .normal)
            default:
                break
            }
        }
        
        // 设置文本
        var buttonText = ""
        for child in node.children {
            if child.tag == "text", let text = child.text {
                buttonText += text
            }
        }
        button.setTitle(buttonText, for: .normal)
        
        // 处理 plain
        if let plain = node.attrs["plain"] as? Bool, plain {
            button.backgroundColor = .white
            button.layer.borderWidth = 1
            button.layer.borderColor = UIColor(red: 0, green: 0.478, blue: 1, alpha: 1).cgColor
            button.setTitleColor(UIColor(red: 0, green: 0.478, blue: 1, alpha: 1), for: .normal)
        }
        
        // 处理 disabled
        if let disabled = node.attrs["disabled"] as? Bool, disabled {
            button.isEnabled = false
            button.alpha = 0.6
        }
        
        // 处理点击事件
        if let bindtap = node.attrs["bindtap"] as? String {
            button.addTarget(context, action: NSSelectorFromString(bindtap), for: .touchUpInside)
        }
        
        if let catchtap = node.attrs["catchtap"] as? String {
            button.addTarget(context, action: NSSelectorFromString(catchtap), for: .touchUpInside)
        }
        
        // 处理 loading
        if let loading = node.attrs["loading"] as? Bool, loading {
            button.showsLoadingIndicator()
        }
        
        // 应用样式
        if let style = node.attrs["style"] as? String {
            button.mp_applyStyle(style)
        }
        
        return button
    }
}

// MARK: - Image Mapper

public class ImageMapper: ComponentMapper {
    public func mapToView(_ node: VNode, context: PageContext) -> UIView {
        let imageView = MpImage()
        imageView.mp_pageContext = context
        imageView.mp_tagName = node.tag
        
        // 加载图片
        if let src = node.attrs["src"] as? String {
            imageView.mp_loadImage(src)
        }
        
        // 处理 mode
        if let mode = node.attrs["mode"] as? String {
            imageView.mp_mode = mode
        }
        
        // 处理 lazy-load
        if let lazyLoad = node.attrs["lazy-load"] as? Bool, lazyLoad {
            imageView.contentMode = .scaleAspectFit
        }
        
        // 应用样式
        if let style = node.attrs["style"] as? String {
            imageView.mp_applyStyle(style)
        }
        
        return imageView
    }
}

// MARK: - Input Mapper

public class InputMapper: ComponentMapper {
    public func mapToView(_ node: VNode, context: PageContext) -> UIView {
        let textField = MpInput()
        textField.mp_pageContext = context
        textField.mp_tagName = node.tag
        
        // 占位符
        textField.placeholder = node.attrs["placeholder"] as? String
        
        // 处理 type
        if let type = node.attrs["type"] as? String {
            switch type {
            case "text":
                textField.keyboardType = .default
            case "number":
                textField.keyboardType = .numberPad
            case "digit":
                textField.keyboardType = .decimalPad
            case "idcard":
                textField.keyboardType = .default
            default:
                break
            }
        }
        
        // 处理 password
        if let password = node.attrs["password"] as? Bool, password {
            textField.isSecureTextEntry = true
        }
        
        // 处理 disabled
        if let disabled = node.attrs["disabled"] as? Bool, disabled {
            textField.isEnabled = false
        }
        
        // 处理输入事件
        if let bindinput = node.attrs["bindinput"] as? String {
            textField.addTarget(context, action: NSSelectorFromString(bindinput), for: .editingChanged)
        }
        
        if let bindblur = node.attrs["bindblur"] as? String {
            textField.addTarget(context, action: NSSelectorFromString(bindblur), for: .editingDidEnd)
        }
        
        if let bindfocus = node.attrs["bindfocus"] as? String {
            textField.addTarget(context, action: NSSelectorFromString(bindfocus), for: .editingDidBegin)
        }
        
        if let bindconfirm = node.attrs["bindconfirm"] as? String {
            textField.addTarget(context, action: NSSelectorFromString(bindconfirm), for: .editingDidEndOnExit)
        }
        
        // 应用样式
        if let style = node.attrs["style"] as? String {
            textField.mp_applyStyle(style)
        }
        
        return textField
    }
}

// MARK: - Checkbox Mapper

public class CheckboxMapper: ComponentMapper {
    public func mapToView(_ node: VNode, context: PageContext) -> UIView {
        let checkbox = MpCheckbox()
        checkbox.mp_pageContext = context
        checkbox.mp_tagName = node.tag
        
        if let checked = node.attrs["checked"] as? Bool {
            checkbox.isChecked = checked
        }
        
        if let disabled = node.attrs["disabled"] as? Bool, disabled {
            checkbox.isEnabled = false
        }
        
        if let value = node.attrs["value"] as? String {
            checkbox.value = value
        }
        
        if let bindchange = node.attrs["bindchange"] as? String {
            checkbox.onCheckedChange = { isChecked in
                context.callMethod(bindchange, args: ["value": isChecked])
            }
        }
        
        return checkbox
    }
}

// MARK: - Switch Mapper

public class SwitchMapper: ComponentMapper {
    public func mapToView(_ node: VNode, context: PageContext) -> UIView {
        let switchControl = MpSwitch()
        switchControl.mp_pageContext = context
        switchControl.mp_tagName = node.tag
        
        if let checked = node.attrs["checked"] as? Bool {
            switchControl.isOn = checked
        }
        
        if let disabled = node.attrs["disabled"] as? Bool, disabled {
            switchControl.isEnabled = false
        }
        
        if let color = node.attrs["color"] as? String {
            switchControl.onTintColor = UIColor.mp_fromHex(color)
        }
        
        if let bindchange = node.attrs["bindchange"] as? String {
            switchControl.addTarget(context, action: NSSelectorFromString(bindchange), for: .valueChanged)
        }
        
        return switchControl
    }
}

// MARK: - ScrollView Mapper

public class ScrollViewMapper: ComponentMapper {
    public func mapToView(_ node: VNode, context: PageContext) -> UIView {
        let scrollView = MpScrollView()
        scrollView.mp_pageContext = context
        scrollView.mp_tagName = node.tag
        
        // 滚动方向
        if let scrollX = node.attrs["scroll-x"] as? Bool, scrollX {
            scrollView.showsHorizontalScrollIndicator = true
            scrollView.alwaysBounceHorizontal = true
        } else {
            scrollView.showsHorizontalScrollIndicator = false
        }
        
        if let scrollY = node.attrs["scroll-y"] as? Bool, scrollY {
            scrollView.showsVerticalScrollIndicator = true
            scrollView.alwaysBounceVertical = true
        } else {
            scrollView.showsVerticalScrollIndicator = false
        }
        
        // 下拉刷新
        if let enablePullDownRefresh = node.attrs["enablePullDownRefresh"] as? Bool, enablePullDownRefresh {
            let refreshControl = UIRefreshControl()
            scrollView.refreshControl = refreshControl
            refreshControl.addTarget(context, action: NSSelectorFromString("onPullDownRefresh"), for: .valueChanged)
        }
        
        // 设置下拉刷新样式
        if let refresherTriggered = node.attrs["refresher-triggered"] as? Bool {
            scrollView.refreshControl?.isRefreshing = refresherTriggered
        }
        
        // 子视图
        for child in node.children {
            let childView = ComponentMapperManager.shared.get(child.tag)?.mapToView(child, context: context)
            if let childView = childView {
                scrollView.addSubview(childView)
            }
        }
        
        return scrollView
    }
}

// MARK: - Swiper Mapper

public class SwiperMapper: ComponentMapper {
    public func mapToView(_ node: VNode, context: PageContext) -> UIView {
        let swiper = SwiperView()
        swiper.mp_pageContext = context
        swiper.mp_tagName = node.tag
        
        // 处理自动播放
        if let autoplay = node.attrs["autoplay"] as? Bool {
            swiper.autoplay = autoplay
        }
        
        // 处理指示器
        if let indicatorDots = node.attrs["indicator-dots"] as? Bool {
            swiper.showsIndicator = indicatorDots
        }
        
        // 处理间隔
        if let interval = node.attrs["interval"] as? Int {
            swiper.interval = TimeInterval(interval)
        }
        
        // 处理循环
        if let circular = node.attrs["circular"] as? Bool {
            swiper.circular = circular
        }
        
        // 子视图
        for child in node.children {
            if child.tag == "swiper-item" {
                let swiperItem = SwiperItemView()
                for subchild in child.children {
                    let subview = ComponentMapperManager.shared.get(subchild.tag)?.mapToView(subchild, context: context)
                    if let subview = subview {
                        swiperItem.addSubview(subview)
                    }
                }
                swiper.addItem(swiperItem)
            }
        }
        
        return swiper
    }
}

// MARK: - Navigator Mapper

public class NavigatorMapper: ComponentMapper {
    public func mapToView(_ node: VNode, context: PageContext) -> UIView {
        let button = UIButton(type: .system)
        button.mp_pageContext = context
        button.mp_tagName = node.tag
        
        // 设置文本
        var text = node.attrs["inner-text"] as? String ?? ""
        if text.isEmpty {
            for child in node.children {
                if child.tag == "text", let childText = child.text {
                    text += childText
                }
            }
        }
        button.setTitle(text, for: .normal)
        
        // 处理跳转
        if let url = node.attrs["url"] as? String {
            button.addTarget(context, action: NSSelectorFromString("navigateTo:\(url)"), for: .touchUpInside)
        }
        
        // 处理 open-type
        if let openType = node.attrs["open-type"] as? String {
            switch openType {
            case "navigate":
                button.tag = 0
            case "redirect":
                button.tag = 1
            case "switchTab":
                button.tag = 2
            case "navigateBack":
                button.tag = 3
            case "reLaunch":
                button.tag = 4
            default:
                button.tag = 0
            }
        }
        
        return button
    }
}

// MARK: - Icon Mapper

public class IconMapper: ComponentMapper {
    public func mapToView(_ node: VNode, context: PageContext) -> UIView {
        let imageView = UIImageView()
        imageView.mp_pageContext = context
        imageView.mp_tagName = node.tag
        
        // 设置图标类型
        if let type = node.attrs["type"] as? String {
            imageView.image = UIImage.mp_icon(type)
        }
        
        // 设置大小
        if let size = node.attrs["size"] as? String {
            let sizeValue = StyleParser().convertUnit(size)
            imageView.frame = CGRect(x: 0, y: 0, width: sizeValue, height: sizeValue)
        }
        
        // 设置颜色
        if let color = node.attrs["color"] as? String {
            imageView.tintColor = UIColor.mp_fromHex(color)
        }
        
        return imageView
    }
}

// MARK: - Progress Mapper

public class ProgressMapper: ComponentMapper {
    public func mapToView(_ node: VNode, context: PageContext) -> UIView {
        let progressView = ProgressView()
        progressView.mp_pageContext = context
        progressView.mp_tagName = node.tag
        
        // 设置进度
        if let percent = node.attrs["percent"] as? Double {
            progressView.progress = CGFloat(percent / 100.0)
        }
        
        // 设置是否显示进度条
        if let showInfo = node.attrs["show-info"] as? Bool {
            progressView.showInfo = showInfo
        }
        
        // 设置线条宽度
        if let strokeWidth = node.attrs["stroke-width"] as? String {
            progressView.lineWidth = StyleParser().convertUnit(strokeWidth)
        }
        
        // 设置颜色
        if let color = node.attrs["color"] as? String {
            progressView.progressColor = UIColor.mp_fromHex(color)
        }
        
        // 设置背景色
        if let backgroundColor = node.attrs["background-color"] as? String {
            progressView.trackColor = UIColor.mp_fromHex(backgroundColor)
        }
        
        return progressView
    }
}

// MARK: - Block Mapper

public class BlockMapper: ComponentMapper {
    public func mapToView(_ node: VNode, context: PageContext) -> UIView {
        let container = UIView()
        container.mp_pageContext = context
        container.mp_tagName = node.tag
        
        // Block 不渲染，只处理子节点
        for child in node.children {
            let childView = ComponentMapperManager.shared.get(child.tag)?.mapToView(child, context: context)
            if let childView = childView {
                container.addSubview(childView)
            }
        }
        
        return container
    }
}

// MARK: - Template Mapper

public class TemplateMapper: ComponentMapper {
    public func mapToView(_ node: VNode, context: PageContext) -> UIView {
        let container = UIView()
        container.mp_pageContext = context
        container.mp_tagName = node.tag
        
        // 处理模板引用
        if let name = node.attrs["name"] as? String {
            // 从上下文中获取模板
            if let template = context.templates[name] {
                for child in template.children {
                    let childView = ComponentMapperManager.shared.get(child.tag)?.mapToView(child, context: context)
                    if let childView = childView {
                        container.addSubview(childView)
                    }
                }
            }
        }
        
        return container
    }
}

// MARK: - Helper Views

class SwiperView: UIView {
    var autoplay: Bool = false
    var showsIndicator: Bool = true
    var interval: TimeInterval = 5000
    var circular: Bool = false
    private var items: [SwiperItemView] = []
    private var currentIndex: Int = 0
    
    func addItem(_ item: SwiperItemView) {
        items.append(item)
        addSubview(item)
    }
}

class SwiperItemView: UIView {}

class ProgressView: UIView {
    var progress: CGFloat = 0 {
        didSet { setNeedsDisplay() }
    }
    var showInfo: Bool = false
    var lineWidth: CGFloat = 6
    var progressColor: UIColor = UIColor(red: 0, green: 0.478, blue: 1, alpha: 1)
    var trackColor: UIColor = UIColor(red: 0.9, green: 0.9, blue: 0.9, alpha: 1)
    
    override func draw(_ rect: CGRect) {
        // 绘制进度条逻辑
    }
}

// MARK: - UIColor Extension for Icons

extension UIImage {
    static func mp_icon(_ type: String) -> UIImage? {
        // 返回对应类型的图标
        return nil
    }
}

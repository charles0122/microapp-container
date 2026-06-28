import Foundation
import UIKit

/// 组件桥接器 - 处理小程序组件相关交互
final class ComponentBridge {
    
    /// 组件注册表
    private var componentRegistry: [String: ComponentFactory] = [:]
    
    /// 组件实例池
    private var componentInstances: [String: Any] = [:]
    
    /// 组件ID生成器
    private var componentIdGenerator: Int = 0
    
    init() {
        registerDefaultComponents()
        Logger.log("ComponentBridge initialized", level: .debug)
    }
    
    /// 注册默认组件
    private func registerDefaultComponents() {
        // 注册基础组件工厂
        registerComponent("view") { props in
            return ViewComponent(props: props)
        }
        
        registerComponent("text") { props in
            return TextComponent(props: props)
        }
        
        registerComponent("button") { props in
            return ButtonComponent(props: props)
        }
        
        registerComponent("image") { props in
            return ImageComponent(props: props)
        }
        
        registerComponent("scroll-view") { props in
            return ScrollViewComponent(props: props)
        }
        
        registerComponent("swiper") { props in
            return SwiperComponent(props: props)
        }
        
        registerComponent("input") { props in
            return InputComponent(props: props)
        }
        
        registerComponent("textarea") { props in
            return TextAreaComponent(props: props)
        }
        
        registerComponent("navigator") { props in
            return NavigatorComponent(props: props)
        }
        
        registerComponent("icon") { props in
            return IconComponent(props: props)
        }
    }
    
    /// 注册组件
    func registerComponent(_ type: String, factory: @escaping ([String: Any]) -> Any) {
        componentRegistry[type] = ComponentFactory(factory)
        Logger.log("ComponentBridge registered component: \(type)", level: .debug)
    }
    
    /// 创建组件
    func createComponent(type: String, props: [String: Any], parentId: String?) -> String? {
        guard let factory = componentRegistry[type] else {
            Logger.log("ComponentBridge unknown component type: \(type)", level: .error)
            return nil
        }
        
        let componentId = generateComponentId()
        let instance = factory.create(props)
        componentInstances[componentId] = instance
        
        // 设置父子关系
        if let parentId = parentId {
            setupParentChild(parentId: parentId, childId: componentId)
        }
        
        Logger.log("ComponentBridge created component: \(type), id: \(componentId)", level: .debug)
        return componentId
    }
    
    /// 更新组件属性
    func updateComponent(componentId: String, props: [String: Any]) {
        guard let instance = componentInstances[componentId] else {
            Logger.log("ComponentBridge component not found: \(componentId)", level: .error)
            return
        }
        
        if let viewComponent = instance as? ViewComponent {
            viewComponent.updateProps(props)
        } else if let textComponent = instance as? TextComponent {
            textComponent.updateProps(props)
        }
        
        Logger.log("ComponentBridge updated component: \(componentId)", level: .debug)
    }
    
    /// 删除组件
    func deleteComponent(componentId: String) {
        componentInstances.removeValue(forKey: componentId)
        Logger.log("ComponentBridge deleted component: \(componentId)", level: .debug)
    }
    
    /// 触发组件事件
    func fireEvent(componentId: String, eventName: String, data: [String: Any]?) {
        Logger.log("ComponentBridge fire event: \(eventName) on component: \(componentId)", level: .debug)
        
        NotificationCenter.default.post(
            name: .componentEvent,
            object: nil,
            userInfo: ["componentId": componentId, "event": eventName, "data": data ?? [:]]
        )
    }
    
    /// 获取组件实例
    func getComponentInstance(_ componentId: String) -> Any? {
        return componentInstances[componentId]
    }
    
    /// 生成组件ID
    private func generateComponentId() -> String {
        componentIdGenerator += 1
        return "c_\(componentIdGenerator)"
    }
    
    /// 设置父子关系
    private func setupParentChild(parentId: String, childId: String) {
        // 实际实现中维护组件树结构
    }
}

// MARK: - Component Factory

/// 组件工厂
struct ComponentFactory {
    let create: ([String: Any]) -> Any
    
    init(_ factory: @escaping ([String: Any]) -> Any) {
        self.create = factory
    }
}

// MARK: - Base Component Protocol

protocol AppletComponent {
    var componentId: String { get }
    var componentType: String { get }
    var props: [String: Any] { get set }
    func render() -> UIView
}

// MARK: - View Component

class ViewComponent: AppletComponent {
    let componentId: String
    let componentType: String = "view"
    var props: [String: Any]
    
    init(props: [String: Any]) {
        self.componentId = UUID().uuidString
        self.props = props
    }
    
    func updateProps(_ newProps: [String: Any]) {
        props.merge(newProps) { _, new in new }
    }
    
    func render() -> UIView {
        let view = UIView()
        
        if let style = props["style"] as? [String: Any] {
            applyStyle(to: view, style: style)
        }
        
        return view
    }
    
    private func applyStyle(to view: UIView, style: [String: Any]) {
        if let width = style["width"] as? String {
            view.frame.size.width = parseSize(width)
        }
        if let height = style["height"] as? String {
            view.frame.size.height = parseSize(height)
        }
        if let backgroundColor = style["backgroundColor"] as? String {
            view.backgroundColor = UIColor(hex: backgroundColor)
        }
    }
    
    private func parseSize(_ size: String) -> CGFloat {
        if size.hasSuffix("px") {
            return CGFloat(Double(size.replacingOccurrences(of: "px", with: "")) ?? 0)
        }
        return CGFloat(Double(size) ?? 0)
    }
}

// MARK: - Text Component

class TextComponent: AppletComponent {
    let componentId: String
    let componentType: String = "text"
    var props: [String: Any]
    
    init(props: [String: Any]) {
        self.componentId = UUID().uuidString
        self.props = props
    }
    
    func updateProps(_ newProps: [String: Any]) {
        props.merge(newProps) { _, new in new }
    }
    
    func render() -> UIView {
        let label = UILabel()
        
        if let text = props["text"] as? String {
            label.text = text
        }
        
        if let style = props["style"] as? [String: Any] {
            applyStyle(to: label, style: style)
        }
        
        return label
    }
    
    private func applyStyle(to label: UILabel, style: [String: Any]) {
        if let fontSize = style["fontSize"] as? CGFloat {
            label.font = .systemFont(ofSize: fontSize)
        }
        if let color = style["color"] as? String {
            label.textColor = UIColor(hex: color)
        }
        if let textAlign = style["textAlign"] as? String {
            switch textAlign {
            case "center":
                label.textAlignment = .center
            case "right":
                label.textAlignment = .right
            default:
                label.textAlignment = .left
            }
        }
    }
}

// MARK: - Button Component

class ButtonComponent: AppletComponent {
    let componentId: String
    let componentType: String = "button"
    var props: [String: Any]
    var onTap: (() -> Void)?
    
    init(props: [String: Any]) {
        self.componentId = UUID().uuidString
        self.props = props
    }
    
    func updateProps(_ newProps: [String: Any]) {
        props.merge(newProps) { _, new in new }
    }
    
    func render() -> UIView {
        let button = UIButton(type: .system)
        
        if let text = props["text"] as? String {
            button.setTitle(text, for: .normal)
        }
        
        if let style = props["style"] as? [String: Any] {
            applyStyle(to: button, style: style)
        }
        
        return button
    }
    
    private func applyStyle(to button: UIButton, style: [String: Any]) {
        if let fontSize = style["fontSize"] as? CGFloat {
            button.titleLabel?.font = .systemFont(ofSize: fontSize)
        }
        if let backgroundColor = style["backgroundColor"] as? String {
            button.backgroundColor = UIColor(hex: backgroundColor)
        }
    }
}

// MARK: - Image Component

class ImageComponent: AppletComponent {
    let componentId: String
    let componentType: String = "image"
    var props: [String: Any]
    
    init(props: [String: Any]) {
        self.componentId = UUID().uuidString
        self.props = props
    }
    
    func updateProps(_ newProps: [String: Any]) {
        props.merge(newProps) { _, new in new }
    }
    
    func render() -> UIView {
        let imageView = UIImageView()
        
        if let src = props["src"] as? String {
            loadImage(from: src, into: imageView)
        }
        
        if let style = props["style"] as? [String: Any] {
            applyStyle(to: imageView, style: style)
        }
        
        return imageView
    }
    
    private func loadImage(from urlString: String, into imageView: UIImageView) {
        guard let url = URL(string: urlString) else { return }
        
        URLSession.shared.dataTask(with: url) { data, _, _ in
            if let data = data, let image = UIImage(data: data) {
                DispatchQueue.main.async {
                    imageView.image = image
                }
            }
        }.resume()
    }
    
    private func applyStyle(to imageView: UIImageView, style: [String: Any]) {
        if let width = style["width"] as? CGFloat {
            imageView.frame.size.width = width
        }
        if let height = style["height"] as? CGFloat {
            imageView.frame.size.height = height
        }
        imageView.contentMode = .scaleAspectFit
    }
}

// MARK: - Other Components (Simplified)

class ScrollViewComponent: ViewComponent {
    override func render() -> UIView {
        let scrollView = UIScrollView()
        if let style = props["style"] as? [String: Any] {
            applyStyle(to: scrollView, style: style)
        }
        return scrollView
    }
}

class SwiperComponent: ViewComponent {
    override func render() -> UIView {
        let pageControl = UIPageControl()
        if let style = props["style"] as? [String: Any] {
            applyStyle(to: pageControl, style: style)
        }
        return pageControl
    }
}

class InputComponent: AppletComponent {
    let componentId: String
    let componentType: String = "input"
    var props: [String: Any]
    
    init(props: [String: Any]) {
        self.componentId = UUID().uuidString
        self.props = props
    }
    
    func updateProps(_ newProps: [String: Any]) {
        props.merge(newProps) { _, new in new }
    }
    
    func render() -> UIView {
        let textField = UITextField()
        textField.borderStyle = .roundedRect
        return textField
    }
}

class TextAreaComponent: AppletComponent {
    let componentId: String
    let componentType: String = "textarea"
    var props: [String: Any]
    
    init(props: [String: Any]) {
        self.componentId = UUID().uuidString
        self.props = props
    }
    
    func updateProps(_ newProps: [String: Any]) {
        props.merge(newProps) { _, new in new }
    }
    
    func render() -> UIView {
        let textView = UITextView()
        textView.layer.borderWidth = 1
        textView.layer.borderColor = UIColor.lightGray.cgColor
        return textView
    }
}

class NavigatorComponent: AppletComponent {
    let componentId: String
    let componentType: String = "navigator"
    var props: [String: Any]
    
    init(props: [String: Any]) {
        self.componentId = UUID().uuidString
        self.props = props
    }
    
    func updateProps(_ newProps: [String: Any]) {
        props.merge(newProps) { _, new in new }
    }
    
    func render() -> UIView {
        let button = UIButton(type: .system)
        if let text = props["text"] as? String {
            button.setTitle(text, for: .normal)
        }
        return button
    }
}

class IconComponent: AppletComponent {
    let componentId: String
    let componentType: String = "icon"
    var props: [String: Any]
    
    init(props: [String: Any]) {
        self.componentId = UUID().uuidString
        self.props = props
    }
    
    func updateProps(_ newProps: [String: Any]) {
        props.merge(newProps) { _, new in new }
    }
    
    func render() -> UIView {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        return imageView
    }
}

// MARK: - Notification Extension

public extension Notification.Name {
    static let componentEvent = Notification.Name("AppletComponentEvent")
}

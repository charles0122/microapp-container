import UIKit

/// MpPageRenderer - 页面渲染器
/// 负责将 WXML 解析后的 AST 渲染为 UIKit 视图
public class MpPageRendererViewController: UIViewController {
    
    public var pageContext: PageContext!
    private var rootView: UIView!
    private var dataObserver: NSObjectProtocol?
    private var navigationObserver: NSObjectProtocol?
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        render()
        observeNotifications()
    }
    
    private func setupView() {
        view.backgroundColor = .white
    }
    
    private func observeNotifications() {
        // 监听数据变化
        dataObserver = NotificationCenter.default.addObserver(
            forName: .mpDataChanged,
            object: pageContext,
            queue: .main
        ) { [weak self] _ in
            self?.onDataChanged()
        }
        
        // 监听导航事件
        navigationObserver = NotificationCenter.default.addObserver(
            forName: .mpNavigateTo,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            if let pagePath = notification.userInfo?["pagePath"] as? String,
               let params = notification.userInfo?["params"] as? [String: Any] {
                self?.navigateTo(pagePath: pagePath, params: params)
            }
        }
    }
    
    public func render() {
        // 清除旧视图
        rootView?.removeFromSuperview()
        
        // 解析 WXML
        let parser = WxmlParser()
        let ast = parser.parse(pageContext.wxml)
        
        // 解析 WXSS
        let styleParser = StyleParser()
        pageContext.pageStyles = styleParser.parse(pageContext.wxss)
        
        // 构建虚拟 DOM
        let vdom = buildVirtualDOM(ast)
        
        // 渲染为 UIKit View
        rootView = renderVNode(vdom)
        rootView.frame = view.bounds
        rootView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(rootView)
    }
    
    @objc private func onDataChanged() {
        // 使用差异更新而非完全重新渲染
        let parser = WxmlParser()
        let ast = parser.parse(pageContext.wxml)
        let newVdom = buildVirtualDOM(ast)
        
        // 计算差异并应用补丁
        let patches = VDomDiff.diff(old: nil, new: newVdom)
        let patcher = VDomPatcher()
        patcher.applyPatches(patches, to: rootView)
    }
    
    private func buildVirtualDOM(_ node: WxmlNode) -> VNode {
        switch node.type {
        case .text(let content):
            return VNode(text: content)
            
        case .interpolation(let expr):
            let value = pageContext.evaluateExpression(expr)
            return VNode(text: "\(value ?? "")")
            
        case .element(let tag):
            let vnode = VNode(tag: tag)
            vnode.attrs = node.attributes
            
            // 处理 wx:if
            if let wxIf = node.attributes["wx:if"] {
                let condition = pageContext.evaluateExpression(wxIf) as? Bool ?? false
                if !condition {
                    return VNode(tag: "placeholder")
                }
            }
            
            // 处理 wx:elif 和 wx:else
            // 简化实现
            
            // 处理 wx:for
            if let wxFor = node.attributes["wx:for"] {
                let items = pageContext.evaluateExpression(wxFor) as? [Any] ?? []
                let itemName = node.attributes["wx:for-item"] ?? "item"
                let indexName = node.attributes["wx:for-index"] ?? "index"
                
                var resultChildren: [VNode] = []
                let savedData = pageContext.data
                
                for (index, item) in items.enumerated() {
                    var childContext = pageContext.data
                    childContext[itemName] = item
                    childContext[indexName] = index
                    
                    pageContext.data.merge(childContext) { _, new in new }
                    
                    for child in node.children {
                        let childVNode = buildVirtualDOM(child)
                        resultChildren.append(childVNode)
                    }
                }
                
                pageContext.data = savedData
                vnode.children = resultChildren
            } else {
                // 递归处理子节点
                for child in node.children {
                    let childVNode = buildVirtualDOM(child)
                    vnode.children.append(childVNode)
                }
            }
            
            // 处理 wx:key
            if let wxKey = node.attributes["wx:key"] {
                vnode.key = wxKey
            }
            
            return vnode
        }
    }
    
    private func renderVNode(_ node: VNode) -> UIView {
        // 跳过占位节点
        if node.tag == "placeholder" {
            return UIView()
        }
        
        let mapper = ComponentMapperManager.shared.get(node.tag)
        let view = mapper?.mapToView(node, context: pageContext) ?? UIView()
        
        // 设置视图属性
        view.mp_pageContext = pageContext
        
        // 应用 flex 布局约束
        if let display = node.attrs["display"] as? String, display == "flex" {
            layoutFlexView(view, node: node)
        }
        
        return view
    }
    
    private func layoutFlexView(_ view: UIView, node: VNode) {
        // 简化的 flex 布局实现
        // 实际应使用 Masonry/SnapKit
        
        guard let superview = view.superview else { return }
        
        view.translatesAutoresizingMaskIntoConstraints = false
        
        let isColumn = (node.attrs["flex-direction"] as? String) == "column"
        
        // 添加子视图约束
        var constraints: [NSLayoutConstraint] = []
        
        // 宽度
        if let width = node.attrs["width"] as? CGFloat {
            constraints.append(view.widthAnchor.constraint(equalToConstant: width))
        }
        
        // 高度
        if let height = node.attrs["height"] as? CGFloat {
            constraints.append(view.heightAnchor.constraint(equalToConstant: height))
        }
        
        // Flex grow
        if let flexGrow = node.attrs["flex-grow"] as? CGFloat, flexGrow > 0 {
            let constraint = view.widthAnchor.constraint(equalToConstant: flexGrow)
            constraint.priority = .defaultHigh
            constraints.append(constraint)
        }
        
        // 主轴对齐
        let justifyContent = node.attrs["justify-content"] as? String ?? "flex-start"
        let alignItems = node.attrs["align-items"] as? String ?? "stretch"
        
        // 应用约束
        for constraint in constraints {
            constraint.isActive = true
        }
        
        // 标记需要更新布局
        view.setNeedsLayout()
    }
    
    private func navigateTo(pagePath: String, params: [String: Any]) {
        let newContext = PageContext(pagePath: pagePath)
        newContext.data = params
        
        let renderer = MpPageRendererViewController()
        renderer.pageContext = newContext
        
        navigationController?.pushViewController(renderer, animated: true)
    }
    
    deinit {
        if let observer = dataObserver {
            NotificationCenter.default.removeObserver(observer)
        }
        if let observer = navigationObserver {
            NotificationCenter.default.removeObserver(observer)
        }
    }
}

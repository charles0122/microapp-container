import UIKit

/// MpView - 基础视图组件
public class MpView: UIView {
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }
    
    private func setupView() {
        // 默认样式
        clipsToBounds = false
    }
}

/// MpText - 文本组件
public class MpText: UILabel {
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupText()
    }
    
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupText()
    }
    
    private func setupText() {
        font = UIFont.systemFont(ofSize: 14)
        textColor = .black
        numberOfLines = 0
        lineBreakMode = .byWordWrapping
    }
}

/// MpButton - 按钮组件
public class MpButton: UIButton {
    
    private var loadingIndicator: UIActivityIndicatorView?
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupButton()
    }
    
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupButton()
    }
    
    private func setupButton() {
        titleLabel?.font = UIFont.systemFont(ofSize: 16)
        setTitleColor(UIColor(red: 0, green: 0.478, blue: 1, alpha: 1), for: .normal)
        backgroundColor = .white
        layer.cornerRadius = 4
        clipsToBounds = true
    }
    
    public func showsLoadingIndicator() {
        if loadingIndicator == nil {
            let indicator = UIActivityIndicatorView(style: .medium)
            indicator.hidesWhenStopped = true
            addSubview(indicator)
            indicator.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                indicator.centerXAnchor.constraint(equalTo: centerXAnchor),
                indicator.centerYAnchor.constraint(equalTo: centerYAnchor)
            ])
            loadingIndicator = indicator
        }
        loadingIndicator?.startAnimating()
        isEnabled = false
        titleLabel?.alpha = 0.5
    }
    
    public func hidesLoadingIndicator() {
        loadingIndicator?.stopAnimating()
        isEnabled = true
        titleLabel?.alpha = 1.0
    }
}

/// MpImage - 图片组件
public class MpImage: UIImageView {
    
    public var mp_mode: String = "scaleToFill" {
        didSet {
            updateContentMode()
        }
    }
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupImage()
    }
    
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupImage()
    }
    
    private func setupImage() {
        contentMode = .scaleToFill
        clipsToBounds = true
    }
    
    private func updateContentMode() {
        switch mp_mode {
        case "scaleToFill":
            contentMode = .scaleToFill
        case "aspectFit":
            contentMode = .scaleAspectFit
        case "aspectFill":
            contentMode = .scaleAspectFill
        case "widthFix":
            contentMode = .left
        case "heightFix":
            contentMode = .top
        default:
            contentMode = .scaleToFill
        }
    }
    
    public func mp_loadImage(_ src: String) {
        // 支持本地路径和网络 URL
        if src.hasPrefix("http://") || src.hasPrefix("https://") {
            loadFromNetwork(src)
        } else {
            loadFromLocal(src)
        }
    }
    
    private func loadFromNetwork(_ urlString: String) {
        guard let url = URL(string: urlString) else { return }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            guard let data = data, error == nil,
                  let image = UIImage(data: data) else {
                return
            }
            
            DispatchQueue.main.async {
                self?.image = image
            }
        }.resume()
    }
    
    private func loadFromLocal(_ path: String) {
        // 从本地文件加载
        if FileManager.default.fileExists(atPath: path) {
            image = UIImage(contentsOfFile: path)
        }
    }
}

/// MpInput - 输入框组件
public class MpInput: UITextField {
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupInput()
    }
    
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupInput()
    }
    
    private func setupInput() {
        font = UIFont.systemFont(ofSize: 16)
        textColor = .black
        borderStyle = .none
        clearButtonMode = .whileEditing
    }
}

/// MpCheckbox - 复选框组件
public class MpCheckbox: UIControl {
    
    public var isChecked: Bool = false {
        didSet {
            setNeedsDisplay()
        }
    }
    
    public var value: String = ""
    
    public var onCheckedChange: ((Bool) -> Void)?
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupCheckbox()
    }
    
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupCheckbox()
    }
    
    private func setupCheckbox() {
        addTarget(self, action: #selector(handleTap), for: .touchUpInside)
    }
    
    @objc private func handleTap() {
        isChecked.toggle()
        onCheckedChange?(isChecked)
        sendActions(for: .valueChanged)
    }
    
    public override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        
        // 绘制边框
        let borderRect = rect.insetBy(dx: 1, dy: 1)
        context.setStrokeColor(UIColor.lightGray.cgColor)
        context.setLineWidth(1)
        context.addRect(borderRect)
        context.strokePath()
        
        // 绘制勾选
        if isChecked {
            context.setFillColor(UIColor(red: 0, green: 0.478, blue: 1, alpha: 1).cgColor)
            context.addRect(borderRect)
            context.fillPath()
            
                // 绘制勾
                let checkPath = UIBezierPath()
                let centerX = rect.midX
                let centerY = rect.midY
                
                checkPath.move(to: CGPoint(x: centerX - 4, y: centerY))
                checkPath.addLine(to: CGPoint(x: centerX - 1, y: centerY + 3))
                checkPath.addLine(to: CGPoint(x: centerX + 4, y: centerY - 3))
                
                context.setStrokeColor(UIColor.white.cgColor)
                context.setLineWidth(1.5)
                context.addPath(checkPath.cgPath)
                context.strokePath()
            }
        }
    }
    
    public override var intrinsicContentSize: CGSize {
        return CGSize(width: 22, height: 22)
    }
}

/// MpSwitch - 开关组件
public class MpSwitch: UISwitch {
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupSwitch()
    }
    
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupSwitch()
    }
    
    private func setupSwitch() {
        onTintColor = UIColor(red: 0, green: 0.478, blue: 1, alpha: 1)
    }
}

/// MpScrollView - 滚动视图组件
public class MpScrollView: UIScrollView {
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupScrollView()
    }
    
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupScrollView()
    }
    
    private func setupScrollView() {
        showsHorizontalScrollIndicator = false
        showsVerticalScrollIndicator = false
        alwaysBounceVertical = true
        alwaysBounceHorizontal = false
    }
}

/// MpPageRenderer - 页面渲染器
public class MpPageRenderer: UIViewController {
    
    public var pageContext: PageContext!
    private var rootView: UIView!
    private var observer: NSObjectProtocol?
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        render()
        observeDataChanges()
    }
    
    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: false)
    }
    
    private func setupView() {
        view.backgroundColor = .white
    }
    
    private func observeDataChanges() {
        observer = NotificationCenter.default.addObserver(
            forName: .mpDataChanged,
            object: pageContext,
            queue: .main
        ) { [weak self] _ in
            self?.onDataChanged()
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
        // 重新渲染
        render()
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
            
            // 处理 wx:for
            if let wxFor = node.attributes["wx:for"] {
                let items = pageContext.evaluateExpression(wxFor) as? [Any] ?? []
                let itemName = node.attributes["wx:for-item"] ?? "item"
                let indexName = node.attributes["wx:for-index"] ?? "index"
                
                var resultChildren: [VNode] = []
                for (index, item) in items.enumerated() {
                    var childContext = pageContext.data
                    childContext[itemName] = item
                    childContext[indexName] = index
                    
                    // 保存当前上下文并设置循环上下文
                    let savedData = pageContext.data
                    pageContext.data.merge(childContext) { _, new in new }
                    
                    for child in node.children {
                        let childVNode = buildVirtualDOM(child)
                        resultChildren.append(childVNode)
                    }
                    
                    // 恢复上下文
                    pageContext.data = savedData
                }
                vnode.children = resultChildren
            } else {
                // 递归处理子节点
                for child in node.children {
                    let childVNode = buildVirtualDOM(child)
                    vnode.children.append(childVNode)
                }
            }
            
            return vnode
        }
    }
    
    private func renderVNode(_ node: VNode) -> UIView {
        let mapper = ComponentMapperManager.shared.get(node.tag)
        return mapper?.mapToView(node, context: pageContext) ?? UIView()
    }
    
    deinit {
        if let observer = observer {
            NotificationCenter.default.removeObserver(observer)
        }
    }
}

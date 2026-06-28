import UIKit

/// 小程序容器视图控制器
public class MicroAppletContainerViewController: UIViewController {
    
    // MARK: - Properties
    
    /// 小程序ID
    private var appletId: String?
    
    /// 小程序信息
    private var appletInfo: AppletInfo?
    
    /// 当前页面路径
    private var currentPagePath: String = "pages/index/index"
    
    /// 导航栏
    private lazy var navigationBar: UINavigationBar = {
        let bar = UINavigationBar()
        bar.translatesAutoresizingMaskIntoConstraints = false
        bar.isTranslucent = true
        bar.delegate = self
        return bar
    }()
    
    /// 内容容器
    private lazy var contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    /// 加载指示器
    private lazy var loadingView: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    /// 加载提示标签
    private lazy var loadingLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "加载中..."
        label.textColor = .secondaryLabel
        label.font = .systemFont(ofSize: 14)
        label.textAlignment = .center
        return label
    }()
    
    /// 错误视图
    private lazy var errorView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isHidden = true
        return view
    }()
    
    /// 错误图标
    private lazy var errorIconView: UIImageView = {
        let imageView = UIImageView(image: UIImage(systemName: "exclamationmark.triangle"))
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.tintColor = .systemOrange
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    /// 错误信息标签
    private lazy var errorLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textColor = .secondaryLabel
        label.font = .systemFont(ofSize: 14)
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    
    /// 重试按钮
    private lazy var retryButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("重试", for: .normal)
        button.addTarget(self, action: #selector(retryTapped), for: .touchUpInside)
        return button
    }()
    
    /// 小程序页面视图控制器
    private var pageViewController: UIViewController?
    
    /// TabBar控制器（如果有）
    private var tabBarController: UITabBarController?
    
    // MARK: - 初始化
    
    /// 使用小程序信息初始化
    public init(appletInfo: AppletInfo) {
        self.appletInfo = appletInfo
        self.appletId = appletInfo.id
        super.init(nibName: nil, bundle: nil)
    }
    
    /// 使用小程序ID初始化
    public convenience init(appletId: String) {
        let info = AppletInfo(id: appletId, name: "小程序")
        self.init(appletInfo: info)
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    
    // MARK: - Lifecycle
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupNotifications()
        loadApplet()
    }
    
    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }
    
    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }
    
    public override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if isMovingFromParent {
            MicroAppSDK.closeApplet()
        }
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // 添加导航栏
        view.addSubview(navigationBar)
        view.addSubview(contentView)
        contentView.addSubview(loadingView)
        contentView.addSubview(loadingLabel)
        contentView.addSubview(errorView)
        
        errorView.addSubview(errorIconView)
        errorView.addSubview(errorLabel)
        errorView.addSubview(retryButton)
        
        NSLayoutConstraint.activate([
            navigationBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            navigationBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            navigationBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            contentView.topAnchor.constraint(equalTo: navigationBar.bottomAnchor),
            contentView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            loadingView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            loadingView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor, constant: -20),
            
            loadingLabel.topAnchor.constraint(equalTo: loadingView.bottomAnchor, constant: 16),
            loadingLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            errorView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            errorView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            errorView.widthAnchor.constraint(equalToConstant: 250),
            
            errorIconView.topAnchor.constraint(equalTo: errorView.topAnchor),
            errorIconView.centerXAnchor.constraint(equalTo: errorView.centerXAnchor),
            errorIconView.widthAnchor.constraint(equalToConstant: 50),
            errorIconView.heightAnchor.constraint(equalToConstant: 50),
            
            errorLabel.topAnchor.constraint(equalTo: errorIconView.bottomAnchor, constant: 16),
            errorLabel.leadingAnchor.constraint(equalTo: errorView.leadingAnchor),
            errorLabel.trailingAnchor.constraint(equalTo: errorView.trailingAnchor),
            
            retryButton.topAnchor.constraint(equalTo: errorLabel.bottomAnchor, constant: 20),
            retryButton.centerXAnchor.constraint(equalTo: errorView.centerXAnchor),
            retryButton.bottomAnchor.constraint(equalTo: errorView.bottomAnchor)
        ])
    }
    
    private func setupNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleNavigationBarUpdate(_:)),
            name: .appletUISetNavigationBarTitle,
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleShowToast(_:)),
            name: .appletUIShowToast,
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleShowLoading(_:)),
            name: .appletUIShowLoading,
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleHideLoading),
            name: .appletUIHideLoading,
            object: nil
        )
    }
    
    // MARK: - Applet Loading
    
    private func loadApplet() {
        showLoading(message: "加载中...")
        
        // 模拟加载过程
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.loadTodoApp()
        }
    }
    
    /// 加载 Todo 小程序
    private func loadTodoApp() {
        // 创建 Todo 小程序的 TabBar 控制器
        let tabBarController = UITabBarController()
        
        // 待办列表页面
        let todoListVC = TodoListViewController()
        todoListVC.tabBarItem = UITabBarItem(
            title: "待办",
            image: UIImage(systemName: "checklist"),
            selectedImage: UIImage(systemName: "checklist.checked")
        )
        
        // 统计页面
        let statisticsVC = StatisticsViewController()
        statisticsVC.tabBarItem = UITabBarItem(
            title: "统计",
            image: UIImage(systemName: "chart.bar"),
            selectedImage: UIImage(systemName: "chart.bar.fill")
        )
        
        // 我的页面
        let profileVC = ProfileViewController()
        profileVC.tabBarItem = UITabBarItem(
            title: "我的",
            image: UIImage(systemName: "person"),
            selectedImage: UIImage(systemName: "person.fill")
        )
        
        tabBarController.viewControllers = [
            UINavigationController(rootViewController: todoListVC),
            UINavigationController(rootViewController: statisticsVC),
            UINavigationController(rootViewController: profileVC)
        ]
        
        tabBarController.tabBar.tintColor = .systemBlue
        
        self.tabBarController = tabBarController
        
        // 添加页面视图控制器
        addChild(tabBarController)
        contentView.addSubview(tabBarController.view)
        tabBarController.view.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            tabBarController.view.topAnchor.constraint(equalTo: contentView.topAnchor),
            tabBarController.view.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            tabBarController.view.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            tabBarController.view.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
        
        tabBarController.didMove(toParent: self)
        
        // 设置导航栏
        updateNavigationBar(title: "Todo小程序")
        
        hideLoading()
        Logger.log("Todo app loaded successfully", level: .info)
    }
    
    // MARK: - Loading & Error State
    
    private func showLoading(message: String) {
        loadingLabel.text = message
        loadingView.startAnimating()
        loadingView.isHidden = false
        loadingLabel.isHidden = false
        errorView.isHidden = true
    }
    
    private func hideLoading() {
        loadingView.stopAnimating()
        loadingView.isHidden = true
        loadingLabel.isHidden = true
    }
    
    private func showError(_ message: String) {
        hideLoading()
        errorLabel.text = message
        errorView.isHidden = false
    }
    
    // MARK: - Navigation Bar
    
    private func updateNavigationBar(title: String) {
        let navItem = UINavigationItem(title: title)
        navItem.leftBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "chevron.left"),
            style: .plain,
            target: self,
            action: #selector(backTapped)
        )
        navigationBar.items = [navItem]
    }
    
    // MARK: - Actions
    
    @objc private func backTapped() {
        if let navigationController = tabBarController?.selectedViewController as? UINavigationController,
           navigationController.viewControllers.count > 1 {
            navigationController.popViewController(animated: true)
        } else {
            closeApplet()
        }
    }
    
    @objc private func retryTapped() {
        loadApplet()
    }
    
    /// 关闭小程序
    public func closeApplet() {
        MicroAppSDK.closeApplet()
        dismiss(animated: true)
    }
    
    // MARK: - Notification Handlers
    
    @objc private func handleNavigationBarUpdate(_ notification: Notification) {
        if let title = notification.userInfo?["title"] as? String {
            updateNavigationBar(title: title)
        }
    }
    
    @objc private func handleShowToast(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let title = userInfo["title"] as? String else { return }
        
        let duration = userInfo["duration"] as? TimeInterval ?? 2.0
        
        let alert = UIAlertController(title: nil, message: title, preferredStyle: .alert)
        present(alert, animated: true)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            alert.dismiss(animated: true)
        }
    }
    
    @objc private func handleShowLoading(_ notification: Notification) {
        let title = notification.userInfo?["title"] as? String ?? "加载中..."
        showLoading(message: title)
    }
    
    @objc private func handleHideLoading() {
        hideLoading()
    }
}

// MARK: - UINavigationBarDelegate

extension MicroAppletContainerViewController: UINavigationBarDelegate {
    public func position(for bar: UIBarPositioning) -> UIBarPosition {
        return .top
    }
}

// MARK: - Statistics View Controller

class StatisticsViewController: UIViewController {
    
    private lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        return scrollView
    }()
    
    private lazy var contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var stackView: UIStackView = {
        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 16
        return stack
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadStatistics()
    }
    
    private func setupUI() {
        title = "统计"
        view.backgroundColor = .systemGroupedBackground
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    private func loadStatistics() {
        // 从存储加载待办数据
        let storageKey = "todo_items"
        var totalCount = 0
        var completedCount = 0
        
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let todos = try? JSONDecoder().decode([TodoItem].self, from: data) {
            totalCount = todos.count
            completedCount = todos.filter { $0.completed }.count
        }
        
        let pendingCount = totalCount - completedCount
        
        // 添加统计卡片
        addStatCard(title: "总任务数", value: "\(totalCount)", color: .systemBlue)
        addStatCard(title: "已完成", value: "\(completedCount)", color: .systemGreen)
        addStatCard(title: "待完成", value: "\(pendingCount)", color: .systemOrange)
        
        // 完成率
        let completionRate = totalCount > 0 ? Double(completedCount) / Double(totalCount) * 100 : 0
        addStatCard(title: "完成率", value: String(format: "%.1f%%", completionRate), color: .systemPurple)
    }
    
    private func addStatCard(title: String, value: String, color: UIColor) {
        let cardView = UIView()
        cardView.translatesAutoresizingMaskIntoConstraints = false
        cardView.backgroundColor = .systemBackground
        cardView.layer.cornerRadius = 12
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOpacity = 0.1
        cardView.layer.shadowOffset = CGSize(width: 0, height: 2)
        cardView.layer.shadowRadius = 4
        
        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = title
        titleLabel.textColor = .secondaryLabel
        titleLabel.font = .systemFont(ofSize: 14)
        
        let valueLabel = UILabel()
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        valueLabel.text = value
        valueLabel.textColor = color
        valueLabel.font = .systemFont(ofSize: 32, weight: .bold)
        
        let colorIndicator = UIView()
        colorIndicator.translatesAutoresizingMaskIntoConstraints = false
        colorIndicator.backgroundColor = color
        colorIndicator.layer.cornerRadius = 2
        
        cardView.addSubview(colorIndicator)
        cardView.addSubview(titleLabel)
        cardView.addSubview(valueLabel)
        
        NSLayoutConstraint.activate([
            cardView.heightAnchor.constraint(equalToConstant: 100),
            
            colorIndicator.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            colorIndicator.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 16),
            colorIndicator.widthAnchor.constraint(equalToConstant: 4),
            colorIndicator.heightAnchor.constraint(equalToConstant: 30),
            
            titleLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: colorIndicator.trailingAnchor, constant: 12),
            
            valueLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            valueLabel.leadingAnchor.constraint(equalTo: colorIndicator.trailingAnchor, constant: 12)
        ])
        
        stackView.addArrangedSubview(cardView)
    }
}

// MARK: - Profile View Controller

class ProfileViewController: UIViewController {
    
    private lazy var tableView: UITableView = {
        let table = UITableView(frame: .zero, style: .insetGrouped)
        table.translatesAutoresizingMaskIntoConstraints = false
        table.delegate = self
        table.dataSource = self
        table.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        return table
    }()
    
    private let sections = [
        ("设置", ["清除缓存", "关于我们"]),
        ("帮助", ["使用指南", "反馈问题"])
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        title = "我的"
        view.backgroundColor = .systemGroupedBackground
        
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
}

extension ProfileViewController: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int {
        return sections.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return sections[section].1.count
    }
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return sections[section].0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        cell.textLabel?.text = sections[indexPath.section].1[indexPath.row]
        cell.accessoryType = .disclosureIndicator
        
        if indexPath.section == 0 && indexPath.row == 0 {
            cell.accessoryType = .none
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        if indexPath.section == 0 && indexPath.row == 0 {
            // 清除缓存
            let alert = UIAlertController(title: "清除缓存", message: "确定要清除所有缓存吗？", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "取消", style: .cancel))
            alert.addAction(UIAlertAction(title: "确定", style: .destructive) { _ in
                MicroAppSDK.clearCache()
            })
            present(alert, animated: true)
        }
    }
}

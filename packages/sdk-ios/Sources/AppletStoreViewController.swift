import UIKit

/// 小程序商店视图控制器
public class AppletStoreViewController: UIViewController {
    
    // MARK: - Properties
    
    /// 所有小程序
    private var allApplets: [AppletInfo] = []
    
    /// 过滤后的小程序
    private var filteredApplets: [AppletInfo] = []
    
    /// 当前搜索关键词
    private var searchKeyword: String = ""
    
    /// 当前分类
    private var currentCategory: String?
    
    /// 分类列表
    private let categories = ["全部", "工具", "生活", "娱乐", "教育", "社交", "购物", "新闻"]
    
    // MARK: - UI Components
    
    private lazy var searchBar: UISearchBar = {
        let searchBar = UISearchBar()
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        searchBar.placeholder = "搜索小程序"
        searchBar.delegate = self
        searchBar.searchBarStyle = .minimal
        return searchBar
    }()
    
    private lazy var categoryCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumInteritemSpacing = 8
        layout.sectionInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .systemBackground
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(CategoryCell.self, forCellWithReuseIdentifier: CategoryCell.identifier)
        return collectionView
    }()
    
    private lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(AppletCell.self, forCellReuseIdentifier: AppletCell.identifier)
        tableView.rowHeight = 90
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 80, bottom: 0, right: 0)
        return tableView
    }()
    
    private lazy var emptyView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isHidden = true
        
        let imageView = UIImageView(image: UIImage(systemName: "magnifyingglass"))
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.tintColor = .systemGray3
        imageView.contentMode = .scaleAspectFit
        
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "未找到相关小程序"
        label.textColor = .systemGray
        label.font = .systemFont(ofSize: 16)
        
        view.addSubview(imageView)
        view.addSubview(label)
        
        NSLayoutConstraint.activate([
            imageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -20),
            imageView.widthAnchor.constraint(equalToConstant: 50),
            imageView.heightAnchor.constraint(equalToConstant: 50),
            
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 16)
        ])
        
        return view
    }()
    
    // MARK: - Lifecycle
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadApplets()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        title = "小程序商店"
        view.backgroundColor = .systemGroupedBackground
        
        view.addSubview(searchBar)
        view.addSubview(categoryCollectionView)
        view.addSubview(tableView)
        view.addSubview(emptyView)
        
        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            
            categoryCollectionView.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 8),
            categoryCollectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            categoryCollectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            categoryCollectionView.heightAnchor.constraint(equalToConstant: 40),
            
            tableView.topAnchor.constraint(equalTo: categoryCollectionView.bottomAnchor, constant: 8),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            emptyView.centerXAnchor.constraint(equalTo: tableView.centerXAnchor),
            emptyView.centerYAnchor.constraint(equalTo: tableView.centerYAnchor),
            emptyView.widthAnchor.constraint(equalToConstant: 200),
            emptyView.heightAnchor.constraint(equalToConstant: 100)
        ])
    }
    
    // MARK: - Data Loading
    
    private func loadApplets() {
        // 模拟加载小程序列表
        // 实际项目中会从服务器获取
        allApplets = [
            AppletInfo(id: "todo", name: "Todo小程序", version: "1.0.0"),
            AppletInfo(id: "weather", name: "天气助手", version: "2.1.0"),
            AppletInfo(id: "calculator", name: "计算器", version: "1.5.0"),
            AppletInfo(id: "notes", name: "笔记", version: "3.0.0"),
            AppletInfo(id: "calendar", name: "日历", version: "1.2.0"),
            AppletInfo(id: "timer", name: "计时器", version: "1.0.0"),
            AppletInfo(id: "news", name: "新闻资讯", version: "2.5.0"),
            AppletInfo(id: "music", name: "音乐播放器", version: "1.8.0")
        ]
        
        // 设置分类
        allApplets[0].category = "工具"
        allApplets[1].category = "生活"
        allApplets[2].category = "工具"
        allApplets[3].category = "工具"
        allApplets[4].category = "生活"
        allApplets[5].category = "工具"
        allApplets[6].category = "新闻"
        allApplets[7].category = "娱乐"
        
        filteredApplets = allApplets
        updateUI()
    }
    
    private func updateUI() {
        tableView.reloadData()
        emptyView.isHidden = !filteredApplets.isEmpty
        tableView.isHidden = filteredApplets.isEmpty
    }
    
    // MARK: - Filtering
    
    private func filterApplets() {
        if searchKeyword.isEmpty && currentCategory == nil {
            filteredApplets = allApplets
        } else {
            filteredApplets = allApplets.filter { applet in
                var match = true
                
                // 搜索过滤
                if !searchKeyword.isEmpty {
                    match = match && (applet.name.localizedCaseInsensitiveContains(searchKeyword) ||
                                     applet.id.localizedCaseInsensitiveContains(searchKeyword))
                }
                
                // 分类过滤
                if let category = currentCategory, category != "全部" {
                    match = match && applet.category == category
                }
                
                return match
            }
        }
        
        updateUI()
    }
}

// MARK: - UISearchBarDelegate

extension AppletStoreViewController: UISearchBarDelegate {
    public func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        searchKeyword = searchText
        filterApplets()
    }
    
    public func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}

// MARK: - UICollectionViewDataSource

extension AppletStoreViewController: UICollectionViewDataSource {
    public func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return categories.count
    }
    
    public func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: CategoryCell.identifier, for: indexPath) as? CategoryCell else {
            return UICollectionViewCell()
        }
        
        let category = categories[indexPath.item]
        cell.configure(title: category, isSelected: (currentCategory ?? "全部") == category)
        
        return cell
    }
}

// MARK: - UICollectionViewDelegate

extension AppletStoreViewController: UICollectionViewDelegate {
    public func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let category = categories[indexPath.item]
        currentCategory = category == "全部" ? nil : category
        collectionView.reloadData()
        filterApplets()
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension AppletStoreViewController: UICollectionViewDelegateFlowLayout {
    public func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let category = categories[indexPath.item]
        let width = category.size(withAttributes: [.font: UIFont.systemFont(ofSize: 14)]).width + 32
        return CGSize(width: width, height: 32)
    }
}

// MARK: - UITableViewDataSource

extension AppletStoreViewController: UITableViewDataSource {
    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredApplets.count
    }
    
    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: AppletCell.identifier, for: indexPath) as? AppletCell else {
            return UITableViewCell()
        }
        
        let applet = filteredApplets[indexPath.row]
        cell.configure(with: applet)
        
        return cell
    }
}

// MARK: - UITableViewDelegate

extension AppletStoreViewController: UITableViewDelegate {
    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let applet = filteredApplets[indexPath.row]
        
        // 启动小程序
        MicroAppSDK.launchApplet(appletId: applet.id)
        
        // 显示小程序容器
        let containerVC = MicroAppletContainerViewController(appletInfo: applet)
        let navController = UINavigationController(rootViewController: containerVC)
        navController.modalPresentationStyle = .fullScreen
        present(navController, animated: true)
    }
}

// MARK: - CategoryCell

class CategoryCell: UICollectionViewCell {
    static let identifier = "CategoryCell"
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 14)
        label.textAlignment = .center
        return label
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.layer.cornerRadius = 16
        contentView.layer.borderWidth = 1
        
        contentView.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }
    
    func configure(title: String, isSelected: Bool) {
        titleLabel.text = title
        
        if isSelected {
            contentView.backgroundColor = .systemBlue
            contentView.layer.borderColor = UIColor.systemBlue.cgColor
            titleLabel.textColor = .white
        } else {
            contentView.backgroundColor = .systemGray6
            contentView.layer.borderColor = UIColor.systemGray4.cgColor
            titleLabel.textColor = .label
        }
    }
}

// MARK: - AppletCell

class AppletCell: UITableViewCell {
    static let identifier = "AppletCell"
    
    private let iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        imageView.layer.cornerRadius = 8
        imageView.clipsToBounds = true
        imageView.backgroundColor = .systemGray5
        return imageView
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 16, weight: .medium)
        return label
    }()
    
    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 13)
        label.textColor = .secondaryLabel
        return label
    }()
    
    private let versionLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 11)
        label.textColor = .tertiaryLabel
        return label
    }()
    
    private let categoryBadge: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 10)
        label.textColor = .white
        label.textAlignment = .center
        label.layer.cornerRadius = 4
        label.clipsToBounds = true
        label.backgroundColor = .systemBlue
        return label
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.addSubview(iconImageView)
        contentView.addSubview(nameLabel)
        contentView.addSubview(descriptionLabel)
        contentView.addSubview(versionLabel)
        contentView.addSubview(categoryBadge)
        
        accessoryType = .disclosureIndicator
        
        NSLayoutConstraint.activate([
            iconImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            iconImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 56),
            iconImageView.heightAnchor.constraint(equalToConstant: 56),
            
            nameLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            nameLabel.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 12),
            nameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -40),
            
            descriptionLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            descriptionLabel.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 12),
            descriptionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -40),
            
            versionLabel.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 12),
            versionLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16),
            
            categoryBadge.leadingAnchor.constraint(equalTo: versionLabel.trailingAnchor, constant: 8),
            categoryBadge.centerYAnchor.constraint(equalTo: versionLabel.centerYAnchor),
            categoryBadge.widthAnchor.constraint(greaterThanOrEqualToConstant: 40),
            categoryBadge.heightAnchor.constraint(equalToConstant: 16)
        ])
    }
    
    func configure(with applet: AppletInfo) {
        nameLabel.text = applet.name
        descriptionLabel.text = applet.description ?? "一款简洁实用的小程序"
        versionLabel.text = "v\(applet.version)"
        
        // 设置图标
        iconImageView.image = UIImage(systemName: "app.fill")
        iconImageView.tintColor = .systemBlue
        
        // 设置分类标签
        if let category = applet.category {
            categoryBadge.text = "  \(category)  "
            categoryBadge.isHidden = false
        } else {
            categoryBadge.isHidden = true
        }
        
        // 下载状态
        if applet.isDownloaded {
            accessoryType = .checkmark
            accessoryType = .detailButton
        } else {
            accessoryType = .disclosureIndicator
        }
    }
}

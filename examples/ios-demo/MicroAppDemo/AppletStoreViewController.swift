import UIKit
import MicroAppSDK

class AppletStoreViewController: UIViewController {

    // MARK: - UI Components

    private lazy var searchBar: UISearchBar = {
        let searchBar = UISearchBar()
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        searchBar.placeholder = "搜索小程序"
        searchBar.searchBarStyle = .minimal
        searchBar.delegate = self
        return searchBar
    }()

    private lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        return scrollView
    }()

    private lazy var contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private lazy var categoryTitleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "分类"
        label.textColor = .label
        label.font = .systemFont(ofSize: 18, weight: .semibold)
        return label
    }()

    private lazy var categoryScrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsHorizontalScrollIndicator = false
        return scrollView
    }()

    private lazy var categoryStackView: UIStackView = {
        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .horizontal
        stack.spacing = 12
        return stack
    }()

    private lazy var recommendedTitleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "推荐小程序"
        label.textColor = .label
        label.font = .systemFont(ofSize: 18, weight: .semibold)
        return label
    }()

    private lazy var appletStackView: UIStackView = {
        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 12
        return stack
    }()

    // MARK: - Data

    private let categories: [AppCategory] = [
        AppCategory(name: "全部", icon: "square.grid.2x2", color: .systemBlue),
        AppCategory(name: "工具", icon: "wrench", color: .systemOrange),
        AppCategory(name: "生活", icon: "house", color: .systemGreen),
        AppCategory(name: "效率", icon: "bolt", color: .systemPurple),
        AppCategory(name: "娱乐", icon: "gamecontroller", color: .systemPink),
        AppCategory(name: "教育", icon: "book", color: .systemTeal)
    ]

    private let recommendedApplets: [StoreApplet] = [
        StoreApplet(
            id: "todo_app",
            name: "待办清单",
            description: "高效管理你的每一件事",
            icon: "checklist",
            color: .systemBlue,
            category: "效率",
            rating: 4.8,
            downloads: "10万+"
        ),
        StoreApplet(
            id: "weather_app",
            name: "天气预报",
            description: "实时天气，精准预报",
            icon: "cloud.sun",
            color: .systemOrange,
            category: "生活",
            rating: 4.6,
            downloads: "50万+"
        ),
        StoreApplet(
            id: "calculator_app",
            name: "计算器",
            description: "科学计算，功能强大",
            icon: "number",
            color: .systemGreen,
            category: "工具",
            rating: 4.9,
            downloads: "100万+"
        ),
        StoreApplet(
            id: "notes_app",
            name: "便签笔记",
            description: "随手记录，灵感不丢",
            icon: "note.text",
            color: .systemPurple,
            category: "效率",
            rating: 4.7,
            downloads: "30万+"
        ),
        StoreApplet(
            id: "translate_app",
            name: "翻译助手",
            description: "多语言互译，沟通无阻",
            icon: "character.bubble",
            color: .systemPink,
            category: "工具",
            rating: 4.5,
            downloads: "20万+"
        )
    ]

    private var filteredApplets: [StoreApplet] = []

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        filteredApplets = recommendedApplets
        setupUI()
    }

    // MARK: - Setup

    private func setupUI() {
        title = "小程序商店"
        view.backgroundColor = .systemGroupedBackground
        navigationController?.navigationBar.prefersLargeTitles = true

        view.addSubview(searchBar)
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)

        contentView.addSubview(categoryTitleLabel)
        contentView.addSubview(categoryScrollView)
        categoryScrollView.addSubview(categoryStackView)

        contentView.addSubview(recommendedTitleLabel)
        contentView.addSubview(appletStackView)

        setupCategories()
        setupAppletList()

        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),

            scrollView.topAnchor.constraint(equalTo: searchBar.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),

            categoryTitleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            categoryTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            categoryTitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            categoryScrollView.topAnchor.constraint(equalTo: categoryTitleLabel.bottomAnchor, constant: 12),
            categoryScrollView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            categoryScrollView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            categoryScrollView.heightAnchor.constraint(equalToConstant: 90),

            categoryStackView.topAnchor.constraint(equalTo: categoryScrollView.topAnchor),
            categoryStackView.leadingAnchor.constraint(equalTo: categoryScrollView.leadingAnchor, constant: 20),
            categoryStackView.trailingAnchor.constraint(equalTo: categoryScrollView.trailingAnchor, constant: -20),
            categoryStackView.bottomAnchor.constraint(equalTo: categoryScrollView.bottomAnchor),
            categoryStackView.heightAnchor.constraint(equalTo: categoryScrollView.heightAnchor),

            recommendedTitleLabel.topAnchor.constraint(equalTo: categoryScrollView.bottomAnchor, constant: 24),
            recommendedTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            recommendedTitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            appletStackView.topAnchor.constraint(equalTo: recommendedTitleLabel.bottomAnchor, constant: 12),
            appletStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            appletStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            appletStackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
        ])
    }

    private func setupCategories() {
        for category in categories {
            let categoryView = CategoryView(category: category)
            categoryView.addGestureRecognizer(UITapGestureRecognizer(
                target: self,
                action: #selector(categoryTapped(_:))
            ))
            categoryStackView.addArrangedSubview(categoryView)
        }
    }

    private func setupAppletList() {
        for applet in filteredApplets {
            let cell = StoreAppletCell(applet: applet)
            cell.addGestureRecognizer(UITapGestureRecognizer(
                target: self,
                action: #selector(appletTapped(_:))
            ))
            appletStackView.addArrangedSubview(cell)
        }
    }

    private func refreshAppletList() {
        for view in appletStackView.arrangedSubviews {
            view.removeFromSuperview()
        }

        for applet in filteredApplets {
            let cell = StoreAppletCell(applet: applet)
            cell.addGestureRecognizer(UITapGestureRecognizer(
                target: self,
                action: #selector(appletTapped(_:))
            ))
            appletStackView.addArrangedSubview(cell)
        }
    }

    // MARK: - Actions

    @objc private func categoryTapped(_ gesture: UITapGestureRecognizer) {
        guard let view = gesture.view as? CategoryView,
              let category = view.category else { return }

        if category.name == "全部" {
            filteredApplets = recommendedApplets
        } else {
            filteredApplets = recommendedApplets.filter { $0.category == category.name }
        }

        refreshAppletList()
    }

    @objc private func appletTapped(_ gesture: UITapGestureRecognizer) {
        guard let view = gesture.view as? StoreAppletCell,
              let applet = view.applet else { return }

        openApplet(applet: applet)
    }

    private func openApplet(applet: StoreApplet) {
        let appletInfo = AppletInfo(
            id: applet.id,
            name: applet.name,
            version: "1.0.0"
        )
        let containerVC = MicroAppletContainerViewController(appletInfo: appletInfo)
        let nav = UINavigationController(rootViewController: containerVC)
        nav.modalPresentationStyle = .fullScreen
        present(nav, animated: true)
    }
}

// MARK: - UISearchBarDelegate

extension AppletStoreViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchText.isEmpty {
            filteredApplets = recommendedApplets
        } else {
            filteredApplets = recommendedApplets.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.description.localizedCaseInsensitiveContains(searchText)
            }
        }
        refreshAppletList()
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}

// MARK: - AppCategory Model

struct AppCategory {
    let name: String
    let icon: String
    let color: UIColor
}

// MARK: - CategoryView

class CategoryView: UIView {
    var category: AppCategory?

    private lazy var iconContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.cornerRadius = 14
        view.backgroundColor = .systemBlue.withAlphaComponent(0.1)
        return view
    }()

    private lazy var iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .systemBlue
        return imageView
    }()

    private lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = .label
        return label
    }()

    init(category: AppCategory) {
        super.init(frame: .zero)
        self.category = category
        setupUI()
        configure(with: category)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        addSubview(iconContainer)
        iconContainer.addSubview(iconImageView)
        addSubview(nameLabel)

        NSLayoutConstraint.activate([
            iconContainer.topAnchor.constraint(equalTo: topAnchor),
            iconContainer.centerXAnchor.constraint(equalTo: centerXAnchor),
            iconContainer.widthAnchor.constraint(equalToConstant: 56),
            iconContainer.heightAnchor.constraint(equalToConstant: 56),

            iconImageView.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 28),
            iconImageView.heightAnchor.constraint(equalToConstant: 28),

            nameLabel.topAnchor.constraint(equalTo: iconContainer.bottomAnchor, constant: 8),
            nameLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            nameLabel.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    private func configure(with category: AppCategory) {
        nameLabel.text = category.name
        iconImageView.image = UIImage(systemName: category.icon)
        iconImageView.tintColor = category.color
        iconContainer.backgroundColor = category.color.withAlphaComponent(0.1)
    }
}

// MARK: - StoreApplet Model

struct StoreApplet {
    let id: String
    let name: String
    let description: String
    let icon: String
    let color: UIColor
    let category: String
    let rating: Double
    let downloads: String
}

// MARK: - StoreAppletCell

class StoreAppletCell: UIView {
    var applet: StoreApplet?

    private lazy var iconContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.cornerRadius = 16
        view.backgroundColor = .systemBlue.withAlphaComponent(0.1)
        return view
    }()

    private lazy var iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .systemBlue
        return imageView
    }()

    private lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .label
        return label
    }()

    private lazy var descriptionLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 13)
        label.textColor = .secondaryLabel
        label.numberOfLines = 1
        return label
    }()

    private lazy var ratingLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 12)
        label.textColor = .secondaryLabel
        return label
    }()

    private lazy var starImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.image = UIImage(systemName: "star.fill")
        imageView.tintColor = .systemYellow
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private lazy var openButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("打开", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .systemBlue
        button.layer.cornerRadius = 14
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
        button.isUserInteractionEnabled = false
        return button
    }()

    init(applet: StoreApplet) {
        super.init(frame: .zero)
        self.applet = applet
        setupUI()
        configure(with: applet)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        backgroundColor = .secondarySystemGroupedBackground
        layer.cornerRadius = 16

        addSubview(iconContainer)
        iconContainer.addSubview(iconImageView)
        addSubview(nameLabel)
        addSubview(descriptionLabel)
        addSubview(starImageView)
        addSubview(ratingLabel)
        addSubview(openButton)

        NSLayoutConstraint.activate([
            iconContainer.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            iconContainer.centerYAnchor.constraint(equalTo: centerYAnchor),
            iconContainer.widthAnchor.constraint(equalToConstant: 52),
            iconContainer.heightAnchor.constraint(equalToConstant: 52),

            iconImageView.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 28),
            iconImageView.heightAnchor.constraint(equalToConstant: 28),

            nameLabel.leadingAnchor.constraint(equalTo: iconContainer.trailingAnchor, constant: 12),
            nameLabel.topAnchor.constraint(equalTo: topAnchor, constant: 16),
            nameLabel.trailingAnchor.constraint(equalTo: openButton.leadingAnchor, constant: -8),

            descriptionLabel.leadingAnchor.constraint(equalTo: iconContainer.trailingAnchor, constant: 12),
            descriptionLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            descriptionLabel.trailingAnchor.constraint(equalTo: openButton.leadingAnchor, constant: -8),

            starImageView.leadingAnchor.constraint(equalTo: iconContainer.trailingAnchor, constant: 12),
            starImageView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -16),
            starImageView.widthAnchor.constraint(equalToConstant: 14),
            starImageView.heightAnchor.constraint(equalToConstant: 14),

            ratingLabel.leadingAnchor.constraint(equalTo: starImageView.trailingAnchor, constant: 4),
            ratingLabel.centerYAnchor.constraint(equalTo: starImageView.centerYAnchor),

            openButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            openButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            openButton.widthAnchor.constraint(equalToConstant: 68),
            openButton.heightAnchor.constraint(equalToConstant: 32),

            heightAnchor.constraint(equalToConstant: 92)
        ])
    }

    private func configure(with applet: StoreApplet) {
        nameLabel.text = applet.name
        descriptionLabel.text = applet.description
        ratingLabel.text = String(format: "%.1f · %@", applet.rating, applet.downloads)
        iconImageView.image = UIImage(systemName: applet.icon)
        iconImageView.tintColor = applet.color
        iconContainer.backgroundColor = applet.color.withAlphaComponent(0.1)
    }
}

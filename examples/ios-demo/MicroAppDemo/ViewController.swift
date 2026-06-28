import UIKit
import MicroAppSDK

class ViewController: UIViewController {

    // MARK: - UI Components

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

    private lazy var welcomeCard: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.cornerRadius = 20
        view.clipsToBounds = true
        return view
    }()

    private lazy var gradientLayer: CAGradientLayer = {
        let gradient = CAGradientLayer()
        gradient.colors = [
            UIColor.systemBlue.cgColor,
            UIColor.systemPurple.cgColor
        ]
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        return gradient
    }()

    private lazy var welcomeTitleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "欢迎使用 MicroApp"
        label.textColor = .white
        label.font = .systemFont(ofSize: 24, weight: .bold)
        return label
    }()

    private lazy var welcomeSubtitleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "发现更多精彩小程序"
        label.textColor = UIColor.white.withAlphaComponent(0.8)
        label.font = .systemFont(ofSize: 14)
        return label
    }()

    private lazy var quickEntryTitleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "快捷入口"
        label.textColor = .label
        label.font = .systemFont(ofSize: 18, weight: .semibold)
        return label
    }()

    private lazy var quickEntryGridView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private lazy var recentTitleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "最近使用"
        label.textColor = .label
        label.font = .systemFont(ofSize: 18, weight: .semibold)
        return label
    }()

    private lazy var recentStackView: UIStackView = {
        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 12
        return stack
    }()

    private lazy var storeEntryButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("进入小程序商店", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .systemBlue
        button.layer.cornerRadius = 14
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.addTarget(self, action: #selector(storeButtonTapped), for: .touchUpInside)
        return button
    }()

    // MARK: - Data

    private let quickEntries: [QuickEntry] = [
        QuickEntry(title: "待办清单", icon: "checklist", color: .systemBlue, appletId: "todo_app"),
        QuickEntry(title: "天气预报", icon: "cloud.sun", color: .systemOrange, appletId: nil),
        QuickEntry(title: "计算器", icon: "number", color: .systemGreen, appletId: nil),
        QuickEntry(title: "便签笔记", icon: "note.text", color: .systemPurple, appletId: nil)
    ]

    private let recentApplets: [RecentApplet] = [
        RecentApplet(title: "待办清单", icon: "checklist", lastUsed: "刚刚"),
        RecentApplet(title: "天气预报", icon: "cloud.sun", lastUsed: "昨天"),
        RecentApplet(title: "计算器", icon: "number", lastUsed: "2天前")
    ]

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = welcomeCard.bounds
    }

    // MARK: - Setup

    private func setupUI() {
        title = "首页"
        view.backgroundColor = .systemGroupedBackground
        navigationController?.navigationBar.prefersLargeTitles = true

        view.addSubview(scrollView)
        scrollView.addSubview(contentView)

        contentView.addSubview(welcomeCard)
        welcomeCard.layer.insertSublayer(gradientLayer, at: 0)
        welcomeCard.addSubview(welcomeTitleLabel)
        welcomeCard.addSubview(welcomeSubtitleLabel)

        contentView.addSubview(quickEntryTitleLabel)
        contentView.addSubview(quickEntryGridView)
        setupQuickEntryGrid()

        contentView.addSubview(recentTitleLabel)
        contentView.addSubview(recentStackView)
        setupRecentApplets()

        contentView.addSubview(storeEntryButton)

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

            welcomeCard.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            welcomeCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            welcomeCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            welcomeCard.heightAnchor.constraint(equalToConstant: 140),

            welcomeTitleLabel.topAnchor.constraint(equalTo: welcomeCard.topAnchor, constant: 30),
            welcomeTitleLabel.leadingAnchor.constraint(equalTo: welcomeCard.leadingAnchor, constant: 24),
            welcomeTitleLabel.trailingAnchor.constraint(equalTo: welcomeCard.trailingAnchor, constant: -24),

            welcomeSubtitleLabel.topAnchor.constraint(equalTo: welcomeTitleLabel.bottomAnchor, constant: 8),
            welcomeSubtitleLabel.leadingAnchor.constraint(equalTo: welcomeCard.leadingAnchor, constant: 24),
            welcomeSubtitleLabel.trailingAnchor.constraint(equalTo: welcomeCard.trailingAnchor, constant: -24),

            quickEntryTitleLabel.topAnchor.constraint(equalTo: welcomeCard.bottomAnchor, constant: 32),
            quickEntryTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            quickEntryTitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            quickEntryGridView.topAnchor.constraint(equalTo: quickEntryTitleLabel.bottomAnchor, constant: 16),
            quickEntryGridView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            quickEntryGridView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            quickEntryGridView.heightAnchor.constraint(equalToConstant: 200),

            recentTitleLabel.topAnchor.constraint(equalTo: quickEntryGridView.bottomAnchor, constant: 32),
            recentTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            recentTitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            recentStackView.topAnchor.constraint(equalTo: recentTitleLabel.bottomAnchor, constant: 16),
            recentStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            recentStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            storeEntryButton.topAnchor.constraint(equalTo: recentStackView.bottomAnchor, constant: 32),
            storeEntryButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            storeEntryButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            storeEntryButton.heightAnchor.constraint(equalToConstant: 50),
            storeEntryButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
        ])
    }

    private func setupQuickEntryGrid() {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(0.5),
            heightDimension: .fractionalHeight(1.0)
        )
        let rowGroup = NSCollectionLayoutGroup.horizontal(
            layoutSize: NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0),
                heightDimension: .fractionalHeight(0.5)
            ),
            subitems: [itemSize]
        )
        rowGroup.interItemSpacing = .fixed(12)

        let verticalStack = UIStackView()
        verticalStack.translatesAutoresizingMaskIntoConstraints = false
        verticalStack.axis = .vertical
        verticalStack.spacing = 12
        verticalStack.distribution = .fillEqually

        for rowIndex in 0..<2 {
            let horizontalStack = UIStackView()
            horizontalStack.axis = .horizontal
            horizontalStack.spacing = 12
            horizontalStack.distribution = .fillEqually

            for colIndex in 0..<2 {
                let entryIndex = rowIndex * 2 + colIndex
                let entry = quickEntries[entryIndex]
                let entryView = QuickEntryView(entry: entry)
                entryView.addGestureRecognizer(UITapGestureRecognizer(
                    target: self,
                    action: #selector(quickEntryTapped(_:))
                ))
                entryView.tag = entryIndex
                horizontalStack.addArrangedSubview(entryView)
            }

            verticalStack.addArrangedSubview(horizontalStack)
        }

        quickEntryGridView.addSubview(verticalStack)
        NSLayoutConstraint.activate([
            verticalStack.topAnchor.constraint(equalTo: quickEntryGridView.topAnchor),
            verticalStack.leadingAnchor.constraint(equalTo: quickEntryGridView.leadingAnchor),
            verticalStack.trailingAnchor.constraint(equalTo: quickEntryGridView.trailingAnchor),
            verticalStack.bottomAnchor.constraint(equalTo: quickEntryGridView.bottomAnchor)
        ])
    }

    private func setupRecentApplets() {
        for applet in recentApplets {
            let cell = RecentAppletCell(applet: applet)
            cell.addGestureRecognizer(UITapGestureRecognizer(
                target: self,
                action: #selector(recentAppletTapped(_:))
            ))
            recentStackView.addArrangedSubview(cell)
        }
    }

    // MARK: - Actions

    @objc private func quickEntryTapped(_ gesture: UITapGestureRecognizer) {
        guard let view = gesture.view,
              let entryView = view as? QuickEntryView,
              let entry = entryView.entry else { return }

        if let appletId = entry.appletId {
            openApplet(appletId: appletId, title: entry.title)
        } else {
            showComingSoonAlert(title: entry.title)
        }
    }

    @objc private func recentAppletTapped(_ gesture: UITapGestureRecognizer) {
        guard let view = gesture.view,
              let cell = view as? RecentAppletCell,
              let applet = cell.applet else { return }

        if applet.title == "待办清单" {
            openApplet(appletId: "todo_app", title: applet.title)
        } else {
            showComingSoonAlert(title: applet.title)
        }
    }

    @objc private func storeButtonTapped() {
        tabBarController?.selectedIndex = 1
    }

    private func openApplet(appletId: String, title: String) {
        let appletInfo = AppletInfo(
            id: appletId,
            name: title,
            version: "1.0.0"
        )
        let containerVC = MicroAppletContainerViewController(appletInfo: appletInfo)
        let nav = UINavigationController(rootViewController: containerVC)
        nav.modalPresentationStyle = .fullScreen
        present(nav, animated: true)
    }

    private func showComingSoonAlert(title: String) {
        let alert = UIAlertController(
            title: title,
            message: "该小程序正在开发中，敬请期待！",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "确定", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - QuickEntry Model

struct QuickEntry {
    let title: String
    let icon: String
    let color: UIColor
    let appletId: String?
}

// MARK: - QuickEntryView

class QuickEntryView: UIView {
    var entry: QuickEntry?

    private lazy var iconContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.cornerRadius = 16
        view.backgroundColor = .systemBackground
        return view
    }()

    private lazy var iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .systemBlue
        return imageView
    }()

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 13, weight: .medium)
        label.textColor = .label
        return label
    }()

    init(entry: QuickEntry) {
        super.init(frame: .zero)
        self.entry = entry
        setupUI()
        configure(with: entry)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        backgroundColor = .secondarySystemGroupedBackground
        layer.cornerRadius = 16

        addSubview(iconContainer)
        iconContainer.addSubview(iconImageView)
        addSubview(titleLabel)

        NSLayoutConstraint.activate([
            iconContainer.centerXAnchor.constraint(equalTo: centerXAnchor),
            iconContainer.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -12),
            iconContainer.widthAnchor.constraint(equalToConstant: 48),
            iconContainer.heightAnchor.constraint(equalToConstant: 48),

            iconImageView.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 26),
            iconImageView.heightAnchor.constraint(equalToConstant: 26),

            titleLabel.topAnchor.constraint(equalTo: iconContainer.bottomAnchor, constant: 8),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8)
        ])
    }

    private func configure(with entry: QuickEntry) {
        titleLabel.text = entry.title
        iconImageView.image = UIImage(systemName: entry.icon)
        iconImageView.tintColor = entry.color
        iconContainer.backgroundColor = entry.color.withAlphaComponent(0.1)
    }
}

// MARK: - RecentApplet Model

struct RecentApplet {
    let title: String
    let icon: String
    let lastUsed: String
}

// MARK: - RecentAppletCell

class RecentAppletCell: UIView {
    var applet: RecentApplet?

    private lazy var iconContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.cornerRadius = 12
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

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textColor = .label
        return label
    }()

    private lazy var lastUsedLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 13)
        label.textColor = .secondaryLabel
        return label
    }()

    private lazy var arrowImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.image = UIImage(systemName: "chevron.right")
        imageView.tintColor = .tertiaryLabel
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    init(applet: RecentApplet) {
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
        layer.cornerRadius = 14

        addSubview(iconContainer)
        iconContainer.addSubview(iconImageView)
        addSubview(titleLabel)
        addSubview(lastUsedLabel)
        addSubview(arrowImageView)

        NSLayoutConstraint.activate([
            iconContainer.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            iconContainer.centerYAnchor.constraint(equalTo: centerYAnchor),
            iconContainer.widthAnchor.constraint(equalToConstant: 44),
            iconContainer.heightAnchor.constraint(equalToConstant: 44),

            iconImageView.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 24),
            iconImageView.heightAnchor.constraint(equalToConstant: 24),

            titleLabel.leadingAnchor.constraint(equalTo: iconContainer.trailingAnchor, constant: 12),
            titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: arrowImageView.leadingAnchor, constant: -8),

            lastUsedLabel.leadingAnchor.constraint(equalTo: iconContainer.trailingAnchor, constant: 12),
            lastUsedLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            lastUsedLabel.trailingAnchor.constraint(equalTo: arrowImageView.leadingAnchor, constant: -8),

            arrowImageView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            arrowImageView.centerYAnchor.constraint(equalTo: centerYAnchor),
            arrowImageView.widthAnchor.constraint(equalToConstant: 12),
            arrowImageView.heightAnchor.constraint(equalToConstant: 20),

            heightAnchor.constraint(equalToConstant: 76)
        ])
    }

    private func configure(with applet: RecentApplet) {
        titleLabel.text = applet.title
        lastUsedLabel.text = "最后使用：\(applet.lastUsed)"
        iconImageView.image = UIImage(systemName: applet.icon)
    }
}

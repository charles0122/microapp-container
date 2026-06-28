import UIKit
import MicroAppSDK

class ProfileViewController: UIViewController {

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

    private lazy var userInfoCard: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .secondarySystemGroupedBackground
        view.layer.cornerRadius = 16
        return view
    }()

    private lazy var avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.image = UIImage(systemName: "person.circle.fill")
        imageView.tintColor = .systemBlue
        imageView.contentMode = .scaleAspectFit
        imageView.layer.cornerRadius = 32
        imageView.clipsToBounds = true
        return imageView
    }()

    private lazy var usernameLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "MicroApp 用户"
        label.font = .systemFont(ofSize: 18, weight: .semibold)
        label.textColor = .label
        return label
    }()

    private lazy var userIdLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "ID: user_demo_001"
        label.font = .systemFont(ofSize: 14)
        label.textColor = .secondaryLabel
        return label
    }()

    private lazy var settingsStackView: UIStackView = {
        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 12
        return stack
    }()

    private lazy var aboutStackView: UIStackView = {
        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 12
        return stack
    }()

    private lazy var settingsTitleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "设置"
        label.font = .systemFont(ofSize: 18, weight: .semibold)
        label.textColor = .label
        return label
    }()

    private lazy var aboutTitleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "关于"
        label.font = .systemFont(ofSize: 18, weight: .semibold)
        label.textColor = .label
        return label
    }()

    // MARK: - Data

    private let settingsItems: [ProfileItem] = [
        ProfileItem(title: "清除缓存", icon: "trash", iconColor: .systemRed, type: .button),
        ProfileItem(title: "消息通知", icon: "bell", iconColor: .systemOrange, type: .toggle),
        ProfileItem(title: "隐私设置", icon: "lock", iconColor: .systemBlue, type: .disclosure)
    ]

    private let aboutItems: [ProfileItem] = [
        ProfileItem(title: "关于我们", icon: "info.circle", iconColor: .systemPurple, type: .disclosure),
        ProfileItem(title: "使用帮助", icon: "questionmark.circle", iconColor: .systemGreen, type: .disclosure),
        ProfileItem(title: "意见反馈", icon: "envelope", iconColor: .systemTeal, type: .disclosure),
        ProfileItem(title: "版本信息", icon: "number.circle", iconColor: .systemGray, type: .value("1.0.0"))
    ]

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    // MARK: - Setup

    private func setupUI() {
        title = "我的"
        view.backgroundColor = .systemGroupedBackground
        navigationController?.navigationBar.prefersLargeTitles = true

        view.addSubview(scrollView)
        scrollView.addSubview(contentView)

        contentView.addSubview(userInfoCard)
        userInfoCard.addSubview(avatarImageView)
        userInfoCard.addSubview(usernameLabel)
        userInfoCard.addSubview(userIdLabel)

        contentView.addSubview(settingsTitleLabel)
        contentView.addSubview(settingsStackView)

        contentView.addSubview(aboutTitleLabel)
        contentView.addSubview(aboutStackView)

        setupSettingItems()
        setupAboutItems()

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

            userInfoCard.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            userInfoCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            userInfoCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            userInfoCard.heightAnchor.constraint(equalToConstant: 100),

            avatarImageView.leadingAnchor.constraint(equalTo: userInfoCard.leadingAnchor, constant: 20),
            avatarImageView.centerYAnchor.constraint(equalTo: userInfoCard.centerYAnchor),
            avatarImageView.widthAnchor.constraint(equalToConstant: 64),
            avatarImageView.heightAnchor.constraint(equalToConstant: 64),

            usernameLabel.leadingAnchor.constraint(equalTo: avatarImageView.trailingAnchor, constant: 16),
            usernameLabel.topAnchor.constraint(equalTo: userInfoCard.topAnchor, constant: 24),
            usernameLabel.trailingAnchor.constraint(equalTo: userInfoCard.trailingAnchor, constant: -20),

            userIdLabel.leadingAnchor.constraint(equalTo: avatarImageView.trailingAnchor, constant: 16),
            userIdLabel.topAnchor.constraint(equalTo: usernameLabel.bottomAnchor, constant: 6),
            userIdLabel.trailingAnchor.constraint(equalTo: userInfoCard.trailingAnchor, constant: -20),

            settingsTitleLabel.topAnchor.constraint(equalTo: userInfoCard.bottomAnchor, constant: 32),
            settingsTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            settingsTitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            settingsStackView.topAnchor.constraint(equalTo: settingsTitleLabel.bottomAnchor, constant: 12),
            settingsStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            settingsStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            aboutTitleLabel.topAnchor.constraint(equalTo: settingsStackView.bottomAnchor, constant: 32),
            aboutTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            aboutTitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            aboutStackView.topAnchor.constraint(equalTo: aboutTitleLabel.bottomAnchor, constant: 12),
            aboutStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            aboutStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            aboutStackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
        ])
    }

    private func setupSettingItems() {
        for item in settingsItems {
            let cell = ProfileItemCell(item: item)
            cell.addGestureRecognizer(UITapGestureRecognizer(
                target: self,
                action: #selector(settingItemTapped(_:))
            ))
            settingsStackView.addArrangedSubview(cell)
        }
    }

    private func setupAboutItems() {
        for item in aboutItems {
            let cell = ProfileItemCell(item: item)
            cell.addGestureRecognizer(UITapGestureRecognizer(
                target: self,
                action: #selector(aboutItemTapped(_:))
            ))
            aboutStackView.addArrangedSubview(cell)
        }
    }

    // MARK: - Actions

    @objc private func settingItemTapped(_ gesture: UITapGestureRecognizer) {
        guard let cell = gesture.view as? ProfileItemCell,
              let item = cell.item else { return }

        switch item.title {
        case "清除缓存":
            showClearCacheAlert()
        case "消息通知":
            break
        default:
            showComingSoonAlert(title: item.title)
        }
    }

    @objc private func aboutItemTapped(_ gesture: UITapGestureRecognizer) {
        guard let cell = gesture.view as? ProfileItemCell,
              let item = cell.item else { return }

        showComingSoonAlert(title: item.title)
    }

    private func showClearCacheAlert() {
        let alert = UIAlertController(
            title: "清除缓存",
            message: "确定要清除所有小程序缓存吗？",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "确定", style: .destructive) { [weak self] _ in
            MicroAppSDK.clearCache()
            self?.showCacheClearedToast()
        })
        present(alert, animated: true)
    }

    private func showCacheClearedToast() {
        let alert = UIAlertController(
            title: nil,
            message: "缓存已清除",
            preferredStyle: .alert
        )
        present(alert, animated: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak alert] in
            alert?.dismiss(animated: true)
        }
    }

    private func showComingSoonAlert(title: String) {
        let alert = UIAlertController(
            title: title,
            message: "功能正在开发中，敬请期待！",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "确定", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - ProfileItem Model

struct ProfileItem {
    enum ItemType {
        case disclosure
        case toggle
        case button
        case value(String)
    }

    let title: String
    let icon: String
    let iconColor: UIColor
    let type: ItemType
}

// MARK: - ProfileItemCell

class ProfileItemCell: UIView {
    var item: ProfileItem?

    private lazy var iconContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.cornerRadius = 10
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

    private lazy var arrowImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.image = UIImage(systemName: "chevron.right")
        imageView.tintColor = .tertiaryLabel
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private lazy var toggleSwitch: UISwitch = {
        let toggle = UISwitch()
        toggle.translatesAutoresizingMaskIntoConstraints = false
        toggle.isOn = true
        return toggle
    }()

    private lazy var valueLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 15)
        label.textColor = .secondaryLabel
        label.textAlignment = .right
        return label
    }()

    init(item: ProfileItem) {
        super.init(frame: .zero)
        self.item = item
        setupUI()
        configure(with: item)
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

        NSLayoutConstraint.activate([
            iconContainer.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            iconContainer.centerYAnchor.constraint(equalTo: centerYAnchor),
            iconContainer.widthAnchor.constraint(equalToConstant: 36),
            iconContainer.heightAnchor.constraint(equalToConstant: 36),

            iconImageView.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 20),
            iconImageView.heightAnchor.constraint(equalToConstant: 20),

            titleLabel.leadingAnchor.constraint(equalTo: iconContainer.trailingAnchor, constant: 12),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor),

            heightAnchor.constraint(equalToConstant: 56)
        ])
    }

    private func configure(with item: ProfileItem) {
        titleLabel.text = item.title
        iconImageView.image = UIImage(systemName: item.icon)
        iconImageView.tintColor = item.iconColor
        iconContainer.backgroundColor = item.iconColor.withAlphaComponent(0.1)

        switch item.type {
        case .disclosure:
            addSubview(arrowImageView)
            NSLayoutConstraint.activate([
                arrowImageView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
                arrowImageView.centerYAnchor.constraint(equalTo: centerYAnchor),
                arrowImageView.widthAnchor.constraint(equalToConstant: 12),
                arrowImageView.heightAnchor.constraint(equalToConstant: 20),
                titleLabel.trailingAnchor.constraint(equalTo: arrowImageView.leadingAnchor, constant: -8)
            ])

        case .toggle:
            addSubview(toggleSwitch)
            NSLayoutConstraint.activate([
                toggleSwitch.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
                toggleSwitch.centerYAnchor.constraint(equalTo: centerYAnchor),
                titleLabel.trailingAnchor.constraint(equalTo: toggleSwitch.leadingAnchor, constant: -8)
            ])

        case .button:
            addSubview(arrowImageView)
            NSLayoutConstraint.activate([
                arrowImageView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
                arrowImageView.centerYAnchor.constraint(equalTo: centerYAnchor),
                arrowImageView.widthAnchor.constraint(equalToConstant: 12),
                arrowImageView.heightAnchor.constraint(equalToConstant: 20),
                titleLabel.trailingAnchor.constraint(equalTo: arrowImageView.leadingAnchor, constant: -8)
            ])

        case .value(let value):
            addSubview(valueLabel)
            valueLabel.text = value
            NSLayoutConstraint.activate([
                valueLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
                valueLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
                valueLabel.leadingAnchor.constraint(equalTo: titleLabel.trailingAnchor, constant: 8)
            ])
        }
    }
}

import UIKit

/// Todo 待办项模型
struct TodoItem: Codable, Identifiable {
    var id: String
    var title: String
    var completed: Bool
    var createdAt: Date
    var completedAt: Date?
    var priority: Priority
    
    enum Priority: Int, Codable {
        case low = 0
        case medium = 1
        case high = 2
        
        var title: String {
            switch self {
            case .low: return "低"
            case .medium: return "中"
            case .high: return "高"
            }
        }
        
        var color: UIColor {
            switch self {
            case .low: return .systemGreen
            case .medium: return .systemOrange
            case .high: return .systemRed
            }
        }
    }
    
    init(id: String = UUID().uuidString, title: String, priority: Priority = .medium) {
        self.id = id
        self.title = title
        self.completed = false
        self.createdAt = Date()
        self.priority = priority
    }
}

/// 待办列表页面
class TodoListViewController: UIViewController {
    
    // MARK: - UI Components
    
    private lazy var tableView: UITableView = {
        let table = UITableView(frame: .zero, style: .insetGrouped)
        table.translatesAutoresizingMaskIntoConstraints = false
        table.delegate = self
        table.dataSource = self
        table.register(TodoCell.self, forCellReuseIdentifier: TodoCell.identifier)
        table.rowHeight = UITableView.automaticDimension
        table.estimatedRowHeight = 60
        return table
    }()
    
    private lazy var addButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setImage(UIImage(systemName: "plus.circle.fill"), for: .normal)
        button.tintColor = .systemBlue
        button.addTarget(self, action: #selector(addTodoTapped), for: .touchUpInside)
        return button
    }()
    
    private lazy var emptyView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isHidden = true
        
        let imageView = UIImageView(image: UIImage(systemName: "checkmark.circle"))
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.tintColor = .systemGray3
        imageView.contentMode = .scaleAspectFit
        
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "暂无待办事项"
        label.textColor = .systemGray
        label.font = .systemFont(ofSize: 16)
        
        view.addSubview(imageView)
        view.addSubview(label)
        
        NSLayoutConstraint.activate([
            imageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -20),
            imageView.widthAnchor.constraint(equalToConstant: 60),
            imageView.heightAnchor.constraint(equalToConstant: 60),
            
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 16)
        ])
        
        return view
    }()
    
    // MARK: - Data
    
    private var todos: [TodoItem] = []
    private let storageKey = "todo_items"
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadTodos()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        title = "待办事项"
        view.backgroundColor = .systemGroupedBackground
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "plus"),
            style: .plain,
            target: self,
            action: #selector(addTodoTapped)
        )
        
        view.addSubview(tableView)
        view.addSubview(emptyView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            emptyView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyView.widthAnchor.constraint(equalToConstant: 200),
            emptyView.heightAnchor.constraint(equalToConstant: 120)
        ])
    }
    
    // MARK: - Data Management
    
    private func loadTodos() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([TodoItem].self, from: data) {
            todos = decoded
        }
        updateEmptyState()
        tableView.reloadData()
    }
    
    private func saveTodos() {
        if let encoded = try? JSONEncoder().encode(todos) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }
    
    private func updateEmptyState() {
        emptyView.isHidden = !todos.isEmpty
        tableView.isHidden = todos.isEmpty
    }
    
    // MARK: - Actions
    
    @objc private func addTodoTapped() {
        showAddTodoAlert()
    }
    
    private func showAddTodoAlert() {
        let alert = UIAlertController(title: "新建待办", message: nil, preferredStyle: .alert)
        
        alert.addTextField { textField in
            textField.placeholder = "待办内容"
        }
        
        let prioritySegment = UISegmentedControl(items: ["低", "中", "高"])
        prioritySegment.selectedSegmentIndex = 1
        
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        alert.addAction(UIAlertAction(title: "添加", style: .default) { [weak self] _ in
            guard let text = alert.textFields?.first?.text, !text.isEmpty else { return }
            let priority = TodoItem.Priority(rawValue: prioritySegment.selectedSegmentIndex) ?? .medium
            self?.addTodo(title: text, priority: priority)
        })
        
        alert.view.addSubview(prioritySegment)
        prioritySegment.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            prioritySegment.topAnchor.constraint(equalTo: alert.view.topAnchor, constant: 100),
            prioritySegment.leadingAnchor.constraint(equalTo: alert.view.leadingAnchor, constant: 20),
            prioritySegment.trailingAnchor.constraint(equalTo: alert.view.trailingAnchor, constant: -20)
        ])
        
        present(alert, animated: true)
    }
    
    private func addTodo(title: String, priority: TodoItem.Priority) {
        let todo = TodoItem(title: title, priority: priority)
        todos.insert(todo, at: 0)
        saveTodos()
        updateEmptyState()
        tableView.insertRows(at: [IndexPath(row: 0, section: 0)], with: .automatic)
    }
    
    private func toggleTodo(at indexPath: IndexPath) {
        todos[indexPath.row].completed.toggle()
        if todos[indexPath.row].completed {
            todos[indexPath.row].completedAt = Date()
        } else {
            todos[indexPath.row].completedAt = nil
        }
        saveTodos()
        tableView.reloadRows(at: [indexPath], with: .automatic)
    }
    
    private func deleteTodo(at indexPath: IndexPath) {
        todos.remove(at: indexPath.row)
        saveTodos()
        updateEmptyState()
        tableView.deleteRows(at: [indexPath], with: .automatic)
    }
}

// MARK: - UITableViewDataSource

extension TodoListViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return todos.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: TodoCell.identifier, for: indexPath) as? TodoCell else {
            return UITableViewCell()
        }
        
        let todo = todos[indexPath.row]
        cell.configure(with: todo)
        cell.onToggle = { [weak self] in
            self?.toggleTodo(at: indexPath)
        }
        
        return cell
    }
}

// MARK: - UITableViewDelegate

extension TodoListViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "删除") { [weak self] _, _, completion in
            self?.deleteTodo(at: indexPath)
            completion(true)
        }
        deleteAction.image = UIImage(systemName: "trash")
        
        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        toggleTodo(at: indexPath)
    }
}

// MARK: - TodoCell

class TodoCell: UITableViewCell {
    static let identifier = "TodoCell"
    
    private let checkboxButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 16)
        label.numberOfLines = 2
        return label
    }()
    
    private let priorityBadge: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 10, weight: .medium)
        label.textColor = .white
        label.textAlignment = .center
        label.layer.cornerRadius = 4
        label.clipsToBounds = true
        return label
    }()
    
    var onToggle: (() -> Void)?
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.addSubview(checkboxButton)
        contentView.addSubview(titleLabel)
        contentView.addSubview(priorityBadge)
        
        checkboxButton.addTarget(self, action: #selector(checkboxTapped), for: .touchUpInside)
        
        NSLayoutConstraint.activate([
            checkboxButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            checkboxButton.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            checkboxButton.widthAnchor.constraint(equalToConstant: 30),
            checkboxButton.heightAnchor.constraint(equalToConstant: 30),
            
            titleLabel.leadingAnchor.constraint(equalTo: checkboxButton.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: priorityBadge.leadingAnchor, constant: -8),
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            titleLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),
            
            priorityBadge.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            priorityBadge.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            priorityBadge.widthAnchor.constraint(equalToConstant: 28),
            priorityBadge.heightAnchor.constraint(equalToConstant: 18)
        ])
    }
    
    func configure(with todo: TodoItem) {
        titleLabel.text = todo.title
        titleLabel.textColor = todo.completed ? .systemGray : .label
        
        let imageName = todo.completed ? "checkmark.circle.fill" : "circle"
        checkboxButton.setImage(UIImage(systemName: imageName), for: .normal)
        checkboxButton.tintColor = todo.completed ? .systemGreen : .systemGray
        
        priorityBadge.text = todo.priority.title
        priorityBadge.backgroundColor = todo.priority.color
        priorityBadge.isHidden = todo.completed
    }
    
    @objc private func checkboxTapped() {
        onToggle?()
    }
}

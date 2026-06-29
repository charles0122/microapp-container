import 'package:flutter/material.dart';
import 'package:microapp_runtime/microapp_runtime.dart';

void main() {
  runApp(const TodoApp());
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Todo 小程序示例',
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
      ),
      home: const TodoHomePage(),
    );
  }
}

class TodoHomePage extends StatefulWidget {
  const TodoHomePage({super.key});

  @override
  State<TodoHomePage> createState() => _TodoHomePageState();
}

class _TodoHomePageState extends State<TodoHomePage> {
  late MicroAppRuntime _runtime;
  bool _isLoading = true;
  String? _error;
  Map<String, dynamic>? _stats;

  @override
  void initState() {
    super.initState();
    _initializeRuntime();
  }

  Future<void> _initializeRuntime() async {
    try {
      // 创建运行时实例
      _runtime = MicroAppRuntime(
        appId: 'todo-app',
        appName: '待办事项',
        debug: true,
      );

      // 初始化
      await _runtime.initialize();

      // 注册组件
      ComponentMapperRegistry.registerDefaultComponents();

      // 设置初始数据
      await _setupInitialData();

      setState(() {
        _isLoading = false;
      });

      // 更新统计数据
      _updateStats();
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _setupInitialData() async {
    // 设置小程序配置
    await _runtime.setConfig({
      'window': {
        'navigationBarTitleText': '待办事项',
        'navigationBarBackgroundColor': '#ffffff',
      },
    });

    // 设置初始待办数据
    await _runtime.setData({
      'todos': [
        {
          'id': 1,
          'text': '完成 MVP 闭环示例',
          'completed': false,
          'priority': 'high',
        },
        {
          'id': 2,
          'text': '测试数据绑定功能',
          'completed': true,
          'priority': 'normal',
        },
        {
          'id': 3,
          'text': '完善组件映射器',
          'completed': false,
          'priority': 'normal',
        },
      ],
      'inputValue': '',
      'nextId': 4,
    });
  }

  void _updateStats() {
    final todos = _runtime.data['todos'] as List<dynamic>? ?? [];
    final totalCount = todos.length;
    final completedCount = todos.where((t) => t['completed'] == true).length;
    final remainingCount = totalCount - completedCount;
    final progressPercent = totalCount > 0
        ? ((completedCount / totalCount) * 100).round()
        : 0;

    setState(() {
      _stats = {
        'totalCount': totalCount,
        'completedCount': completedCount,
        'remainingCount': remainingCount,
        'progressPercent': progressPercent,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('待办事项小程序'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _updateStats,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              '加载失败',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _isLoading = true;
                  _error = null;
                });
                _initializeRuntime();
              },
              child: const Text('重试'),
            ),
          ],
        ),
      );
    }

    return _buildTodoUI();
  }

  Widget _buildTodoUI() {
    final todos = _runtime.data['todos'] as List<dynamic>? ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 统计卡片
          _buildStatsCard(),
          const SizedBox(height: 16),

          // 输入区域
          _buildInputSection(),
          const SizedBox(height: 16),

          // 待办列表
          _buildTodoList(todos),
          const SizedBox(height: 16),

          // 进度条
          _buildProgressBar(),
        ],
      ),
    );
  }

  Widget _buildStatsCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '📊 统计',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  '总计',
                  '${_stats?['totalCount'] ?? 0}',
                  Icons.list_alt,
                  Colors.blue,
                ),
                _buildStatItem(
                  '已完成',
                  '${_stats?['completedCount'] ?? 0}',
                  Icons.check_circle,
                  Colors.green,
                ),
                _buildStatItem(
                  '待完成',
                  '${_stats?['remainingCount'] ?? 0}',
                  Icons.pending,
                  Colors.orange,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildInputSection() {
    final controller = TextEditingController();

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                decoration: const InputDecoration(
                  hintText: '输入新的待办事项...',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                onSubmitted: (value) => _addTodo(controller),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: () => _addTodo(controller),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: const Text('添加'),
            ),
          ],
        ),
      ),
    );
  }

  void _addTodo(TextEditingController controller) {
    final text = controller.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入待办事项')),
      );
      return;
    }

    final todos = List<Map<String, dynamic>>.from(
      _runtime.data['todos'] as List? ?? [],
    );
    todos.insert(0, {
      'id': (_runtime.data['nextId'] as int? ?? 1) as int,
      'text': text,
      'completed': false,
      'priority': 'normal',
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    });

    _runtime.setData({
      'todos': todos,
      'nextId': ((_runtime.data['nextId'] as int? ?? 1) + 1) as int,
    });

    controller.clear();
    _updateStats();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('添加成功')),
    );
  }

  Widget _buildTodoList(List<dynamic> todos) {
    if (todos.isEmpty) {
      return Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              const Icon(
                Icons.note_add,
                size: 64,
                color: Colors.grey,
              ),
              const SizedBox(height: 16),
              Text(
                '暂无待办事项',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '点击上方添加按钮创建新待办',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      elevation: 2,
      child: Column(
        children: todos.map((todo) {
          final todoMap = Map<String, dynamic>.from(todo);
          return _buildTodoItem(todoMap);
        }).toList(),
      ),
    );
  }

  Widget _buildTodoItem(Map<String, dynamic> todo) {
    final isCompleted = todo['completed'] == true;
    final isHighPriority = todo['priority'] == 'high';

    return ListTile(
      leading: Checkbox(
        value: isCompleted,
        onChanged: (value) => _toggleTodo(todo),
        activeColor: Colors.green,
      ),
      title: Text(
        todo['text'] as String? ?? '',
        style: TextStyle(
          decoration: isCompleted ? TextDecoration.lineThrough : null,
          color: isCompleted ? Colors.grey : Colors.black,
        ),
      ),
      subtitle: isHighPriority
          ? const Text(
              '高优先级',
              style: TextStyle(color: Colors.orange, fontSize: 12),
            )
          : null,
      trailing: IconButton(
        icon: const Icon(Icons.delete, color: Colors.red),
        onPressed: () => _deleteTodo(todo),
      ),
    );
  }

  void _toggleTodo(Map<String, dynamic> todo) {
    final todos = List<Map<String, dynamic>>.from(
      _runtime.data['todos'] as List? ?? [],
    );

    final index = todos.indexWhere((t) => t['id'] == todo['id']);
    if (index != -1) {
      todos[index] = {
        ...todos[index],
        'completed': !todos[index]['completed'],
      };

      _runtime.setData({
        'todos': todos,
      });

      _updateStats();
    }
  }

  void _deleteTodo(Map<String, dynamic> todo) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: const Text('确定要删除这条待办事项吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _performDelete(todo);
            },
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _performDelete(Map<String, dynamic> todo) {
    final todos = List<Map<String, dynamic>>.from(
      _runtime.data['todos'] as List? ?? [],
    );
    todos.removeWhere((t) => t['id'] == todo['id']);

    _runtime.setData({
      'todos': todos,
    });

    _updateStats();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('删除成功')),
    );
  }

  Widget _buildProgressBar() {
    final progress = (_stats?['progressPercent'] ?? 0) / 100.0;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '📈 完成进度',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${_stats?['progressPercent'] ?? 0}%',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 12,
                backgroundColor: Colors.grey[200],
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _runtime.dispose();
    super.dispose();
  }
}

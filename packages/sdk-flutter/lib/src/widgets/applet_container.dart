/// 小程序容器Widget

import 'dart:convert';
import 'package:flutter/material.dart';
import '../core/microapp_sdk.dart';
import '../core/runtime.dart';
import '../models/applet.dart';
import '../utils/logger.dart';
import '../manager/storage_manager.dart';

class MicroAppletContainer extends StatefulWidget {
  final String appletId;
  final String? initialPage;
  final Map<String, String>? query;

  const MicroAppletContainer({
    super.key,
    required this.appletId,
    this.initialPage,
    this.query,
  });

  @override
  State<MicroAppletContainer> createState() => _MicroAppletContainerState();
}

class _MicroAppletContainerState extends State<MicroAppletContainer> {
  final Logger _logger = Logger();
  AppletInfo? _appletInfo;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadApplet();
  }

  Future<void> _loadApplet() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      if (!MicroAppSDK.isInitialized) {
        throw StateError('MicroAppSDK is not initialized. Call MicroAppSDK.init() first.');
      }

      await MicroAppSDK.launchApplet(
        appletId: widget.appletId,
        initialPage: widget.initialPage,
        query: widget.query,
      );

      setState(() {
        _appletInfo = MicroAppSDK.currentApplet;
        _isLoading = false;
      });
    } catch (e, stackTrace) {
      _logger.error('Failed to load applet: ${widget.appletId}', e, stackTrace);
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingView();
    }

    if (_error != null) {
      return _buildErrorView();
    }

    return _buildAppletView();
  }

  Widget _buildLoadingView() {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            const Text('加载小程序中...'),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView() {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              const Text(
                '小程序加载失败',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _loadApplet,
                child: const Text('重新加载'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppletView() {
    return Scaffold(
      appBar: AppBar(
        title: Text(_appletInfo?.name ?? '小程序'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'about') {
                _showAboutDialog();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'about',
                child: Text('关于小程序'),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () async {
              await MicroAppSDK.closeApplet();
              if (mounted) Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: _AppletContent(appletId: widget.appletId),
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AboutDialog(
        applicationName: _appletInfo?.name ?? '小程序',
        applicationVersion: _appletInfo?.version ?? '1.0.0',
        applicationIcon: const CircleAvatar(
          child: Icon(Icons.checklist),
        ),
        children: [
          Text(_appletInfo?.description ?? ''),
          const SizedBox(height: 8),
          Text('开发者: ${_appletInfo?.developer ?? ''}'),
        ],
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}

class _AppletContent extends StatefulWidget {
  final String appletId;

  const _AppletContent({required this.appletId});

  @override
  State<_AppletContent> createState() => _AppletContentState();
}

class _AppletContentState extends State<_AppletContent> {
  final _logger = Logger();
  int _currentPageIndex = 0;

  final List<Map<String, dynamic>> _pages = [
    {
      'id': 'index',
      'title': '待办',
      'icon': Icons.checklist,
    },
    {
      'id': 'statistics',
      'title': '统计',
      'icon': Icons.bar_chart,
    },
    {
      'id': 'profile',
      'title': '我的',
      'icon': Icons.person,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: _buildPageContent(),
        ),
        _buildTabBar(),
      ],
    );
  }

  Widget _buildPageContent() {
    switch (_currentPageIndex) {
      case 0:
        return _TodoListPage(appletId: widget.appletId);
      case 1:
        return _StatisticsPage(appletId: widget.appletId);
      case 2:
        return _AppProfilePage(appletId: widget.appletId);
      default:
        return Container();
    }
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: _pages.asMap().entries.map((entry) {
            final index = entry.key;
            final page = entry.value;
            final isSelected = index == _currentPageIndex;
            return Expanded(
              child: InkWell(
                onTap: () {
                  setState(() {
                    _currentPageIndex = index;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        page['icon'] as IconData,
                        color: isSelected ? Colors.blue : Colors.grey,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        page['title'] as String,
                        style: TextStyle(
                          fontSize: 12,
                          color: isSelected ? Colors.blue : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _TodoListPage extends StatefulWidget {
  final String appletId;

  const _TodoListPage({required this.appletId});

  @override
  State<_TodoListPage> createState() => _TodoListPageState();
}

class _TodoListPageState extends State<_TodoListPage> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, dynamic>> _todos = [];
  bool _showCompleted = true;
  bool _isLoading = true;
  late final StorageManager _storage;

  static const String _storageKey = 'todo_list';

  @override
  void initState() {
    super.initState();
    _storage = StorageManager(widget.appletId);
    _loadTodos();
  }

  Future<void> _loadTodos() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final stored = await _storage.getString(_storageKey);
      if (stored != null && stored.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(stored);
        setState(() {
          _todos.addAll(decoded.cast<Map<String, dynamic>>());
        });
      } else {
        setState(() {
          _todos.addAll([
            {'id': '1', 'title': '学习 Flutter 开发', 'completed': true, 'createdAt': DateTime.now().millisecondsSinceEpoch},
            {'id': '2', 'title': '集成小程序 SDK', 'completed': false, 'createdAt': DateTime.now().millisecondsSinceEpoch},
            {'id': '3', 'title': '测试 Todo 小程序功能', 'completed': false, 'createdAt': DateTime.now().millisecondsSinceEpoch},
            {'id': '4', 'title': '编写接入文档', 'completed': false, 'createdAt': DateTime.now().millisecondsSinceEpoch},
          ]);
        });
        _saveTodos();
      }
    } catch (e) {
      Logger().error('Failed to load todos', e);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveTodos() async {
    try {
      await _storage.setString(_storageKey, jsonEncode(_todos));
    } catch (e) {
      Logger().error('Failed to save todos', e);
    }
  }

  void _addTodo() {
    final title = _controller.text.trim();
    if (title.isEmpty) return;

    setState(() {
      _todos.insert(0, {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'title': title,
        'completed': false,
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      });
    });

    _controller.clear();
    _saveTodos();
  }

  void _toggleTodo(int index) {
    setState(() {
      _todos[index]['completed'] = !_todos[index]['completed'];
    });
    _saveTodos();
  }

  void _deleteTodo(int index) {
    setState(() {
      _todos.removeAt(index);
    });
    _saveTodos();
  }

  void _clearCompleted() {
    setState(() {
      _todos.removeWhere((t) => t['completed'] == true);
    });
    _saveTodos();
  }

  List<Map<String, dynamic>> get _filteredTodos {
    if (_showCompleted) return _todos;
    return _todos.where((t) => !t['completed']).toList();
  }

  int get _completedCount => _todos.where((t) => t['completed'] == true).length;
  int get _totalCount => _todos.length;
  double get _completionRate => _totalCount == 0 ? 0 : _completedCount / _totalCount;

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInputArea(),
          const SizedBox(height: 16),
          _buildStatsBar(),
          const SizedBox(height: 12),
          _buildFilterBar(),
          const SizedBox(height: 8),
          Expanded(
            child: _buildTodoList(),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: '添加新的待办事项...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              prefixIcon: const Icon(Icons.add_task),
            ),
            onSubmitted: (_) => _addTodo(),
          ),
        ),
        const SizedBox(width: 8),
        ElevatedButton.icon(
          onPressed: _addTodo,
          icon: const Icon(Icons.add),
          label: const Text('添加'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade50, Colors.purple.shade50],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '完成进度',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$_completedCount / $_totalCount',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 60,
            height: 60,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 60,
                  height: 60,
                  child: CircularProgressIndicator(
                    value: _completionRate,
                    strokeWidth: 6,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _completionRate == 1 ? Colors.green : Colors.blue,
                    ),
                  ),
                ),
                Text(
                  '${(_completionRate * 100).toInt()}%',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '全部 (${_filteredTodos.length})',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        Row(
          children: [
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _showCompleted = !_showCompleted;
                });
              },
              icon: Icon(
                _showCompleted ? Icons.visibility : Icons.visibility_off,
                size: 18,
              ),
              label: Text(_showCompleted ? '隐藏已完成' : '显示已完成'),
            ),
            if (_completedCount > 0)
              TextButton.icon(
                onPressed: _clearCompleted,
                icon: const Icon(Icons.delete_sweep, size: 18, color: Colors.red),
                label: const Text(
                  '清除已完成',
                  style: TextStyle(color: Colors.red),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildTodoList() {
    if (_filteredTodos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _showCompleted ? Icons.check_circle_outline : Icons.task_alt,
              size: 72,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Text(
              _showCompleted ? '暂无待办事项' : '没有未完成的任务',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '点击上方添加按钮创建新任务',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 13,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _filteredTodos.length,
      itemBuilder: (context, index) {
        final todo = _filteredTodos[index];
        final isCompleted = todo['completed'] == true;
        return Dismissible(
          key: Key(todo['id']),
          direction: DismissDirection.endToStart,
          onDismissed: (_) => _deleteTodo(index),
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.delete, color: Colors.white),
                SizedBox(height: 4),
                Text(
                  '删除',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ),
          ),
          child: Card(
            margin: const EdgeInsets.only(bottom: 8),
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: ListTile(
              leading: Checkbox(
                value: isCompleted,
                onChanged: (_) => _toggleTodo(index),
                shape: const CircleBorder(),
              ),
              title: Text(
                todo['title'],
                style: TextStyle(
                  decoration: isCompleted ? TextDecoration.lineThrough : null,
                  color: isCompleted ? Colors.grey : null,
                  fontWeight: isCompleted ? FontWeight.normal : FontWeight.w500,
                ),
              ),
              subtitle: todo['createdAt'] != null
                  ? Text(
                      _formatDate(todo['createdAt']),
                      style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                    )
                  : null,
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.grey),
                onPressed: () => _deleteTodo(index),
              ),
              onTap: () => _toggleTodo(index),
            ),
          ),
        );
      },
    );
  }

  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return '';
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      return '今天 ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (diff.inDays == 1) {
      return '昨天 ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else {
      return '${date.month}月${date.day}日';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class _StatisticsPage extends StatefulWidget {
  final String appletId;

  const _StatisticsPage({required this.appletId});

  @override
  State<_StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<_StatisticsPage> {
  late final StorageManager _storage;
  List<Map<String, dynamic>> _todos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _storage = StorageManager(widget.appletId);
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final stored = await _storage.getString('todo_list');
      if (stored != null && stored.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(stored);
        setState(() {
          _todos = decoded.cast<Map<String, dynamic>>();
        });
      }
    } catch (e) {
      Logger().error('Failed to load stats', e);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  int get _totalCount => _todos.length;
  int get _completedCount => _todos.where((t) => t['completed'] == true).length;
  int get _pendingCount => _todos.where((t) => t['completed'] == false).length;
  double get _completionRate => _totalCount == 0 ? 0 : _completedCount / _totalCount;

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '数据统计',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildOverviewCard(),
          const SizedBox(height: 16),
          _buildStatsGrid(),
          const SizedBox(height: 16),
          _buildProgressSection(),
        ],
      ),
    );
  }

  Widget _buildOverviewCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade400, Colors.purple.shade400],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '总完成率',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${(_completionRate * 100).toInt()}%',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _completionRate,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.3,
      children: [
        _buildStatCard(
          icon: Icons.list_alt,
          label: '总任务数',
          value: '$_totalCount',
          color: Colors.blue,
        ),
        _buildStatCard(
          icon: Icons.check_circle,
          label: '已完成',
          value: '$_completedCount',
          color: Colors.green,
        ),
        _buildStatCard(
          icon: Icons.pending_actions,
          label: '进行中',
          value: '$_pendingCount',
          color: Colors.orange,
        ),
        _buildStatCard(
          icon: Icons.emoji_events,
          label: '完成率',
          value: '${(_completionRate * 100).toInt()}%',
          color: Colors.purple,
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection() {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '完成进度',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('已完成'),
                          Text('$_completedCount 项'),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: _totalCount == 0 ? 0 : _completedCount / _totalCount,
                          backgroundColor: Colors.green.withOpacity(0.2),
                          valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
                          minHeight: 8,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('未完成'),
                          Text('$_pendingCount 项'),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: _totalCount == 0 ? 0 : _pendingCount / _totalCount,
                          backgroundColor: Colors.orange.withOpacity(0.2),
                          valueColor: const AlwaysStoppedAnimation<Color>(Colors.orange),
                          minHeight: 8,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AppProfilePage extends StatefulWidget {
  final String appletId;

  const _AppProfilePage({required this.appletId});

  @override
  State<_AppProfilePage> createState() => _AppProfilePageState();
}

class _AppProfilePageState extends State<_AppProfilePage> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildAppInfo(),
          const SizedBox(height: 24),
          _buildMenuSection(
            title: '数据管理',
            items: [
              _ProfileMenuItem(
                icon: Icons.storage,
                title: '存储数据',
                subtitle: '本地持久化存储',
                onTap: () => _showStorageInfo(),
              ),
              _ProfileMenuItem(
                icon: Icons.delete_forever,
                title: '清除数据',
                subtitle: '清除所有待办数据',
                onTap: () => _confirmClearData(),
                color: Colors.red,
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildMenuSection(
            title: '关于',
            items: [
              const _ProfileMenuItem(
                icon: Icons.info_outline,
                title: '版本信息',
                subtitle: 'v1.0.0',
              ),
              _ProfileMenuItem(
                icon: Icons.code,
                title: '技术栈',
                subtitle: 'Flutter + MicroApp SDK',
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAppInfo() {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade400, Colors.purple.shade400],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(
            Icons.checklist,
            size: 40,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          '待办清单',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '高效管理你的每一件事',
          style: TextStyle(
            color: Colors.grey[500],
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildMenuSection({
    required String title,
    required List<_ProfileMenuItem> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Card(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              for (int i = 0; i < items.length; i++) ...[
                items[i],
                if (i < items.length - 1)
                  const Divider(height: 1, indent: 56),
              ],
            ],
          ),
        ),
      ],
    );
  }

  void _showStorageInfo() {
    final storage = StorageManager(widget.appletId);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('存储信息'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('存储类型: SharedPreferences'),
            SizedBox(height: 8),
            Text('数据范围: 小程序隔离'),
            SizedBox(height: 8),
            Text('容量限制: 约 10MB'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClearData() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('清除数据'),
        content: const Text('确定要清除所有待办数据吗？此操作不可恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('清除'),
          ),
        ],
      ),
    );

    if (result == true) {
      final storage = StorageManager(widget.appletId);
      await storage.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('数据已清除')),
        );
      }
    }
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Color? color;

  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color ?? Colors.grey[700]),
      title: Text(
        title,
        style: TextStyle(color: color),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            )
          : null,
      trailing: onTap != null ? const Icon(Icons.chevron_right, color: Colors.grey) : null,
      onTap: onTap,
    );
  }
}

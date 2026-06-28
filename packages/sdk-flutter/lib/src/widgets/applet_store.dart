/// 小程序商店Widget

import 'package:flutter/material.dart';
import '../core/microapp_sdk.dart';
import '../models/applet.dart';
import 'applet_container.dart';

class AppletStore extends StatefulWidget {
  const AppletStore({super.key});

  @override
  State<AppletStore> createState() => _AppletStoreState();
}

class _AppletStoreState extends State<AppletStore> {
  final TextEditingController _searchController = TextEditingController();
  final List<Category> _categories = [
    Category(id: '1', name: '工具', icon: '🔧', sortOrder: 1),
    Category(id: '2', name: '生活', icon: '🏠', sortOrder: 2),
    Category(id: '3', name: '购物', icon: '🛒', sortOrder: 3),
    Category(id: '4', name: '娱乐', icon: '🎮', sortOrder: 4),
    Category(id: '5', name: '教育', icon: '📚', sortOrder: 5),
    Category(id: '6', name: '出行', icon: '✈️', sortOrder: 6),
  ];

  final List<AppletInfo> _featuredApplets = [];
  final List<AppletInfo> _recentApplets = [];

  @override
  void initState() {
    super.initState();
    _loadApplets();
  }

  Future<void> _loadApplets() async {
    await Future.delayed(const Duration(milliseconds: 300));
    setState(() {
      _featuredApplets.addAll([
        AppletInfo(
          id: 'todo_app',
          name: '待办清单',
          version: '1.0.0',
          icon: 'https://picsum.photos/128/128?random=1',
          description: '高效管理你的待办事项',
          status: 'approved',
          category: '工具',
          downloads: 10000,
          rating: 4.8,
          developer: 'MicroApp Team',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        AppletInfo(
          id: 'weather_app',
          name: '天气预报',
          version: '1.2.0',
          icon: 'https://picsum.photos/128/128?random=2',
          description: '实时天气查询',
          status: 'approved',
          category: '生活',
          downloads: 50000,
          rating: 4.6,
          developer: 'Weather Studio',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        AppletInfo(
          id: 'calculator_app',
          name: '计算器',
          version: '1.1.0',
          icon: 'https://picsum.photos/128/128?random=3',
          description: '科学计算器和单位换算',
          status: 'approved',
          category: '工具',
          downloads: 8000,
          rating: 4.7,
          developer: 'Calc Pro',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        AppletInfo(
          id: 'notes_app',
          name: '便签笔记',
          version: '1.0.0',
          icon: 'https://picsum.photos/128/128?random=4',
          description: '快速记录灵感和想法',
          status: 'approved',
          category: '工具',
          downloads: 15000,
          rating: 4.5,
          developer: 'Note Labs',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      ]);

      _recentApplets.addAll([
        _featuredApplets[0],
        _featuredApplets[1],
      ]);
    });
  }

  void _openApplet(String appletId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MicroAppletContainer(
          appletId: appletId,
        ),
        fullscreenDialog: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('小程序商店'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(context: context, delegate: _AppletSearchDelegate(_featuredApplets, _openApplet));
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBanner(),
            const SizedBox(height: 24),
            _buildCategories(),
            const SizedBox(height: 24),
            _buildRecentUsed(),
            const SizedBox(height: 24),
            _buildFeaturedApplets(),
          ],
        ),
      ),
    );
  }

  Widget _buildBanner() {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.blue, Colors.purple],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '发现精彩小程序',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              '精选优质小程序，让你的App更强大',
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '分类',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 1.2,
          ),
          itemCount: _categories.length,
          itemBuilder: (context, index) {
            final category = _categories[index];
            return GestureDetector(
              onTap: () {},
              child: Column(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        category.icon,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    category.name,
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildRecentUsed() {
    if (_recentApplets.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '最近使用',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () {},
              child: const Text('查看全部'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _recentApplets.length,
            itemBuilder: (context, index) {
              final applet = _recentApplets[index];
              return GestureDetector(
                onTap: () => _openApplet(applet.id),
                child: Container(
                  width: 80,
                  margin: EdgeInsets.only(right: index < _recentApplets.length - 1 ? 12 : 0),
                  child: Column(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          image: DecorationImage(
                            image: NetworkImage(applet.icon),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        applet.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedApplets() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '热门推荐',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () {},
              child: const Text('查看全部'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _featuredApplets.length,
          itemBuilder: (context, index) {
            final applet = _featuredApplets[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                onTap: () => _openApplet(applet.id),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          image: DecorationImage(
                            image: NetworkImage(applet.icon),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              applet.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              applet.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.star, size: 14, color: Colors.amber),
                                const SizedBox(width: 4),
                                Text(
                                  applet.rating.toString(),
                                  style: const TextStyle(fontSize: 12),
                                ),
                                const SizedBox(width: 12),
                                Icon(Icons.download, size: 14, color: Colors.grey[600]),
                                const SizedBox(width: 4),
                                Text(
                                  '${(applet.downloads / 10000).toStringAsFixed(1)}万',
                                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () => _openApplet(applet.id),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                        child: const Text('打开'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _AppletSearchDelegate extends SearchDelegate {
  final List<AppletInfo> applets;
  final Function(String) onOpen;

  _AppletSearchDelegate(this.applets, this.onOpen);

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final results = applets.where((a) =>
      a.name.toLowerCase().contains(query.toLowerCase()) ||
      a.description.toLowerCase().contains(query.toLowerCase())
    ).toList();

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final applet = results[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundImage: NetworkImage(applet.icon),
          ),
          title: Text(applet.name),
          subtitle: Text(applet.description),
          onTap: () {
            onOpen(applet.id);
            close(context, null);
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.isEmpty) {
      return const Center(child: Text('搜索小程序'));
    }

    final suggestions = applets.where((a) =>
      a.name.toLowerCase().startsWith(query.toLowerCase())
    ).toList();

    return ListView.builder(
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        final applet = suggestions[index];
        return ListTile(
          leading: const Icon(Icons.search),
          title: Text(applet.name),
          onTap: () {
            query = applet.name;
            showResults(context);
          },
        );
      },
    );
  }
}

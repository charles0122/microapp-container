/**
 * AppletStore - 小程序商店组件
 */

import React, { useState, useEffect, useCallback } from 'react';
import {
  View,
  Text,
  TextInput,
  FlatList,
  TouchableOpacity,
  StyleSheet,
  Image,
  SafeAreaView,
  ActivityIndicator,
} from 'react-native';
import { 
  StoreProps, 
  StoreAppletItem, 
  AppletInfo,
} from './types/applet';
import { MicroAppSDK } from './MicroAppSDK';
import { logger } from './utils/logger';

const defaultCategories = [
  { id: 'all', name: '全部' },
  { id: 'tools', name: '工具' },
  { id: 'life', name: '生活' },
  { id: 'entertainment', name: '娱乐' },
  { id: 'education', name: '教育' },
  { id: 'shopping', name: '购物' },
];

const mockApplets: StoreAppletItem[] = [
  { id: 'todo_app', name: '待办清单', icon: '📝', description: '简单的待办事项管理', category: 'tools', version: '1.0.0', size: 1024 },
  { id: 'weather_app', name: '天气预报', icon: '🌤️', description: '实时天气查询', category: 'life', version: '1.2.0', size: 2048 },
  { id: 'calculator_app', name: '计算器', icon: '🧮', description: '多功能计算器', category: 'tools', version: '1.0.0', size: 512 },
  { id: 'news_app', name: '新闻资讯', icon: '📰', description: '最新新闻推送', category: 'entertainment', version: '2.0.0', size: 3072 },
  { id: 'music_app', name: '音乐播放器', icon: '🎵', description: '在线音乐播放', category: 'entertainment', version: '1.5.0', size: 4096 },
  { id: 'english_app', name: '英语学习', icon: '📚', description: '英语单词记忆', category: 'education', version: '1.1.0', size: 2560 },
  { id: 'shopping_app', name: '购物商城', icon: '🛒', description: '网上购物平台', category: 'shopping', version: '3.0.0', size: 5120 },
  { id: 'timer_app', name: '倒计时', icon: '⏱️', description: '计时器工具', category: 'tools', version: '1.0.0', size: 768 },
];

export const AppletStore: React.FC<StoreProps> = ({
  onAppletSelect,
  categories = defaultCategories.map(c => c.id),
  showSearch = true,
  showCategories = true,
  onSearch,
}) => {
  const [searchText, setSearchText] = useState('');
  const [selectedCategory, setSelectedCategory] = useState('all');
  const [applets, setApplets] = useState<StoreAppletItem[]>([]);
  const [loading, setLoading] = useState(false);
  const [selectedApplet, setSelectedApplet] = useState<StoreAppletItem | null>(null);

  const categoryList = defaultCategories.filter(c => categories.includes(c.id));

  useEffect(() => {
    loadApplets();
  }, [selectedCategory]);

  const loadApplets = async () => {
    setLoading(true);
    try {
      await new Promise(resolve => setTimeout(resolve, 500));
      
      let filteredApplets = mockApplets;
      
      if (selectedCategory !== 'all') {
        filteredApplets = mockApplets.filter(app => app.category === selectedCategory);
      }
      
      if (searchText.trim()) {
        const keyword = searchText.toLowerCase();
        filteredApplets = filteredApplets.filter(app => 
          app.name.toLowerCase().includes(keyword) ||
          app.description?.toLowerCase().includes(keyword)
        );
      }
      
      setApplets(filteredApplets);
    } catch (error) {
      logger.error('AppletStore: load applets error', error);
    } finally {
      setLoading(false);
    }
  };

  const handleSearch = useCallback((text: string) => {
    setSearchText(text);
    onSearch?.(text);
  }, [onSearch]);

  const handleSearchSubmit = useCallback(() => {
    loadApplets();
  }, [searchText, selectedCategory]);

  const handleCategorySelect = useCallback((categoryId: string) => {
    setSelectedCategory(categoryId);
  }, []);

  const handleAppletSelect = useCallback((applet: StoreAppletItem) => {
    setSelectedApplet(applet);
    
    const appletInfo: AppletInfo = {
      id: applet.id,
      name: applet.name,
      version: applet.version || '1.0.0',
      status: 'idle',
    };
    
    onAppletSelect?.(appletInfo);
    logger.info('AppletStore: selected', applet.id);
  }, [onAppletSelect]);

  const renderSearchBar = () => {
    if (!showSearch) return null;

    return (
      <View style={styles.searchContainer}>
        <TextInput
          style={styles.searchInput}
          value={searchText}
          onChangeText={handleSearch}
          onSubmitEditing={handleSearchSubmit}
          placeholder="搜索小程序..."
          placeholderTextColor="#999"
          returnKeyType="search"
        />
        <TouchableOpacity style={styles.searchButton} onPress={handleSearchSubmit}>
          <Text style={styles.searchButtonText}>搜索</Text>
        </TouchableOpacity>
      </View>
    );
  };

  const renderCategoryBar = () => {
    if (!showCategories) return null;

    return (
      <View style={styles.categoryContainer}>
        <FlatList
          horizontal
          data={categoryList}
          keyExtractor={item => item.id}
          showsHorizontalScrollIndicator={false}
          renderItem={({ item }) => (
            <TouchableOpacity
              style={[
                styles.categoryItem,
                selectedCategory === item.id && styles.categoryItemActive,
              ]}
              onPress={() => handleCategorySelect(item.id)}
            >
              <Text style={[
                styles.categoryText,
                selectedCategory === item.id && styles.categoryTextActive,
              ]}>
                {item.name}
              </Text>
            </TouchableOpacity>
          )}
        />
      </View>
    );
  };

  const renderAppletItem = ({ item }: { item: StoreAppletItem }) => (
    <TouchableOpacity 
      style={styles.appletItem}
      onPress={() => handleAppletSelect(item)}
      activeOpacity={0.7}
    >
      <View style={styles.appletIcon}>
        <Text style={styles.appletIconText}>{item.icon || '📦'}</Text>
      </View>
      <View style={styles.appletInfo}>
        <Text style={styles.appletName} numberOfLines={1}>{item.name}</Text>
        <Text style={styles.appletDescription} numberOfLines={2}>
          {item.description || '暂无描述'}
        </Text>
        <View style={styles.appletMeta}>
          <Text style={styles.appletVersion}>v{item.version || '1.0.0'}</Text>
          {item.size && (
            <Text style={styles.appletSize}>
              {(item.size / 1024).toFixed(1)} MB
            </Text>
          )}
        </View>
      </View>
    </TouchableOpacity>
  );

  const renderEmpty = () => (
    <View style={styles.emptyContainer}>
      <Text style={styles.emptyIcon}>🔍</Text>
      <Text style={styles.emptyText}>未找到相关小程序</Text>
      <Text style={styles.emptySubtext}>试试其他关键词或分类</Text>
    </View>
  );

  const renderContent = () => {
    if (loading) {
      return (
        <View style={styles.loadingContainer}>
          <ActivityIndicator size="large" color="#1890ff" />
          <Text style={styles.loadingText}>加载中...</Text>
        </View>
      );
    }

    return (
      <FlatList
        data={applets}
        keyExtractor={item => item.id}
        renderItem={renderAppletItem}
        contentContainerStyle={styles.listContent}
        ListEmptyComponent={renderEmpty}
        showsVerticalScrollIndicator={false}
      />
    );
  };

  return (
    <SafeAreaView style={styles.container}>
      <View style={styles.header}>
        <Text style={styles.headerTitle}>小程序商店</Text>
        <Text style={styles.headerSubtitle}>
          发现更多精彩小程序
        </Text>
      </View>
      
      {renderSearchBar()}
      {renderCategoryBar()}
      {renderContent()}
    </SafeAreaView>
  );
};

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#f5f5f5',
  },
  header: {
    padding: 16,
    backgroundColor: '#fff',
    borderBottomWidth: StyleSheet.hairlineWidth,
    borderBottomColor: '#e5e5e5',
  },
  headerTitle: {
    fontSize: 22,
    fontWeight: '700',
    color: '#333',
  },
  headerSubtitle: {
    fontSize: 13,
    color: '#999',
    marginTop: 4,
  },
  searchContainer: {
    flexDirection: 'row',
    padding: 12,
    backgroundColor: '#fff',
  },
  searchInput: {
    flex: 1,
    height: 36,
    backgroundColor: '#f5f5f5',
    borderRadius: 4,
    paddingHorizontal: 12,
    fontSize: 14,
    color: '#333',
  },
  searchButton: {
    marginLeft: 8,
    paddingHorizontal: 16,
    height: 36,
    backgroundColor: '#1890ff',
    borderRadius: 4,
    justifyContent: 'center',
    alignItems: 'center',
  },
  searchButtonText: {
    color: '#fff',
    fontSize: 14,
    fontWeight: '500',
  },
  categoryContainer: {
    backgroundColor: '#fff',
    paddingVertical: 8,
    borderBottomWidth: StyleSheet.hairlineWidth,
    borderBottomColor: '#e5e5e5',
  },
  categoryItem: {
    paddingHorizontal: 16,
    paddingVertical: 8,
    marginHorizontal: 4,
    borderRadius: 16,
    backgroundColor: '#f5f5f5',
  },
  categoryItemActive: {
    backgroundColor: '#1890ff',
  },
  categoryText: {
    fontSize: 13,
    color: '#666',
  },
  categoryTextActive: {
    color: '#fff',
    fontWeight: '500',
  },
  listContent: {
    padding: 12,
  },
  appletItem: {
    flexDirection: 'row',
    backgroundColor: '#fff',
    borderRadius: 8,
    padding: 12,
    marginBottom: 10,
  },
  appletIcon: {
    width: 56,
    height: 56,
    borderRadius: 12,
    backgroundColor: '#f5f5f5',
    justifyContent: 'center',
    alignItems: 'center',
    marginRight: 12,
  },
  appletIconText: {
    fontSize: 28,
  },
  appletInfo: {
    flex: 1,
  },
  appletName: {
    fontSize: 16,
    fontWeight: '600',
    color: '#333',
    marginBottom: 4,
  },
  appletDescription: {
    fontSize: 13,
    color: '#666',
    lineHeight: 18,
    marginBottom: 6,
  },
  appletMeta: {
    flexDirection: 'row',
    alignItems: 'center',
  },
  appletVersion: {
    fontSize: 11,
    color: '#999',
    backgroundColor: '#f5f5f5',
    paddingHorizontal: 6,
    paddingVertical: 2,
    borderRadius: 2,
    marginRight: 8,
  },
  appletSize: {
    fontSize: 11,
    color: '#999',
  },
  loadingContainer: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
  },
  loadingText: {
    marginTop: 12,
    fontSize: 14,
    color: '#666',
  },
  emptyContainer: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
    paddingVertical: 60,
  },
  emptyIcon: {
    fontSize: 48,
    marginBottom: 16,
  },
  emptyText: {
    fontSize: 16,
    fontWeight: '500',
    color: '#333',
    marginBottom: 4,
  },
  emptySubtext: {
    fontSize: 13,
    color: '#999',
  },
});

export default AppletStore;

/**
 * TodoApplet - 待办清单小程序
 */

import React, { useState, useEffect, useCallback } from 'react';
import {
  View,
  Text,
  TextInput,
  TouchableOpacity,
  FlatList,
  StyleSheet,
  SafeAreaView,
  Alert,
} from 'react-native';
import { useStorage } from '../../src';

interface TodoItem {
  id: string;
  title: string;
  completed: boolean;
  createdAt: number;
}

function TodoApplet(): React.JSX.Element {
  const [todos, setTodos] = useState<TodoItem[]>([]);
  const [inputText, setInputText] = useState('');
  const [showCompleted, setShowCompleted] = useState(true);
  
  const storage = useStorage('todo_app');

  useEffect(() => {
    loadTodos();
  }, []);

  const loadTodos = async () => {
    try {
      const stored = await storage.getItem('todos');
      if (stored) {
        setTodos(JSON.parse(stored));
      }
    } catch (error) {
      console.error('Failed to load todos:', error);
    }
  };

  const saveTodos = async (newTodos: TodoItem[]) => {
    try {
      await storage.setItem('todos', JSON.stringify(newTodos));
    } catch (error) {
      console.error('Failed to save todos:', error);
    }
  };

  const addTodo = useCallback(() => {
    if (!inputText.trim()) {
      Alert.alert('提示', '请输入待办事项');
      return;
    }
    
    const newTodo: TodoItem = {
      id: Date.now().toString(),
      title: inputText.trim(),
      completed: false,
      createdAt: Date.now(),
    };
    
    const newTodos = [newTodo, ...todos];
    setTodos(newTodos);
    saveTodos(newTodos);
    setInputText('');
  }, [inputText, todos]);

  const toggleTodo = useCallback((id: string) => {
    const newTodos = todos.map(todo =>
      todo.id === id ? { ...todo, completed: !todo.completed } : todo
    );
    setTodos(newTodos);
    saveTodos(newTodos);
  }, [todos]);

  const deleteTodo = useCallback((id: string) => {
    Alert.alert(
      '删除确认',
      '确定要删除这条待办吗？',
      [
        { text: '取消', style: 'cancel' },
        {
          text: '删除',
          style: 'destructive',
          onPress: () => {
            const newTodos = todos.filter(todo => todo.id !== id);
            setTodos(newTodos);
            saveTodos(newTodos);
          },
        },
      ]
    );
  }, [todos]);

  const clearCompleted = useCallback(() => {
    const completedTodos = todos.filter(t => t.completed);
    if (completedTodos.length === 0) {
      Alert.alert('提示', '没有已完成的待办');
      return;
    }

    Alert.alert(
      '清空确认',
      `确定要清空 ${completedTodos.length} 条已完成的待办吗？`,
      [
        { text: '取消', style: 'cancel' },
        {
          text: '清空',
          style: 'destructive',
          onPress: () => {
            const newTodos = todos.filter(todo => !todo.completed);
            setTodos(newTodos);
            saveTodos(newTodos);
          },
        },
      ]
    );
  }, [todos]);

  const filteredTodos = showCompleted ? todos : todos.filter(t => !t.completed);
  const completedCount = todos.filter(t => t.completed).length;
  const uncompletedCount = todos.length - completedCount;
  const completionRate = todos.length > 0 ? (completedCount / todos.length * 100).toFixed(0) : 0;

  const renderTodoItem = ({ item }: { item: TodoItem }) => (
    <View style={styles.todoItem}>
      <TouchableOpacity
        style={styles.todoCheckbox}
        onPress={() => toggleTodo(item.id)}
        activeOpacity={0.7}
      >
        <Text style={styles.checkboxIcon}>
          {item.completed ? '✅' : '⬜'}
        </Text>
      </TouchableOpacity>
      
      <TouchableOpacity
        style={styles.todoContent}
        onPress={() => toggleTodo(item.id)}
        activeOpacity={0.7}
      >
        <Text style={[
          styles.todoTitle,
          item.completed && styles.todoTitleCompleted
        ]}>
          {item.title}
        </Text>
        <Text style={styles.todoDate}>
          {new Date(item.createdAt).toLocaleDateString('zh-CN', {
            month: 'short',
            day: 'numeric',
            hour: '2-digit',
            minute: '2-digit',
          })}
        </Text>
      </TouchableOpacity>

      <TouchableOpacity
        style={styles.deleteButton}
        onPress={() => deleteTodo(item.id)}
        activeOpacity={0.7}
      >
        <Text style={styles.deleteIcon}>🗑️</Text>
      </TouchableOpacity>
    </View>
  );

  const renderEmpty = () => (
    <View style={styles.emptyContainer}>
      <Text style={styles.emptyIcon}>📝</Text>
      <Text style={styles.emptyText}>
        {showCompleted ? '暂无待办事项' : '所有待办都已完成！'}
      </Text>
      <Text style={styles.emptySubtext}>
        {showCompleted ? '添加一个开始吧' : '太棒了，继续保持！'}
      </Text>
    </View>
  );

  const renderHeader = () => (
    <View style={styles.header}>
      {/* 统计卡片 */}
      <View style={styles.statsCard}>
        <View style={styles.statItem}>
          <Text style={styles.statValue}>{todos.length}</Text>
          <Text style={styles.statLabel}>总计</Text>
        </View>
        <View style={styles.statDivider} />
        <View style={styles.statItem}>
          <Text style={[styles.statValue, { color: '#52c41a' }]}>{uncompletedCount}</Text>
          <Text style={styles.statLabel}>待完成</Text>
        </View>
        <View style={styles.statDivider} />
        <View style={styles.statItem}>
          <Text style={[styles.statValue, { color: '#1890ff' }]}>{completedCount}</Text>
          <Text style={styles.statLabel}>已完成</Text>
        </View>
        <View style={styles.statDivider} />
        <View style={styles.statItem}>
          <Text style={[styles.statValue, { color: '#faad14' }]}>{completionRate}%</Text>
          <Text style={styles.statLabel}>完成率</Text>
        </View>
      </View>

      {/* 进度条 */}
      <View style={styles.progressContainer}>
        <View style={styles.progressBar}>
          <View style={[styles.progressFill, { width: `${completionRate}%` }]} />
        </View>
      </View>
    </View>
  );

  const renderFooter = () => (
    <View style={styles.footer}>
      <TouchableOpacity
        style={styles.clearButton}
        onPress={clearCompleted}
        activeOpacity={0.7}
      >
        <Text style={styles.clearButtonText}>清空已完成</Text>
      </TouchableOpacity>
    </View>
  );

  return (
    <SafeAreaView style={styles.container}>
      {/* 标题栏 */}
      <View style={styles.titleBar}>
        <Text style={styles.title}>待办清单</Text>
      </View>

      {/* 输入框 */}
      <View style={styles.inputContainer}>
        <TextInput
          style={styles.input}
          value={inputText}
          onChangeText={setInputText}
          placeholder="添加新待办..."
          placeholderTextColor="#999"
          onSubmitEditing={addTodo}
          returnKeyType="done"
        />
        <TouchableOpacity
          style={styles.addButton}
          onPress={addTodo}
          activeOpacity={0.7}
        >
          <Text style={styles.addButtonText}>添加</Text>
        </TouchableOpacity>
      </View>

      {/* 筛选 */}
      <View style={styles.filterContainer}>
        <TouchableOpacity
          style={[styles.filterButton, showCompleted && styles.filterButtonActive]}
          onPress={() => setShowCompleted(!showCompleted)}
          activeOpacity={0.7}
        >
          <Text style={[styles.filterText, showCompleted && styles.filterTextActive]}>
            {showCompleted ? '📋 显示全部' : '👁️ 显示待办'}
          </Text>
        </TouchableOpacity>
      </View>

      {/* 列表 */}
      <FlatList
        data={filteredTodos}
        keyExtractor={item => item.id}
        renderItem={renderTodoItem}
        ListHeaderComponent={renderHeader}
        ListFooterComponent={todos.length > 0 ? renderFooter : null}
        ListEmptyComponent={renderEmpty}
        contentContainerStyle={styles.listContent}
        showsVerticalScrollIndicator={false}
      />
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#f5f5f5',
  },
  titleBar: {
    paddingHorizontal: 16,
    paddingVertical: 12,
    backgroundColor: '#fff',
    borderBottomWidth: StyleSheet.hairlineWidth,
    borderBottomColor: '#e5e5e5',
  },
  title: {
    fontSize: 18,
    fontWeight: '700',
    color: '#333',
    textAlign: 'center',
  },
  inputContainer: {
    flexDirection: 'row',
    padding: 16,
    backgroundColor: '#fff',
  },
  input: {
    flex: 1,
    height: 44,
    backgroundColor: '#f5f5f5',
    borderRadius: 8,
    paddingHorizontal: 16,
    fontSize: 15,
    color: '#333',
  },
  addButton: {
    marginLeft: 12,
    paddingHorizontal: 20,
    height: 44,
    backgroundColor: '#1890ff',
    borderRadius: 8,
    justifyContent: 'center',
    alignItems: 'center',
  },
  addButtonText: {
    color: '#fff',
    fontSize: 15,
    fontWeight: '600',
  },
  filterContainer: {
    paddingHorizontal: 16,
    paddingBottom: 12,
    backgroundColor: '#fff',
  },
  filterButton: {
    alignSelf: 'flex-start',
    paddingHorizontal: 12,
    paddingVertical: 6,
    backgroundColor: '#f5f5f5',
    borderRadius: 4,
  },
  filterButtonActive: {
    backgroundColor: '#e6f7ff',
  },
  filterText: {
    fontSize: 13,
    color: '#666',
  },
  filterTextActive: {
    color: '#1890ff',
  },
  listContent: {
    paddingBottom: 20,
  },
  header: {
    padding: 16,
  },
  statsCard: {
    flexDirection: 'row',
    backgroundColor: '#fff',
    borderRadius: 12,
    padding: 16,
    marginBottom: 12,
  },
  statItem: {
    flex: 1,
    alignItems: 'center',
  },
  statValue: {
    fontSize: 22,
    fontWeight: '700',
    color: '#333',
    marginBottom: 4,
  },
  statLabel: {
    fontSize: 12,
    color: '#999',
  },
  statDivider: {
    width: 1,
    backgroundColor: '#f0f0f0',
  },
  progressContainer: {
    backgroundColor: '#fff',
    borderRadius: 12,
    padding: 12,
  },
  progressBar: {
    height: 8,
    backgroundColor: '#f0f0f0',
    borderRadius: 4,
    overflow: 'hidden',
  },
  progressFill: {
    height: '100%',
    backgroundColor: '#1890ff',
    borderRadius: 4,
  },
  todoItem: {
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: '#fff',
    marginHorizontal: 16,
    marginBottom: 8,
    padding: 12,
    borderRadius: 8,
  },
  todoCheckbox: {
    marginRight: 12,
  },
  checkboxIcon: {
    fontSize: 22,
  },
  todoContent: {
    flex: 1,
  },
  todoTitle: {
    fontSize: 15,
    color: '#333',
    marginBottom: 4,
  },
  todoTitleCompleted: {
    textDecorationLine: 'line-through',
    color: '#999',
  },
  todoDate: {
    fontSize: 12,
    color: '#999',
  },
  deleteButton: {
    padding: 8,
  },
  deleteIcon: {
    fontSize: 18,
  },
  emptyContainer: {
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
  footer: {
    padding: 16,
    alignItems: 'center',
  },
  clearButton: {
    paddingHorizontal: 20,
    paddingVertical: 10,
    backgroundColor: '#fff',
    borderRadius: 8,
    borderWidth: 1,
    borderColor: '#ff4d4f',
  },
  clearButtonText: {
    fontSize: 14,
    color: '#ff4d4f',
  },
});

export default TodoApplet;

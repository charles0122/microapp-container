// pages/index/index.js

// 获取应用实例
const app = getApp();

// 页面数据
Page({
  data: {
    // 输入框的值
    inputValue: '',
    // 待办事项列表
    todos: [],
    // 待办事项 ID 计数器
    nextId: 1,
  },

  // 页面加载时触发
  onLoad: function() {
    // 从本地存储加载数据
    this.loadTodos();
    console.log('Todo 页面已加载');
  },

  // 页面显示时触发
  onShow: function() {
    console.log('Todo 页面已显示');
  },

  // 页面初次渲染完成时触发
  onReady: function() {
    console.log('Todo 页面已就绪');
  },

  // 输入框内容变化时触发
  onInputChange: function(e) {
    this.setData({
      inputValue: e.detail.value,
    });
  },

  // 添加待办事项
  onAddTodo: function() {
    const text = this.data.inputValue.trim();
    if (!text) {
      wx.showToast({
        title: '请输入待办事项',
        icon: 'none',
      });
      return;
    }

    const newTodo = {
      id: this.data.nextId,
      text: text,
      completed: false,
      priority: 'normal',
      createdAt: Date.now(),
    };

    const todos = [newTodo, ...this.data.todos];

    this.setData({
      todos: todos,
      inputValue: '',
      nextId: this.data.nextId + 1,
    });

    // 保存到本地存储
    this.saveTodos();

    wx.showToast({
      title: '添加成功',
      icon: 'success',
    });
  },

  // 切换完成状态
  onToggleComplete: function(e) {
    const id = e.currentTarget.dataset.id;
    const todos = this.data.todos.map(todo => {
      if (todo.id === id) {
        return {
          ...todo,
          completed: !todo.completed,
        };
      }
      return todo;
    });

    this.setData({
      todos: todos,
    });

    // 保存到本地存储
    this.saveTodos();
  },

  // 删除待办事项
  onDeleteTodo: function(e) {
    const id = e.currentTarget.dataset.id;

    wx.showModal({
      title: '确认删除',
      content: '确定要删除这条待办事项吗？',
      success: (res) => {
        if (res.confirm) {
          const todos = this.data.todos.filter(todo => todo.id !== id);

          this.setData({
            todos: todos,
          });

          // 保存到本地存储
          this.saveTodos();

          wx.showToast({
            title: '删除成功',
            icon: 'success',
          });
        }
      },
    });
  },

  // 从本地存储加载数据
  loadTodos: function() {
    const todos = wx.getStorageSync('todos') || [];
    const nextId = wx.getStorageSync('nextId') || 1;

    this.setData({
      todos: todos,
      nextId: nextId,
    });
  },

  // 保存数据到本地存储
  saveTodos: function() {
    wx.setStorageSync('todos', this.data.todos);
    wx.setStorageSync('nextId', this.data.nextId);
  },
});

Page({
  data: {
    todos: [],
    inputValue: '',
    filter: 'all'
  },

  onLoad() {
    const savedTodos = wx.getStorageSync('todos');
    if (savedTodos) {
      this.setData({ todos: savedTodos });
    }
  },

  onInputChange(e: any) {
    this.setData({
      inputValue: e.detail.value
    });
  },

  addTodo() {
    const { inputValue, todos } = this.data;
    if (!inputValue.trim()) return;

    const newTodo = {
      id: Date.now(),
      text: inputValue.trim(),
      completed: false,
      createdAt: new Date().toISOString()
    };

    const newTodos = [newTodo, ...todos];
    this.setData({
      todos: newTodos,
      inputValue: ''
    });

    wx.setStorageSync('todos', newTodos);
  },

  toggleTodo(e: any) {
    const { id } = e.currentTarget.dataset;
    const todos = this.data.todos.map((todo: any) => {
      if (todo.id === id) {
        return { ...todo, completed: !todo.completed };
      }
      return todo;
    });

    this.setData({ todos });
    wx.setStorageSync('todos', todos);
  },

  deleteTodo(e: any) {
    const { id } = e.currentTarget.dataset;
    const todos = this.data.todos.filter((todo: any) => todo.id !== id);

    this.setData({ todos });
    wx.setStorageSync('todos', todos);
  },

  setFilter(e: any) {
    const { filter } = e.currentTarget.dataset;
    this.setData({ filter });
  },

  clearCompleted() {
    const todos = this.data.todos.filter((todo: any) => !todo.completed);
    this.setData({ todos });
    wx.setStorageSync('todos', todos);
  },

  get filteredTodos() {
    const { todos, filter } = this.data;
    if (filter === 'active') {
      return todos.filter((t: any) => !t.completed);
    } else if (filter === 'completed') {
      return todos.filter((t: any) => t.completed);
    }
    return todos;
  },

  get remainingCount() {
    return this.data.todos.filter((t: any) => !t.completed).length;
  },

  get completedCount() {
    return this.data.todos.filter((t: any) => t.completed).length;
  }
});

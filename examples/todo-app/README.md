# Todo 小程序包

这是一个完整的 Todo 待办清单小程序，使用 WXML + WXSS + JavaScript 实现，可以在所有支持 MicroApp 运行时的平台上运行。

## 文件结构

```
todo-app/
├── app.js              # 应用入口
├── app.json           # 应用配置
├── app.wxss          # 全局样式
├── pages/
│   └── index/
│       ├── index.js    # 页面逻辑
│       ├── index.wxml  # 页面结构
│       ├── index.wxss  # 页面样式
│       └── index.json   # 页面配置
└── static/
    └── icon.png       # 静态资源
```

## app.json - 应用配置

```json
{
  "pages": [
    "pages/index/index"
  ],
  "window": {
    "navigationBarTitleText": "待办清单",
    "navigationBarBackgroundColor": "#ffffff",
    "navigationBarTextStyle": "black",
    "backgroundColor": "#f8f8f8"
  }
}
```

## app.js - 应用入口

```javascript
// app.js
App({
  onLaunch(options) {
    console.log('Todo App launched');
    // 初始化应用
  },
  
  onShow(options) {
    console.log('Todo App shown');
  },
  
  onHide() {
    console.log('Todo App hidden');
  },
  
  globalData: {
    userInfo: null
  }
});
```

## pages/index/index.wxml - 页面结构

```xml
<view class="container">
  <!-- 统计卡片 -->
  <view class="stats-card">
    <view class="stats-info">
      <text class="stats-title">完成进度</text>
      <text class="stats-value">{{completedCount}} / {{totalCount}}</text>
    </view>
    <view class="stats-progress">
      <view class="progress-ring">
        <view class="progress-circle" style="transform: rotate({{progressAngle}}deg)"></view>
        <text class="progress-text">{{progressRate}}%</text>
      </view>
    </view>
  </view>

  <!-- 输入区域 -->
  <view class="input-section">
    <input 
      class="input"
      value="{{inputValue}}"
      placeholder="添加新的待办事项..."
      bindinput="onInput"
      bindconfirm="onAdd"
    />
    <button class="add-btn" bindtap="onAdd">添加</button>
  </view>

  <!-- 筛选栏 -->
  <view class="filter-bar">
    <text class="filter-title">全部 ({{filteredTodos.length}})</text>
    <view class="filter-actions">
      <text class="filter-btn" bindtap="onToggleFilter">
        {{showCompleted ? '隐藏已完成' : '显示已完成'}}
      </text>
      <text class="filter-btn clear-btn" bindtap="onClearCompleted" wx:if="{{completedCount > 0}}">
        清除已完成
      </text>
    </view>
  </view>

  <!-- 待办列表 -->
  <scroll-view class="todo-list" scroll-y="true">
    <block wx:for="{{filteredTodos}}" wx:key="id">
      <view 
        class="todo-item {{item.completed ? 'completed' : ''}}"
        data-id="{{item.id}}"
        bindtap="onToggle"
      >
        <view class="todo-checkbox">
          <view class="checkbox {{item.completed ? 'checked' : ''}}">
            <text wx:if="{{item.completed}}" class="check-icon">✓</text>
          </view>
        </view>
        <view class="todo-content">
          <text class="todo-title">{{item.title}}</text>
          <text class="todo-time">{{item.createdAt}}</text>
        </view>
        <view class="todo-actions">
          <text class="delete-btn" data-id="{{item.id}}" catchtap="onDelete">🗑️</text>
        </view>
      </view>
    </block>

    <!-- 空状态 -->
    <view class="empty-state" wx:if="{{filteredTodos.length === 0}}">
      <text class="empty-icon">📝</text>
      <text class="empty-text">{{showCompleted ? '暂无待办事项' : '没有未完成的任务'}}</text>
      <text class="empty-hint">点击上方添加按钮创建新任务</text>
    </view>
  </scroll-view>
</view>
```

## pages/index/index.wxss - 页面样式

```css
/* 全局样式 */
page {
  background-color: #f8f8f8;
  font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
}

/* 容器 */
.container {
  min-height: 100vh;
  padding: 20rpx;
}

/* 统计卡片 */
.stats-card {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  border-radius: 24rpx;
  padding: 32rpx;
  margin-bottom: 24rpx;
  display: flex;
  justify-content: space-between;
  align-items: center;
  box-shadow: 0 8rpx 24rpx rgba(102, 126, 234, 0.3);
}

.stats-info {
  display: flex;
  flex-direction: column;
}

.stats-title {
  color: rgba(255, 255, 255, 0.8);
  font-size: 24rpx;
  margin-bottom: 8rpx;
}

.stats-value {
  color: #ffffff;
  font-size: 40rpx;
  font-weight: bold;
}

.stats-progress {
  width: 120rpx;
  height: 120rpx;
  display: flex;
  align-items: center;
  justify-content: center;
}

.progress-ring {
  width: 120rpx;
  height: 120rpx;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.2);
  display: flex;
  align-items: center;
  justify-content: center;
  position: relative;
}

.progress-circle {
  position: absolute;
  width: 100rpx;
  height: 100rpx;
  border-radius: 50%;
  border: 8rpx solid transparent;
  border-top-color: #ffffff;
  transform: rotate(0deg);
}

.progress-text {
  color: #ffffff;
  font-size: 28rpx;
  font-weight: bold;
  z-index: 1;
}

/* 输入区域 */
.input-section {
  display: flex;
  background-color: #ffffff;
  border-radius: 16rpx;
  padding: 16rpx;
  margin-bottom: 24rpx;
  box-shadow: 0 2rpx 12rpx rgba(0, 0, 0, 0.05);
}

.input {
  flex: 1;
  height: 80rpx;
  padding: 0 20rpx;
  font-size: 28rpx;
  background-color: #f5f5f5;
  border-radius: 8rpx;
}

.add-btn {
  width: 140rpx;
  height: 80rpx;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: #ffffff;
  border-radius: 8rpx;
  font-size: 28rpx;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-left: 16rpx;
}

/* 筛选栏 */
.filter-bar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 16rpx 0;
  margin-bottom: 16rpx;
}

.filter-title {
  font-size: 28rpx;
  font-weight: 600;
  color: #333;
}

.filter-actions {
  display: flex;
}

.filter-btn {
  font-size: 24rpx;
  color: #667eea;
  padding: 8rpx 16rpx;
}

.filter-btn.clear-btn {
  color: #ff4d4f;
  margin-left: 16rpx;
}

/* 待办列表 */
.todo-list {
  height: calc(100vh - 400rpx);
}

.todo-item {
  background-color: #ffffff;
  border-radius: 16rpx;
  padding: 24rpx;
  margin-bottom: 16rpx;
  display: flex;
  align-items: center;
  box-shadow: 0 2rpx 12rpx rgba(0, 0, 0, 0.05);
  transition: all 0.3s ease;
}

.todo-item.completed {
  opacity: 0.6;
}

.todo-item.completed .todo-title {
  text-decoration: line-through;
  color: #999;
}

/* 复选框 */
.todo-checkbox {
  margin-right: 20rpx;
}

.checkbox {
  width: 44rpx;
  height: 44rpx;
  border: 2px solid #ddd;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: all 0.2s ease;
}

.checkbox.checked {
  background-color: #667eea;
  border-color: #667eea;
}

.check-icon {
  color: #ffffff;
  font-size: 24rpx;
  font-weight: bold;
}

/* 待办内容 */
.todo-content {
  flex: 1;
}

.todo-title {
  font-size: 28rpx;
  color: #333;
  margin-bottom: 8rpx;
}

.todo-time {
  font-size: 22rpx;
  color: #999;
}

/* 删除按钮 */
.todo-actions {
  padding: 8rpx;
}

.delete-btn {
  font-size: 32rpx;
  opacity: 0.6;
  transition: opacity 0.2s;
}

.delete-btn:hover {
  opacity: 1;
}

/* 空状态 */
.empty-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 120rpx 0;
}

.empty-icon {
  font-size: 96rpx;
  margin-bottom: 24rpx;
}

.empty-text {
  font-size: 28rpx;
  color: #666;
  margin-bottom: 12rpx;
}

.empty-hint {
  font-size: 24rpx;
  color: #999;
}
```

## pages/index/index.js - 页面逻辑

```javascript
// pages/index/index.js
const app = getApp();

Page({
  data: {
    todos: [],
    inputValue: '',
    showCompleted: true,
  },

  onLoad(options) {
    console.log('Page loaded');
    this.loadTodos();
  },

  onShow() {
    console.log('Page shown');
  },

  // 加载待办事项
  loadTodos() {
    wx.getStorage({
      key: 'todos',
      success: (res) => {
        const todos = res.data || [];
        this.setData({ todos });
        this.updateStats();
      },
      fail: () => {
        // 默认数据
        const defaultTodos = [
          {
            id: '1',
            title: '学习 Flutter 开发',
            completed: true,
            createdAt: '今天 10:00'
          },
          {
            id: '2',
            title: '集成小程序 SDK',
            completed: false,
            createdAt: '今天 11:30'
          },
          {
            id: '3',
            title: '测试 Todo 小程序功能',
            completed: false,
            createdAt: '今天 14:00'
          }
        ];
        this.setData({ todos: defaultTodos });
        this.updateStats();
      }
    });
  },

  // 保存待办事项
  saveTodos() {
    wx.setStorage({
      key: 'todos',
      data: this.data.todos
    });
  },

  // 输入处理
  onInput(e) {
    this.setData({
      inputValue: e.detail.value
    });
  },

  // 添加待办
  onAdd() {
    const { todos, inputValue } = this.data;
    
    if (!inputValue.trim()) {
      wx.showToast({
        title: '请输入待办事项',
        icon: 'none'
      });
      return;
    }

    const newTodo = {
      id: Date.now().toString(),
      title: inputValue.trim(),
      completed: false,
      createdAt: this.formatTime(new Date())
    };

    todos.unshift(newTodo);
    
    this.setData({
      todos,
      inputValue: ''
    });

    this.saveTodos();
    this.updateStats();

    wx.showToast({
      title: '添加成功',
      icon: 'success'
    });
  },

  // 切换完成状态
  onToggle(e) {
    const id = e.currentTarget.dataset.id;
    const todos = this.data.todos.map(todo => {
      if (todo.id === id) {
        return {
          ...todo,
          completed: !todo.completed
        };
      }
      return todo;
    });

    this.setData({ todos });
    this.saveTodos();
    this.updateStats();
  },

  // 删除待办
  onDelete(e) {
    const id = e.currentTarget.dataset.id;
    
    wx.showModal({
      title: '确认删除',
      content: '确定要删除这个待办事项吗？',
      success: (res) => {
        if (res.confirm) {
          const todos = this.data.todos.filter(todo => todo.id !== id);
          this.setData({ todos });
          this.saveTodos();
          this.updateStats();

          wx.showToast({
            title: '已删除',
            icon: 'success'
          });
        }
      }
    });
  },

  // 切换筛选
  onToggleFilter() {
    this.setData({
      showCompleted: !this.data.showCompleted
    });
  },

  // 清除已完成
  onClearCompleted() {
    wx.showModal({
      title: '确认清除',
      content: '确定要清除所有已完成的待办事项吗？',
      success: (res) => {
        if (res.confirm) {
          const todos = this.data.todos.filter(todo => !todo.completed);
          this.setData({ todos });
          this.saveTodos();
          this.updateStats();

          wx.showToast({
            title: '已清除',
            icon: 'success'
          });
        }
      }
    });
  },

  // 更新统计
  updateStats() {
    const todos = this.data.todos;
    const totalCount = todos.length;
    const completedCount = todos.filter(t => t.completed).length;
    const progressRate = totalCount > 0 ? Math.round((completedCount / totalCount) * 100) : 0;
    const progressAngle = progressRate * 3.6; // 360度 / 100

    this.setData({
      totalCount,
      completedCount,
      progressRate,
      progressAngle
    });
  },

  // 格式化时间
  formatTime(date) {
    const now = new Date();
    const diff = now - date;
    
    if (diff < 60000) {
      return '刚刚';
    } else if (diff < 3600000) {
      return Math.floor(diff / 60000) + '分钟前';
    } else if (diff < 86400000) {
      const hours = date.getHours().toString().padStart(2, '0');
      const minutes = date.getMinutes().toString().padStart(2, '0');
      return `今天 ${hours}:${minutes}`;
    } else {
      const month = (date.getMonth() + 1).toString().padStart(2, '0');
      const day = date.getDate().toString().padStart(2, '0');
      return `${month}月${day}日`;
    }
  },

  // 计算属性
  computed: {
    filteredTodos() {
      if (this.data.showCompleted) {
        return this.data.todos;
      }
      return this.data.todos.filter(todo => !todo.completed);
    }
  }
});
```

## pages/index/index.json - 页面配置

```json
{
  "navigationBarTitleText": "待办清单",
  "navigationBarBackgroundColor": "#ffffff",
  "enablePullDownRefresh": false
}
```

## 使用说明

### 在 MicroApp Runtime 中运行

1. 将整个 `todo-app` 目录放入小程序的包目录
2. 在管理后台发布小程序包
3. 用户即可在应用中看到并使用 Todo 小程序

### 效果预览

**首页**
- 渐变背景的统计卡片，显示完成进度
- 输入框和添加按钮
- 待办事项列表（可勾选完成、删除）
- 空状态提示

**功能**
- ✅ 添加待办事项
- ✅ 标记完成/未完成
- ✅ 删除待办事项
- ✅ 隐藏/显示已完成
- ✅ 清除已完成任务
- ✅ 完成进度统计
- ✅ 数据本地持久化

**样式**
- 现代渐变色设计
- 圆角卡片布局
- 平滑动画过渡
- 响应式适配

### 技术要点

1. **WXML**: 使用条件渲染（wx:if）、列表渲染（wx:for）、事件绑定（bindtap）
2. **WXSS**: Flexbox 布局、rpx 响应式单位、渐变背景
3. **JavaScript**: 模块化 Page 结构、本地存储 API、数据状态管理

### 扩展建议

1. **添加优先级支持**
   - 在 data 中添加 `priority` 字段
   - WXML 中添加优先级图标显示
   - WXSS 中添加优先级颜色

2. **添加分类标签**
   - 使用 checkbox-group 组件
   - 支持多标签分类

3. **添加数据同步**
   - 调用后端 API 同步数据
   - 支持离线使用

4. **添加提醒功能**
   - 使用 `wx.setClipboardData` 复制内容
   - 使用 `wx.notifyTabBarUnread` 更新未读数

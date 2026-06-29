# Todo App Example

这是一个使用 MicroApp Runtime 实现的 Todo 待办事项小程序示例。

## 功能特性

- ✅ 添加待办事项
- ✅ 标记完成/未完成
- ✅ 删除待办事项
- ✅ 显示统计数据
- ✅ 进度条可视化
- ✅ 数据持久化存储

## 运行示例

```bash
cd examples/flutter-demo

# 安装依赖
flutter pub get

# 运行应用
flutter run
```

## 技术实现

本示例展示了 MicroApp Runtime 的核心功能：

1. **WXML 渲染**：将 WXML 模板解析并渲染为 Flutter Widget
2. **数据绑定**：实现了双向数据绑定，支持 setData 更新界面
3. **组件映射**：将 WXML 标签（如 view、text、button）映射为 Flutter 组件
4. **事件系统**：处理用户交互事件（点击、输入等）
5. **生命周期**：支持页面的 onLoad、onShow、onReady 等生命周期

## 项目结构

```
todo-app/
├── app.js                 # 应用入口
├── app.json              # 应用配置
├── app.wxss             # 全局样式
├── pages/
│   └── index/
│       ├── index.js     # 页面逻辑
│       ├── index.json   # 页面配置
│       ├── index.wxml   # 页面模板
│       └── index.wxss   # 页面样式
└── README.md
```

## 示例截图

### 添加待办
```
┌─────────────────────────┐
│  📊 统计                │
│  ┌─────┬─────┬─────┐   │
│  │总计 │已完成│待完成│   │
│  │ 3   │  1   │  2   │   │
│  └─────┴─────┴─────┘   │
├─────────────────────────┤
│  [输入待办事项...] [添加] │
├─────────────────────────┤
│  ☑ 完成 MVP 闭环示例    │
│  ○ 测试数据绑定功能      │
│  ○ 完善组件映射器        │
├─────────────────────────┤
│  📈 完成进度  33%       │
│  ████████░░░░░░░░░░░░░  │
└─────────────────────────┘
```

## 更多信息

- 📖 [MicroApp Runtime 文档](../packages/microapp-runtime/README.md)
- 🔧 [SDK 集成指南](../packages/sdk-flutter/README.md)
- 📚 [完整 API 参考](../docs/mp-dsl-spec.md)

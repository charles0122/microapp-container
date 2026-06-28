App({
  onLaunch() {
    console.log('Todo App Launch');
  },
  onShow() {
    console.log('Todo App Show');
  },
  onHide() {
    console.log('Todo App Hide');
  },
  globalData: {
    todos: []
  }
});

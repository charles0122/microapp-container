// app.js

App({
  onLaunch: function() {
    console.log('MicroApp Todo 示例已启动');
  },

  onShow: function() {
    console.log('应用已显示');
  },

  onHide: function() {
    console.log('应用已隐藏');
  },

  globalData: {
    userInfo: null,
    systemInfo: null,
  },
});

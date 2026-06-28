Page({
  data: {
    message: 'Hello MicroApp!',
    count: 0
  },
  onLoad() {
    console.log('Page Load');
  },
  onReady() {
    console.log('Page Ready');
  },
  onShow() {
    console.log('Page Show');
  },
  onHide() {
    console.log('Page Hide');
  },
  onUnload() {
    console.log('Page Unload');
  },
  handleClick() {
    this.setData({
      count: this.data.count + 1
    });
  }
});

import { WxApi } from '../types';

export const wxApis: WxApi[] = [
  {
    name: 'setStorage',
    description: '将数据存储在本地缓存中指定的 key 中',
    category: '存储',
    params: [
      { name: 'key', type: 'string', description: '本地缓存中指定的 key', required: true },
      { name: 'data', type: 'any', description: '需要存储的内容', required: true },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.setStorage({\n  key: 'userInfo',\n  data: { name: 'Tom' },\n  success: () => {\n    console.log('存储成功');\n  }\n});"
  },
  {
    name: 'setStorageSync',
    description: '将数据存储在本地缓存中指定的 key 中（同步版）',
    category: '存储',
    params: [
      { name: 'key', type: 'string', description: '本地缓存中指定的 key', required: true },
      { name: 'data', type: 'any', description: '需要存储的内容', required: true }
    ],
    example: "wx.setStorageSync('userInfo', { name: 'Tom' });"
  },
  {
    name: 'getStorage',
    description: '从本地缓存中异步获取指定 key 的内容',
    category: '存储',
    params: [
      { name: 'key', type: 'string', description: '本地缓存中指定的 key', required: true },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数', required: true },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.getStorage({\n  key: 'userInfo',\n  success: (res) => {\n    console.log(res.data);\n  }\n});"
  },
  {
    name: 'getStorageSync',
    description: '从本地缓存中同步获取指定 key 的内容',
    category: '存储',
    params: [
      { name: 'key', type: 'string', description: '本地缓存中指定的 key', required: true }
    ],
    returns: 'any',
    example: "const data = wx.getStorageSync('userInfo');"
  },
  {
    name: 'removeStorage',
    description: '从本地缓存中移除指定 key',
    category: '存储',
    params: [
      { name: 'key', type: 'string', description: '本地缓存中指定的 key', required: true },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.removeStorage({\n  key: 'userInfo',\n  success: () => {\n    console.log('移除成功');\n  }\n});"
  },
  {
    name: 'removeStorageSync',
    description: '从本地缓存中同步移除指定 key',
    category: '存储',
    params: [
      { name: 'key', type: 'string', description: '本地缓存中指定的 key', required: true }
    ],
    example: "wx.removeStorageSync('userInfo');"
  },
  {
    name: 'clearStorage',
    description: '清理本地数据缓存',
    category: '存储',
    params: [
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.clearStorage({\n  success: () => {\n    console.log('清理成功');\n  }\n});"
  },
  {
    name: 'clearStorageSync',
    description: '同步清理本地数据缓存',
    category: '存储',
    example: "wx.clearStorageSync();"
  },
  {
    name: 'getStorageInfo',
    description: '异步获取当前 storage 的相关信息',
    category: '存储',
    params: [
      { name: 'success', type: 'function', description: '接口调用成功的回调函数', required: true },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.getStorageInfo({\n  success: (res) => {\n    console.log(res.keys);\n    console.log(res.currentSize);\n    console.log(res.limitSize);\n  }\n});"
  },
  {
    name: 'getStorageInfoSync',
    description: '同步获取当前 storage 的相关信息',
    category: '存储',
    returns: 'Object',
    example: "const info = wx.getStorageInfoSync();\nconsole.log(info.keys);"
  },
  {
    name: 'showToast',
    description: '显示消息提示框',
    category: 'UI',
    params: [
      { name: 'title', type: 'string', description: '提示的内容', required: true },
      { name: 'icon', type: 'string', description: '图标', values: ['success', 'error', 'loading', 'none'] },
      { name: 'image', type: 'string', description: '自定义图标的本地路径' },
      { name: 'duration', type: 'number', description: '提示的延迟时间', defaultValue: '1500' },
      { name: 'mask', type: 'boolean', description: '是否显示透明蒙层', defaultValue: 'false' },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.showToast({\n  title: '成功',\n  icon: 'success',\n  duration: 2000\n});"
  },
  {
    name: 'hideToast',
    description: '隐藏消息提示框',
    category: 'UI',
    example: "wx.hideToast();"
  },
  {
    name: 'showLoading',
    description: '显示 loading 提示框',
    category: 'UI',
    params: [
      { name: 'title', type: 'string', description: '提示的内容', required: true },
      { name: 'mask', type: 'boolean', description: '是否显示透明蒙层', defaultValue: 'false' },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.showLoading({\n  title: '加载中...'\n});"
  },
  {
    name: 'hideLoading',
    description: '隐藏 loading 提示框',
    category: 'UI',
    example: "wx.hideLoading();"
  },
  {
    name: 'showModal',
    description: '显示模态对话框',
    category: 'UI',
    params: [
      { name: 'title', type: 'string', description: '提示的标题' },
      { name: 'content', type: 'string', description: '提示的内容' },
      { name: 'showCancel', type: 'boolean', description: '是否显示取消按钮', defaultValue: 'true' },
      { name: 'cancelText', type: 'string', description: '取消按钮的文字', defaultValue: '取消' },
      { name: 'cancelColor', type: 'string', description: '取消按钮的文字颜色', defaultValue: '#000000' },
      { name: 'confirmText', type: 'string', description: '确认按钮的文字', defaultValue: '确定' },
      { name: 'confirmColor', type: 'string', description: '确认按钮的文字颜色', defaultValue: '#576B95' },
      { name: 'editable', type: 'boolean', description: '是否显示输入框', defaultValue: 'false' },
      { name: 'placeholderText', type: 'string', description: '提示文案' },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.showModal({\n  title: '提示',\n  content: '这是一个模态弹窗',\n  success: (res) => {\n    if (res.confirm) {\n      console.log('用户点击确定');\n    } else if (res.cancel) {\n      console.log('用户点击取消');\n    }\n  }\n});"
  },
  {
    name: 'showActionSheet',
    description: '显示操作菜单',
    category: 'UI',
    params: [
      { name: 'itemList', type: 'array', description: '按钮的文字数组，数组长度最大为 6', required: true },
      { name: 'itemColor', type: 'string', description: '按钮的文字颜色', defaultValue: '#000000' },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.showActionSheet({\n  itemList: ['A', 'B', 'C'],\n  success: (res) => {\n    console.log(res.tapIndex);\n  }\n});"
  },
  {
    name: 'navigateTo',
    description: '保留当前页面，跳转到应用内的某个页面',
    category: '导航',
    params: [
      { name: 'url', type: 'string', description: '需要跳转的应用内非 tabBar 的页面的路径', required: true },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.navigateTo({\n  url: '/pages/detail/detail?id=1'\n});"
  },
  {
    name: 'navigateBack',
    description: '关闭当前页面，返回上一页面或多级页面',
    category: '导航',
    params: [
      { name: 'delta', type: 'number', description: '返回的页面数', defaultValue: '1' },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.navigateBack({\n  delta: 1\n});"
  },
  {
    name: 'redirectTo',
    description: '关闭当前页面，跳转到应用内的某个页面',
    category: '导航',
    params: [
      { name: 'url', type: 'string', description: '需要跳转的应用内非 tabBar 的页面的路径', required: true },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.redirectTo({\n  url: '/pages/detail/detail?id=1'\n});"
  },
  {
    name: 'switchTab',
    description: '跳转到 tabBar 页面，并关闭其他所有非 tabBar 页面',
    category: '导航',
    params: [
      { name: 'url', type: 'string', description: '需要跳转的 tabBar 页面的路径', required: true },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.switchTab({\n  url: '/pages/index/index'\n});"
  },
  {
    name: 'reLaunch',
    description: '关闭所有页面，打开到应用内的某个页面',
    category: '导航',
    params: [
      { name: 'url', type: 'string', description: '需要跳转的应用内页面路径', required: true },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.reLaunch({\n  url: '/pages/index/index'\n});"
  },
  {
    name: 'request',
    description: '发起 HTTPS 网络请求',
    category: '网络',
    params: [
      { name: 'url', type: 'string', description: '开发者服务器接口地址', required: true },
      { name: 'data', type: 'string|object|ArrayBuffer', description: '请求的参数' },
      { name: 'header', type: 'object', description: '设置请求的 header' },
      { name: 'method', type: 'string', description: 'HTTP 请求方法', defaultValue: 'GET', values: ['GET', 'POST', 'PUT', 'DELETE', 'HEAD', 'OPTIONS', 'TRACE', 'CONNECT'] },
      { name: 'timeout', type: 'number', description: '超时时间，单位为毫秒' },
      { name: 'dataType', type: 'string', description: '返回的数据格式', defaultValue: 'json' },
      { name: 'responseType', type: 'string', description: '响应的数据类型', defaultValue: 'text', values: ['text', 'arraybuffer'] },
      { name: 'success', type: 'function', description: '收到开发者服务成功返回的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.request({\n  url: 'https://example.com/api',\n  method: 'GET',\n  data: {\n    id: 1\n  },\n  success: (res) => {\n    console.log(res.data);\n  }\n});"
  },
  {
    name: 'downloadFile',
    description: '下载文件资源到本地',
    category: '网络',
    params: [
      { name: 'url', type: 'string', description: '下载资源的 url', required: true },
      { name: 'header', type: 'object', description: 'HTTP 请求 Header' },
      { name: 'timeout', type: 'number', description: '超时时间，单位为毫秒' },
      { name: 'success', type: 'function', description: '下载成功后以 tempFilePath 的形式传给页面' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.downloadFile({\n  url: 'https://example.com/image.png',\n  success: (res) => {\n    console.log(res.tempFilePath);\n  }\n});"
  },
  {
    name: 'uploadFile',
    description: '将本地资源上传到服务器',
    category: '网络',
    params: [
      { name: 'url', type: 'string', description: '开发者服务器地址', required: true },
      { name: 'filePath', type: 'string', description: '要上传文件资源的路径', required: true },
      { name: 'name', type: 'string', description: '文件对应的 key', required: true },
      { name: 'header', type: 'object', description: 'HTTP 请求 Header' },
      { name: 'formData', type: 'object', description: 'HTTP 请求中其他额外的 form data' },
      { name: 'timeout', type: 'number', description: '超时时间，单位为毫秒' },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.uploadFile({\n  url: 'https://example.com/upload',\n  filePath: '/path/to/file',\n  name: 'file',\n  success: (res) => {\n    console.log(res.data);\n  }\n});"
  },
  {
    name: 'getSystemInfo',
    description: '获取系统信息',
    category: '系统',
    params: [
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.getSystemInfo({\n  success: (res) => {\n    console.log(res.model);\n    console.log(res.system);\n    console.log(res.windowWidth);\n    console.log(res.windowHeight);\n  }\n});"
  },
  {
    name: 'getSystemInfoSync',
    description: '获取系统信息同步版本',
    category: '系统',
    returns: 'Object',
    example: "const sysInfo = wx.getSystemInfoSync();\nconsole.log(sysInfo.model);"
  },
  {
    name: 'getNetworkType',
    description: '获取网络类型',
    category: '系统',
    params: [
      { name: 'success', type: 'function', description: '接口调用成功的回调函数', required: true },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.getNetworkType({\n  success: (res) => {\n    console.log(res.networkType);\n  }\n});"
  },
  {
    name: 'getNetworkTypeSync',
    description: '获取网络类型同步版本',
    category: '系统',
    returns: 'string',
    example: "const networkType = wx.getNetworkTypeSync();"
  },
  {
    name: 'getApp',
    description: '获取到 app 实例',
    category: '应用',
    returns: 'Object',
    example: "const app = getApp();"
  },
  {
    name: 'getCurrentPages',
    description: '获取当前页面栈',
    category: '页面',
    returns: 'Array',
    example: "const pages = getCurrentPages();\nconst currentPage = pages[pages.length - 1];"
  },
  {
    name: 'createSelectorQuery',
    description: '创建 SelectorQuery 实例',
    category: '界面',
    returns: 'SelectorQuery',
    example: "const query = wx.createSelectorQuery();\nquery.select('#id').boundingClientRect();\nquery.exec((res) => {\n  console.log(res);\n});"
  },
  {
    name: 'createCanvasContext',
    description: '创建 canvas 绘图上下文',
    category: '界面',
    params: [
      { name: 'canvasId', type: 'string', description: '画布的 id', required: true }
    ],
    returns: 'CanvasContext',
    example: "const ctx = wx.createCanvasContext('myCanvas');"
  },
  {
    name: 'makePhoneCall',
    description: '拨打电话',
    category: '设备',
    params: [
      { name: 'phoneNumber', type: 'string', description: '需要拨打的电话号码', required: true },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.makePhoneCall({\n  phoneNumber: '13400000000'\n});"
  },
  {
    name: 'getLocation',
    description: '获取当前的地理位置、速度',
    category: '位置',
    params: [
      { name: 'type', type: 'string', description: '坐标系类型', defaultValue: 'wgs84', values: ['wgs84', 'gcj02'] },
      { name: 'isHighAccuracy', type: 'boolean', description: '开启高精度定位', defaultValue: 'false' },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数', required: true },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.getLocation({\n  type: 'gcj02',\n  success: (res) => {\n    console.log(res.latitude);\n    console.log(res.longitude);\n  }\n});"
  },
  {
    name: 'chooseImage',
    description: '从本地相册选择图片或使用相机拍照',
    category: '媒体',
    params: [
      { name: 'count', type: 'number', description: '最多可以选择的图片张数', defaultValue: '9' },
      { name: 'sizeType', type: 'array', description: '所选的图片的尺寸', values: ['original', 'compressed'] },
      { name: 'sourceType', type: 'array', description: '选择图片的来源', values: ['album', 'camera'] },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数', required: true },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.chooseImage({\n  count: 1,\n  sizeType: ['original', 'compressed'],\n  sourceType: ['album', 'camera'],\n  success: (res) => {\n    console.log(res.tempFilePaths);\n  }\n});"
  },
  {
    name: 'previewImage',
    description: '预览图片',
    category: '媒体',
    params: [
      { name: 'current', type: 'string', description: '当前显示图片的http链接' },
      { name: 'urls', type: 'array', description: '需要预览的图片http链接列表', required: true },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.previewImage({\n  current: 'https://example.com/1.jpg',\n  urls: ['https://example.com/1.jpg', 'https://example.com/2.jpg']\n});"
  },
  {
    name: 'setNavigationBarTitle',
    description: '动态设置当前页面的标题',
    category: '导航栏',
    params: [
      { name: 'title', type: 'string', description: '页面标题', required: true },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.setNavigationBarTitle({\n  title: '页面标题'\n});"
  },
  {
    name: 'showNavigationBarLoading',
    description: '在当前页面显示导航条加载动画',
    category: '导航栏',
    example: "wx.showNavigationBarLoading();"
  },
  {
    name: 'hideNavigationBarLoading',
    description: '隐藏导航条加载动画',
    category: '导航栏',
    example: "wx.hideNavigationBarLoading();"
  },
  {
    name: 'setTabBarBadge',
    description: '为 tabBar 某一项的右上角添加文本',
    category: 'TabBar',
    params: [
      { name: 'index', type: 'number', description: 'tabBar 的哪一项，从左边算起', required: true },
      { name: 'text', type: 'string', description: '显示的文本，超过 4 个字符则显示成 ...', required: true },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.setTabBarBadge({\n  index: 0,\n  text: '99'\n});"
  },
  {
    name: 'removeTabBarBadge',
    description: '移除 tabBar 某一项右上角的文本',
    category: 'TabBar',
    params: [
      { name: 'index', type: 'number', description: 'tabBar 的哪一项，从左边算起', required: true },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.removeTabBarBadge({\n  index: 0\n});"
  },
  {
    name: 'showTabBarRedDot',
    description: '显示 tabBar 某一项的右上角的红点',
    category: 'TabBar',
    params: [
      { name: 'index', type: 'number', description: 'tabBar 的哪一项，从左边算起', required: true },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.showTabBarRedDot({\n  index: 0\n});"
  },
  {
    name: 'hideTabBarRedDot',
    description: '隐藏 tabBar 某一项的右上角的红点',
    category: 'TabBar',
    params: [
      { name: 'index', type: 'number', description: 'tabBar 的哪一项，从左边算起', required: true },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.hideTabBarRedDot({\n  index: 0\n});"
  },
  {
    name: 'login',
    description: '调用接口获取登录凭证（code）',
    category: '登录',
    params: [
      { name: 'timeout', type: 'number', description: '超时时间，单位ms' },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.login({\n  success: (res) => {\n    console.log(res.code);\n  }\n});"
  },
  {
    name: 'getUserProfile',
    description: '获取用户信息',
    category: '用户信息',
    params: [
      { name: 'desc', type: 'string', description: '声明获取用户个人信息后的用途，不超过30个字符', required: true },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.getUserProfile({\n  desc: '用于完善会员资料',\n  success: (res) => {\n    console.log(res.userInfo);\n  }\n});"
  },
  {
    name: 'getUserInfo',
    description: '获取用户信息（旧接口，建议使用 getUserProfile）',
    category: '用户信息',
    params: [
      { name: 'lang', type: 'string', description: '显示用户信息的语言', defaultValue: 'en' },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.getUserInfo({\n  success: (res) => {\n    console.log(res.userInfo);\n  }\n});"
  },
  {
    name: 'checkSession',
    description: '检查登录态是否过期',
    category: '登录',
    params: [
      { name: 'success', type: 'function', description: '接口调用成功的回调函数，登录态未过期' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数，登录态已过期' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.checkSession({\n  success: () => {\n    console.log('登录态未过期');\n  },\n  fail: () => {\n    console.log('登录态已过期');\n  }\n});"
  },
  {
    name: 'onWindowResize',
    description: '监听窗口尺寸变化事件',
    category: '界面',
    params: [
      { name: 'callback', type: 'function', description: '窗口尺寸变化事件的回调函数', required: true }
    ],
    example: "wx.onWindowResize((res) => {\n  console.log(res.size.windowWidth);\n  console.log(res.size.windowHeight);\n});"
  },
  {
    name: 'offWindowResize',
    description: '取消监听窗口尺寸变化事件',
    category: '界面',
    params: [
      { name: 'callback', type: 'function', description: '窗口尺寸变化事件的回调函数' }
    ],
    example: "wx.offWindowResize(callback);"
  },
  {
    name: 'vibrateShort',
    description: '使手机发生较短时间的振动（15ms）',
    category: '设备',
    params: [
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.vibrateShort();"
  },
  {
    name: 'vibrateLong',
    description: '使手机发生较长时间的振动（400 ms)',
    category: '设备',
    params: [
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.vibrateLong();"
  },
  {
    name: 'scanCode',
    description: '调起客户端扫码界面进行扫码',
    category: '设备',
    params: [
      { name: 'onlyFromCamera', type: 'boolean', description: '是否只能从相机扫码，不允许从相册选择图片', defaultValue: 'false' },
      { name: 'scanType', type: 'array', description: '扫码类型', values: ['barCode', 'qrCode', 'datamatrix', 'pdf417'] },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数', required: true },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.scanCode({\n  success: (res) => {\n    console.log(res.result);\n    console.log(res.scanType);\n  }\n});"
  },
  {
    name: 'clipboardData',
    description: '设置系统剪贴板的内容',
    category: '设备',
    params: [
      { name: 'data', type: 'string', description: '需要设置的内容', required: true },
      { name: 'success', type: 'function', description: '接口调用成功的回调函数' },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.setClipboardData({\n  data: 'text',\n  success: () => {\n    console.log('复制成功');\n  }\n});"
  },
  {
    name: 'getClipboardData',
    description: '获取系统剪贴板的内容',
    category: '设备',
    params: [
      { name: 'success', type: 'function', description: '接口调用成功的回调函数', required: true },
      { name: 'fail', type: 'function', description: '接口调用失败的回调函数' },
      { name: 'complete', type: 'function', description: '接口调用结束的回调函数' }
    ],
    example: "wx.getClipboardData({\n  success: (res) => {\n    console.log(res.data);\n  }\n});"
  }
];

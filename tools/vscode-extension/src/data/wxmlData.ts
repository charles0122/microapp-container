import { WxmlTag } from '../types';

export const commonAttributes = [
  {
    name: 'id',
    description: '组件的唯一标识符',
    type: 'string'
  },
  {
    name: 'class',
    description: '组件的样式类名',
    type: 'string'
  },
  {
    name: 'style',
    description: '组件的内联样式',
    type: 'string'
  },
  {
    name: 'hidden',
    description: '组件是否显示',
    type: 'boolean',
    defaultValue: 'false'
  },
  {
    name: 'data-*',
    description: '自定义属性，组件上触发的事件时，会发送给事件处理函数',
    type: 'any'
  },
  {
    name: 'bind*',
    description: '绑定事件，如 bindtap、bindlongpress',
    type: 'string'
  },
  {
    name: 'catch*',
    description: '绑定并阻止事件冒泡',
    type: 'string'
  },
  {
    name: 'wx:if',
    description: '条件渲染，根据表达式的值决定是否渲染组件',
    type: 'boolean'
  },
  {
    name: 'wx:elif',
    description: '条件渲染，else if',
    type: 'boolean'
  },
  {
    name: 'wx:else',
    description: '条件渲染，else',
    type: 'boolean'
  },
  {
    name: 'wx:for',
    description: '列表渲染，遍历数组',
    type: 'array'
  },
  {
    name: 'wx:key',
    description: '列表渲染的唯一标识符',
    type: 'string'
  },
  {
    name: 'wx:for-item',
    description: '指定数组当前元素的变量名',
    type: 'string',
    defaultValue: 'item'
  },
  {
    name: 'wx:for-index',
    description: '指定数组当前下标的变量名',
    type: 'string',
    defaultValue: 'index'
  }
];

export const wxmlTags: WxmlTag[] = [
  {
    name: 'view',
    description: '视图容器，类似于 HTML 中的 div',
    attributes: [
      {
        name: 'hover-class',
        description: '按下去时的样式类名',
        type: 'string',
        defaultValue: 'none'
      },
      {
        name: 'hover-stop-propagation',
        description: '指定是否阻止本节点的祖先节点出现点击态',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'hover-start-time',
        description: '按住后多久出现点击态，单位毫秒',
        type: 'number',
        defaultValue: '50'
      },
      {
        name: 'hover-stay-time',
        description: '手指松开后点击态保留时间，单位毫秒',
        type: 'number',
        defaultValue: '400'
      },
      ...commonAttributes
    ]
  },
  {
    name: 'text',
    description: '文本组件，用于显示文本',
    attributes: [
      {
        name: 'selectable',
        description: '文本是否可选',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'space',
        description: '显示连续空格',
        type: 'string',
        values: ['ensp', 'emsp', 'nbsp']
      },
      {
        name: 'decode',
        description: '是否解码',
        type: 'boolean',
        defaultValue: 'false'
      },
      ...commonAttributes
    ]
  },
  {
    name: 'button',
    description: '按钮组件',
    attributes: [
      {
        name: 'size',
        description: '按钮的大小',
        type: 'string',
        defaultValue: 'default',
        values: ['default', 'mini']
      },
      {
        name: 'type',
        description: '按钮的样式类型',
        type: 'string',
        defaultValue: 'default',
        values: ['primary', 'default', 'warn']
      },
      {
        name: 'plain',
        description: '按钮是否镂空，背景色透明',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'disabled',
        description: '是否禁用',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'loading',
        description: '名称前是否带 loading 图标',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'form-type',
        description: '用于 form 组件，点击分别会触发 form 组件的 submit/reset 事件',
        type: 'string',
        values: ['submit', 'reset']
      },
      {
        name: 'open-type',
        description: '开放能力',
        type: 'string',
        values: ['contact', 'share', 'getPhoneNumber', 'getUserInfo', 'launchApp', 'openSetting', 'feedback']
      },
      ...commonAttributes
    ]
  },
  {
    name: 'image',
    description: '图片组件',
    attributes: [
      {
        name: 'src',
        description: '图片资源地址',
        type: 'string'
      },
      {
        name: 'mode',
        description: '图片裁剪、缩放的模式',
        type: 'string',
        defaultValue: 'scaleToFill',
        values: [
          'scaleToFill',
          'aspectFit',
          'aspectFill',
          'widthFix',
          'heightFix',
          'top',
          'bottom',
          'center',
          'left',
          'right',
          'top left',
          'top right',
          'bottom left',
          'bottom right'
        ]
      },
      {
        name: 'lazy-load',
        description: '图片懒加载，在即将进入一定范围（上下三屏）时才开始加载',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'show-menu-by-longpress',
        description: '长按图片显示发送给朋友、收藏、保存图片、搜一搜、打开名片/前往群聊/打开小程序（若图片中包含对应识别内容）',
        type: 'boolean',
        defaultValue: 'false'
      },
      ...commonAttributes
    ]
  },
  {
    name: 'input',
    description: '输入框组件',
    attributes: [
      {
        name: 'value',
        description: '输入框的初始内容',
        type: 'string'
      },
      {
        name: 'type',
        description: 'input 的类型',
        type: 'string',
        defaultValue: 'text',
        values: ['text', 'number', 'idcard', 'digit', 'safe-password', 'nickname']
      },
      {
        name: 'password',
        description: '是否是密码类型',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'placeholder',
        description: '输入框为空时占位符',
        type: 'string'
      },
      {
        name: 'placeholder-style',
        description: '指定 placeholder 的样式',
        type: 'string'
      },
      {
        name: 'placeholder-class',
        description: '指定 placeholder 的样式类',
        type: 'string'
      },
      {
        name: 'disabled',
        description: '是否禁用',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'maxlength',
        description: '最大输入长度，设置为 -1 的时候不限制最大长度',
        type: 'number',
        defaultValue: '140'
      },
      {
        name: 'cursor-spacing',
        description: '指定光标与键盘的距离',
        type: 'number',
        defaultValue: '0'
      },
      {
        name: 'focus',
        description: '获取焦点',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'confirm-type',
        description: '设置键盘右下角按钮的文字',
        type: 'string',
        defaultValue: 'done',
        values: ['done', 'send', 'search', 'next', 'go']
      },
      {
        name: 'confirm-hold',
        description: '点击键盘右下角按钮时是否保持键盘不收起',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'bindinput',
        description: '键盘输入时触发，event.detail = {value, cursor, keyCode}',
        type: 'string'
      },
      {
        name: 'bindfocus',
        description: '输入框聚焦时触发，event.detail = { value, height }',
        type: 'string'
      },
      {
        name: 'bindblur',
        description: '输入框失去焦点时触发，event.detail = {value: value}',
        type: 'string'
      },
      {
        name: 'bindconfirm',
        description: '点击完成按钮时触发，event.detail = {value: value}',
        type: 'string'
      },
      ...commonAttributes
    ]
  },
  {
    name: 'textarea',
    description: '多行输入框组件',
    attributes: [
      {
        name: 'value',
        description: '输入框的初始内容',
        type: 'string'
      },
      {
        name: 'placeholder',
        description: '输入框为空时占位符',
        type: 'string'
      },
      {
        name: 'placeholder-style',
        description: '指定 placeholder 的样式',
        type: 'string'
      },
      {
        name: 'placeholder-class',
        description: '指定 placeholder 的样式类',
        type: 'string'
      },
      {
        name: 'disabled',
        description: '是否禁用',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'maxlength',
        description: '最大输入长度，设置为 -1 的时候不限制最大长度',
        type: 'number',
        defaultValue: '140'
      },
      {
        name: 'auto-height',
        description: '是否自动增高',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'focus',
        description: '获取焦点',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'show-confirm-bar',
        description: '是否显示键盘上方带有"完成"按钮那一栏',
        type: 'boolean',
        defaultValue: 'true'
      },
      {
        name: 'cursor-spacing',
        description: '指定光标与键盘的距离',
        type: 'number',
        defaultValue: '0'
      },
      {
        name: 'cursor',
        description: '指定focus时的光标位置',
        type: 'number'
      },
      {
        name: 'selection-start',
        description: '光标起始位置，自动聚集时有效，需与selection-end搭配使用',
        type: 'number',
        defaultValue: '-1'
      },
      {
        name: 'selection-end',
        description: '光标结束位置，自动聚集时有效，需与selection-start搭配使用',
        type: 'number',
        defaultValue: '-1'
      },
      {
        name: 'adjust-position',
        description: '键盘弹起时，是否自动上推页面',
        type: 'boolean',
        defaultValue: 'true'
      },
      {
        name: 'bindinput',
        description: '键盘输入时触发，event.detail = {value, cursor}',
        type: 'string'
      },
      {
        name: 'bindfocus',
        description: '输入框聚焦时触发，event.detail = { value, height }',
        type: 'string'
      },
      {
        name: 'bindblur',
        description: '输入框失去焦点时触发，event.detail = {value, cursor}',
        type: 'string'
      },
      {
        name: 'bindconfirm',
        description: '点击完成按钮时触发，event.detail = {value: value}',
        type: 'string'
      },
      ...commonAttributes
    ]
  },
  {
    name: 'scroll-view',
    description: '可滚动视图区域',
    attributes: [
      {
        name: 'scroll-x',
        description: '允许横向滚动',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'scroll-y',
        description: '允许纵向滚动',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'upper-threshold',
        description: '距顶部/左边多远时（单位px），触发 scrolltoupper 事件',
        type: 'number',
        defaultValue: '50'
      },
      {
        name: 'lower-threshold',
        description: '距底部/右边多远时（单位px），触发 scrolltolower 事件',
        type: 'number',
        defaultValue: '50'
      },
      {
        name: 'scroll-top',
        description: '设置竖向滚动条位置',
        type: 'number'
      },
      {
        name: 'scroll-left',
        description: '设置横向滚动条位置',
        type: 'number'
      },
      {
        name: 'scroll-into-view',
        description: '值应为某子元素id，则滚动到该元素，元素顶部对齐滚动区域顶部',
        type: 'string'
      },
      {
        name: 'scroll-with-animation',
        description: '在设置滚动条位置时使用动画过渡',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'enable-back-to-top',
        description: 'iOS 点击顶部状态栏、安卓双击标题栏时，滚动条返回顶部，只支持竖向',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'bindscrolltoupper',
        description: '滚动到顶部/左边时触发',
        type: 'string'
      },
      {
        name: 'bindscrolltolower',
        description: '滚动到底部/右边时触发',
        type: 'string'
      },
      {
        name: 'bindscroll',
        description: '滚动时触发，event.detail = {scrollLeft, scrollTop, scrollHeight, scrollWidth, deltaX, deltaY}',
        type: 'string'
      },
      ...commonAttributes
    ]
  },
  {
    name: 'swiper',
    description: '滑块视图容器',
    attributes: [
      {
        name: 'indicator-dots',
        description: '是否显示面板指示点',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'indicator-color',
        description: '指示点颜色',
        type: 'string',
        defaultValue: 'rgba(0, 0, 0, .3)'
      },
      {
        name: 'indicator-active-color',
        description: '当前选中的指示点颜色',
        type: 'string',
        defaultValue: '#000000'
      },
      {
        name: 'autoplay',
        description: '是否自动切换',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'current',
        description: '当前所在滑块的 index',
        type: 'number',
        defaultValue: '0'
      },
      {
        name: 'current-item-id',
        description: '当前所在滑块的 item-id，不能与 current 被同时指定',
        type: 'string'
      },
      {
        name: 'interval',
        description: '自动切换时间间隔',
        type: 'number',
        defaultValue: '5000'
      },
      {
        name: 'duration',
        description: '滑动动画时长',
        type: 'number',
        defaultValue: '500'
      },
      {
        name: 'circular',
        description: '是否采用衔接滑动',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'vertical',
        description: '滑动方向是否为纵向',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'previous-margin',
        description: '前边距，可用于露出前一项的一小部分，接受 px 和 rpx 值',
        type: 'string',
        defaultValue: '0px'
      },
      {
        name: 'next-margin',
        description: '后边距，可用于露出后一项的一小部分，接受 px 和 rpx 值',
        type: 'string',
        defaultValue: '0px'
      },
      {
        name: 'snap-to-edge',
        description: '当 swiper-item 的个数大于等于 2，关闭 circular 并且开启 previous-margin 或 next-margin 时，可以指定这个边距是否应用到第一个、最后一个元素',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'easing-function',
        description: '指定 swiper 切换缓动动画类型',
        type: 'string',
        defaultValue: 'default',
        values: ['default', 'linear', 'easeInCubic', 'easeOutCubic', 'easeInOutCubic']
      },
      {
        name: 'bindchange',
        description: 'current 改变时会触发 change 事件，event.detail = {current, source}',
        type: 'string'
      },
      {
        name: 'bindtransition',
        description: 'swiper-item 的位置发生改变时会触发 transition 事件，event.detail = {dx, dy}',
        type: 'string'
      },
      {
        name: 'bindanimationfinish',
        description: '动画结束时会触发 animationfinish 事件，event.detail 同上',
        type: 'string'
      },
      ...commonAttributes
    ]
  },
  {
    name: 'swiper-item',
    description: '滑块视图容器子项，仅可放置在 swiper 组件中',
    attributes: [
      {
        name: 'item-id',
        description: '该 swiper-item 的标识符',
        type: 'string'
      },
      ...commonAttributes
    ]
  },
  {
    name: 'icon',
    description: '图标组件',
    attributes: [
      {
        name: 'type',
        description: 'icon的类型，有效值：success, success_no_circle, info, warn, waiting, cancel, download, search, clear',
        type: 'string',
        values: ['success', 'success_no_circle', 'info', 'warn', 'waiting', 'cancel', 'download', 'search', 'clear']
      },
      {
        name: 'size',
        description: 'icon的大小，单位px',
        type: 'number',
        defaultValue: '23'
      },
      {
        name: 'color',
        description: 'icon的颜色，同css的color',
        type: 'string'
      },
      ...commonAttributes
    ]
  },
  {
    name: 'progress',
    description: '进度条组件',
    attributes: [
      {
        name: 'percent',
        description: '百分比0~100',
        type: 'number'
      },
      {
        name: 'show-info',
        description: '在进度条右侧显示百分比',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'border-radius',
        description: '圆角大小',
        type: 'number | string',
        defaultValue: '0'
      },
      {
        name: 'font-size',
        description: '右侧百分比字体大小',
        type: 'number | string',
        defaultValue: '16'
      },
      {
        name: 'stroke-width',
        description: '进度条线的宽度，单位px',
        type: 'number',
        defaultValue: '6'
      },
      {
        name: 'color',
        description: '进度条颜色',
        type: 'string',
        defaultValue: '#09BB07'
      },
      {
        name: 'activeColor',
        description: '已选择的进度条的颜色',
        type: 'string'
      },
      {
        name: 'backgroundColor',
        description: '未选择的进度条的颜色',
        type: 'string'
      },
      {
        name: 'active',
        description: '进度条从左往右的动画',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'active-mode',
        description: 'backwards: 动画从头播；forwards：动画从上次结束点接着播',
        type: 'string',
        defaultValue: 'backwards',
        values: ['backwards', 'forwards']
      },
      {
        name: 'duration',
        description: '进度增加1%所需毫秒数',
        type: 'number',
        defaultValue: '30'
      },
      {
        name: 'bindactiveend',
        description: '动画完成事件',
        type: 'string'
      },
      ...commonAttributes
    ]
  },
  {
    name: 'checkbox',
    description: '多选项目',
    attributes: [
      {
        name: 'value',
        description: 'checkbox标识，选中时触发checkbox-group的 change 事件，并携带 checkbox 的 value',
        type: 'string'
      },
      {
        name: 'disabled',
        description: '是否禁用',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'checked',
        description: '当前是否选中，可用来设置默认选中',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'color',
        description: 'checkbox的颜色，同css的color',
        type: 'string',
        defaultValue: '#09BB07'
      },
      ...commonAttributes
    ]
  },
  {
    name: 'checkbox-group',
    description: '多项选择器，内部由多个checkbox组成',
    attributes: [
      {
        name: 'bindchange',
        description: 'checkbox-group中选中项发生改变时触发 change 事件，detail = {value:[选中的checkbox的value的数组]}',
        type: 'string'
      },
      ...commonAttributes
    ]
  },
  {
    name: 'radio',
    description: '单选项目',
    attributes: [
      {
        name: 'value',
        description: 'radio标识。当该radio 选中时，radio-group 的 change 事件会携带radio的value',
        type: 'string'
      },
      {
        name: 'disabled',
        description: '是否禁用',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'checked',
        description: '当前是否选中',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'color',
        description: 'radio的颜色，同css的color',
        type: 'string',
        defaultValue: '#09BB07'
      },
      ...commonAttributes
    ]
  },
  {
    name: 'radio-group',
    description: '单选群组，内部由多个 radio 组成',
    attributes: [
      {
        name: 'bindchange',
        description: 'radio-group 中选中项发生改变是触发 change 事件，detail = {value: 选中radio的value}',
        type: 'string'
      },
      ...commonAttributes
    ]
  },
  {
    name: 'switch',
    description: '开关选择器',
    attributes: [
      {
        name: 'checked',
        description: '是否选中',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'disabled',
        description: '是否禁用',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'type',
        description: '样式，有效值：switch, checkbox',
        type: 'string',
        defaultValue: 'switch',
        values: ['switch', 'checkbox']
      },
      {
        name: 'color',
        description: 'switch 的颜色，同 css 的 color',
        type: 'string',
        defaultValue: '#04BE02'
      },
      {
        name: 'bindchange',
        description: 'checked 改变时触发 change 事件，event.detail={ value}',
        type: 'string'
      },
      ...commonAttributes
    ]
  },
  {
    name: 'slider',
    description: '滑动选择器',
    attributes: [
      {
        name: 'min',
        description: '最小值',
        type: 'number',
        defaultValue: '0'
      },
      {
        name: 'max',
        description: '最大值',
        type: 'number',
        defaultValue: '100'
      },
      {
        name: 'step',
        description: '步长，取值必须大于 0，并且可被(max - min)整除',
        type: 'number',
        defaultValue: '1'
      },
      {
        name: 'disabled',
        description: '是否禁用',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'value',
        description: '当前取值',
        type: 'number',
        defaultValue: '0'
      },
      {
        name: 'activeColor',
        description: '已选择的颜色',
        type: 'string',
        defaultValue: '#1aad19'
      },
      {
        name: 'backgroundColor',
        description: '背景条的颜色',
        type: 'string',
        defaultValue: '#e9e9e9'
      },
      {
        name: 'block-size',
        description: '滑块的大小，取值范围为 12 - 28',
        type: 'number',
        defaultValue: '28'
      },
      {
        name: 'block-color',
        description: '滑块的颜色',
        type: 'string',
        defaultValue: '#ffffff'
      },
      {
        name: 'show-value',
        description: '是否显示当前 value',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'bindchange',
        description: '完成一次拖动后触发的事件，event.detail = {value: value}',
        type: 'string'
      },
      {
        name: 'bindchanging',
        description: '拖动过程中触发的事件，event.detail = {value: value}',
        type: 'string'
      },
      ...commonAttributes
    ]
  },
  {
    name: 'picker',
    description: '从底部弹起的滚动选择器',
    attributes: [
      {
        name: 'mode',
        description: '选择器类型',
        type: 'string',
        defaultValue: 'selector',
        values: ['selector', 'multiSelector', 'time', 'date', 'region']
      },
      {
        name: 'disabled',
        description: '是否禁用',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'range',
        description: 'mode为 selector 或 multiSelector 时，range 有效',
        type: 'array'
      },
      {
        name: 'range-key',
        description: '当 range 是一个 Object Array 时，通过 range-key 来指定 Object 中 key 的值作为选择器显示内容',
        type: 'string'
      },
      {
        name: 'value',
        description: 'value 的值表示选择了 range 中的第几个（下标从 0 开始）',
        type: 'number'
      },
      {
        name: 'start',
        description: '有效日期范围的开始，字符串格式为"YYYY-MM-DD"',
        type: 'string'
      },
      {
        name: 'end',
        description: '有效日期范围的结束，字符串格式为"YYYY-MM-DD"',
        type: 'string'
      },
      {
        name: 'fields',
        description: '选择器的粒度',
        type: 'string',
        defaultValue: 'day',
        values: ['year', 'month', 'day']
      },
      {
        name: 'custom-item',
        description: '可为每一列的顶部添加一个自定义的项',
        type: 'string'
      },
      {
        name: 'bindchange',
        description: 'value 改变时触发 change 事件，event.detail = {value: value}',
        type: 'string'
      },
      {
        name: 'bindcancel',
        description: '取消选择时触发',
        type: 'string'
      },
      {
        name: 'bindcolumnchange',
        description: '列改变时触发',
        type: 'string'
      },
      ...commonAttributes
    ]
  },
  {
    name: 'navigator',
    description: '页面跳转组件',
    attributes: [
      {
        name: 'target',
        description: '在哪个目标上发生跳转，默认当前小程序',
        type: 'string',
        defaultValue: 'self',
        values: ['self', 'miniProgram']
      },
      {
        name: 'url',
        description: '当前小程序内的跳转链接',
        type: 'string'
      },
      {
        name: 'open-type',
        description: '跳转方式',
        type: 'string',
        defaultValue: 'navigate',
        values: ['navigate', 'redirect', 'switchTab', 'reLaunch', 'navigateBack', 'exit']
      },
      {
        name: 'delta',
        description: '当 open-type 为 "navigateBack" 时有效，表示回退的层数',
        type: 'number'
      },
      {
        name: 'app-id',
        description: '当target="miniProgram"时有效，要打开的小程序 appId',
        type: 'string'
      },
      {
        name: 'path',
        description: '当target="miniProgram"时有效，打开的页面路径，如果为空则打开首页',
        type: 'string'
      },
      {
        name: 'extra-data',
        description: '当target="miniProgram"时有效，需要传递给目标小程序的数据，目标小程序可在 App.onLaunch，App.onShow 中获取到这份数据',
        type: 'object'
      },
      {
        name: 'version',
        description: '当target="miniProgram"时有效，要打开的小程序版本',
        type: 'string',
        defaultValue: 'release',
        values: ['develop', 'trial', 'release']
      },
      {
        name: 'hover-class',
        description: '指定点击时的样式类，当hover-class="none"时，没有点击态效果',
        type: 'string',
        defaultValue: 'navigator-hover'
      },
      {
        name: 'hover-stop-propagation',
        description: '指定是否阻止本节点的祖先节点出现点击态',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'hover-start-time',
        description: '按住后多久出现点击态，单位毫秒',
        type: 'number',
        defaultValue: '50'
      },
      {
        name: 'hover-stay-time',
        description: '手指松开后点击态保留时间，单位毫秒',
        type: 'number',
        defaultValue: '600'
      },
      {
        name: 'bindsuccess',
        description: '跳转成功时触发',
        type: 'string'
      },
      {
        name: 'bindfail',
        description: '跳转失败时触发',
        type: 'string'
      },
      {
        name: 'bindcomplete',
        description: '跳转完成时触发（成功失败都会触发）',
        type: 'string'
      },
      ...commonAttributes
    ]
  },
  {
    name: 'rich-text',
    description: '富文本组件',
    attributes: [
      {
        name: 'nodes',
        description: '节点列表 / HTML String',
        type: 'array | string',
        defaultValue: '[]'
      },
      {
        name: 'space',
        description: '显示连续空格',
        type: 'string',
        values: ['ensp', 'emsp', 'nbsp']
      },
      {
        name: 'user-select',
        description: '文本是否可选，该属性会使节点显示为 block',
        type: 'boolean',
        defaultValue: 'false'
      },
      ...commonAttributes
    ]
  },
  {
    name: 'form',
    description: '表单组件',
    attributes: [
      {
        name: 'report-submit',
        description: '是否返回 formId 用于发送模板消息',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'report-submit-timeout',
        description: '等待一段时间（毫秒数）以确认 formId 是否生效',
        type: 'number',
        defaultValue: '0'
      },
      {
        name: 'bindsubmit',
        description: '携带 form 中的数据触发 submit 事件，event.detail = {value : {"name": "value"}, formId: ""}',
        type: 'string'
      },
      {
        name: 'bindreset',
        description: '表单重置时会触发 reset 事件',
        type: 'string'
      },
      ...commonAttributes
    ]
  },
  {
    name: 'label',
    description: '标签组件，用来改进表单组件的可用性',
    attributes: [
      {
        name: 'for',
        description: '绑定控件的 id',
        type: 'string'
      },
      ...commonAttributes
    ]
  },
  {
    name: 'movable-area',
    description: 'movable-view 的可移动区域',
    attributes: [
      {
        name: 'scale-area',
        description: '当里面的movable-view设置为支持双指缩放时，设置此值可将缩放手势生效区域修改为整个movable-area',
        type: 'boolean',
        defaultValue: 'false'
      },
      ...commonAttributes
    ]
  },
  {
    name: 'movable-view',
    description: '可移动的视图容器，在页面中可以拖拽滑动',
    attributes: [
      {
        name: 'direction',
        description: 'movable-view的移动方向',
        type: 'string',
        defaultValue: 'none',
        values: ['all', 'vertical', 'horizontal', 'none']
      },
      {
        name: 'inertia',
        description: 'movable-view是否带有惯性',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'out-of-bounds',
        description: '超过可移动区域后，movable-view是否还可以移动',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'x',
        description: '定义x轴方向的偏移，如果x的值不在可移动范围内，会自动移动到可移动范围',
        type: 'number',
        defaultValue: '0'
      },
      {
        name: 'y',
        description: '定义y轴方向的偏移',
        type: 'number',
        defaultValue: '0'
      },
      {
        name: 'damping',
        description: '阻尼系数，用于控制x或y改变时的动画和过界回弹的动画，值越大移动越快',
        type: 'number',
        defaultValue: '20'
      },
      {
        name: 'friction',
        description: '摩擦系数，用于控制惯性滑动的动画，值越大摩擦力越大，滑动越快停止',
        type: 'number',
        defaultValue: '2'
      },
      {
        name: 'disabled',
        description: '是否禁用',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'scale',
        description: '是否支持双指缩放',
        type: 'boolean',
        defaultValue: 'false'
      },
      {
        name: 'scale-min',
        description: '最小缩放倍数',
        type: 'number',
        defaultValue: '0.5'
      },
      {
        name: 'scale-max',
        description: '最大缩放倍数',
        type: 'number',
        defaultValue: '10'
      },
      {
        name: 'scale-value',
        description: '缩放倍数',
        type: 'number',
        defaultValue: '1'
      },
      {
        name: 'animation',
        description: '是否使用动画',
        type: 'boolean',
        defaultValue: 'true'
      },
      {
        name: 'bindchange',
        description: '拖动过程中触发的事件，event.detail = {x, y, source}',
        type: 'string'
      },
      {
        name: 'bindscale',
        description: '缩放过程中触发的事件，event.detail = {x, y, scale}',
        type: 'string'
      },
      {
        name: 'htouchmove',
        description: '初次手指触摸后移动为横向的移动时触发，如果catch此事件，则意味着touchmove事件也被catch',
        type: 'string'
      },
      {
        name: 'vtouchmove',
        description: '初次手指触摸后移动为纵向的移动时触发，如果catch此事件，则意味着touchmove事件也被catch',
        type: 'string'
      },
      ...commonAttributes
    ]
  },
  {
    name: 'cover-view',
    description: '覆盖在原生组件之上的文本视图',
    attributes: [
      {
        name: 'scroll-top',
        description: '设置顶部滚动偏移量，仅在设置了 overflow-y: scroll 成为滚动元素后生效',
        type: 'number'
      },
      ...commonAttributes
    ]
  },
  {
    name: 'cover-image',
    description: '覆盖在原生组件之上的图片视图',
    attributes: [
      {
        name: 'src',
        description: '图标路径，支持临时路径、网络地址、云文件ID',
        type: 'string'
      },
      ...commonAttributes
    ]
  },
  {
    name: 'match-media',
    description: '媒体查询适配组件',
    attributes: [
      {
        name: 'min-width',
        description: '页面最小宽度（ px 为单位）',
        type: 'number'
      },
      {
        name: 'max-width',
        description: '页面最大宽度（ px 为单位）',
        type: 'number'
      },
      {
        name: 'width',
        description: '页面宽度（ px 为单位）',
        type: 'number'
      },
      {
        name: 'min-height',
        description: '页面最小高度（ px 为单位）',
        type: 'number'
      },
      {
        name: 'max-height',
        description: '页面最大高度（ px 为单位）',
        type: 'number'
      },
      {
        name: 'height',
        description: '页面高度（ px 为单位）',
        type: 'number'
      },
      {
        name: 'orientation',
        description: '屏幕方向',
        type: 'string',
        values: ['landscape', 'portrait']
      },
      ...commonAttributes
    ]
  }
];

export function getTagByName(name: string) {
  return wxmlTags.find(tag => tag.name === name.toLowerCase());
}

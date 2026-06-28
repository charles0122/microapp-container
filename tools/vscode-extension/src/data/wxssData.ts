import { WxssProperty } from '../types';

export const wxssProperties: WxssProperty[] = [
  {
    name: 'width',
    description: '设置元素的宽度',
    values: ['auto', '100%', '50%', '100px', '200rpx']
  },
  {
    name: 'height',
    description: '设置元素的高度',
    values: ['auto', '100%', '50%', '100px', '200rpx']
  },
  {
    name: 'min-width',
    description: '设置元素的最小宽度'
  },
  {
    name: 'min-height',
    description: '设置元素的最小高度'
  },
  {
    name: 'max-width',
    description: '设置元素的最大宽度'
  },
  {
    name: 'max-height',
    description: '设置元素的最大高度'
  },
  {
    name: 'margin',
    description: '在一个声明中设置所有外边距属性',
    values: ['0', 'auto', '10px', '20rpx']
  },
  {
    name: 'margin-top',
    description: '设置元素的上外边距'
  },
  {
    name: 'margin-right',
    description: '设置元素的右外边距'
  },
  {
    name: 'margin-bottom',
    description: '设置元素的下外边距'
  },
  {
    name: 'margin-left',
    description: '设置元素的左外边距'
  },
  {
    name: 'padding',
    description: '在一个声明中设置所有内边距属性',
    values: ['0', '10px', '20rpx']
  },
  {
    name: 'padding-top',
    description: '设置元素的上内边距'
  },
  {
    name: 'padding-right',
    description: '设置元素的右内边距'
  },
  {
    name: 'padding-bottom',
    description: '设置元素的下内边距'
  },
  {
    name: 'padding-left',
    description: '设置元素的左内边距'
  },
  {
    name: 'border',
    description: '在一个声明中设置所有的边框属性'
  },
  {
    name: 'border-width',
    description: '设置元素的四个边框的宽度'
  },
  {
    name: 'border-style',
    description: '设置元素的四个边框的样式',
    values: ['none', 'hidden', 'dotted', 'dashed', 'solid', 'double', 'groove', 'ridge', 'inset', 'outset']
  },
  {
    name: 'border-color',
    description: '设置元素的四个边框的颜色'
  },
  {
    name: 'border-top',
    description: '在一个声明中设置上边框的所有属性'
  },
  {
    name: 'border-right',
    description: '在一个声明中设置右边框的所有属性'
  },
  {
    name: 'border-bottom',
    description: '在一个声明中设置下边框的所有属性'
  },
  {
    name: 'border-left',
    description: '在一个声明中设置左边框的所有属性'
  },
  {
    name: 'border-radius',
    description: '设置边框的圆角',
    values: ['0', '50%', '10px', '20rpx']
  },
  {
    name: 'border-top-left-radius',
    description: '设置左上角的圆角'
  },
  {
    name: 'border-top-right-radius',
    description: '设置右上角的圆角'
  },
  {
    name: 'border-bottom-right-radius',
    description: '设置右下角的圆角'
  },
  {
    name: 'border-bottom-left-radius',
    description: '设置左下角的圆角'
  },
  {
    name: 'background',
    description: '在一个声明中设置所有的背景属性'
  },
  {
    name: 'background-color',
    description: '设置元素的背景颜色',
    values: ['transparent', '#ffffff', '#000000', 'red', 'green', 'blue']
  },
  {
    name: 'background-image',
    description: '设置元素的背景图像'
  },
  {
    name: 'background-repeat',
    description: '设置是否及如何重复背景图像',
    values: ['repeat', 'repeat-x', 'repeat-y', 'no-repeat']
  },
  {
    name: 'background-size',
    description: '设置背景图片的尺寸',
    values: ['auto', 'cover', 'contain', '100%']
  },
  {
    name: 'background-position',
    description: '设置背景图像的起始位置',
    values: ['left top', 'left center', 'left bottom', 'right top', 'right center', 'right bottom', 'center top', 'center center', 'center bottom']
  },
  {
    name: 'color',
    description: '设置文本的颜色',
    values: ['#000000', '#333333', '#666666', '#999999', '#ffffff', 'red', 'green', 'blue']
  },
  {
    name: 'font-size',
    description: '设置文本的字体大小',
    values: ['12px', '14px', '16px', '18px', '20px', '24px', '28rpx', '32rpx']
  },
  {
    name: 'font-weight',
    description: '设置字体的粗细',
    values: ['normal', 'bold', 'bolder', 'lighter', '100', '200', '300', '400', '500', '600', '700', '800', '900']
  },
  {
    name: 'font-style',
    description: '设置字体样式',
    values: ['normal', 'italic', 'oblique']
  },
  {
    name: 'font-family',
    description: '设置文本的字体系列'
  },
  {
    name: 'line-height',
    description: '设置行高',
    values: ['1', '1.2', '1.5', '1.8', '2']
  },
  {
    name: 'text-align',
    description: '规定元素中的文本的水平对齐方式',
    values: ['left', 'right', 'center', 'justify']
  },
  {
    name: 'text-decoration',
    description: '规定添加到文本的装饰',
    values: ['none', 'underline', 'overline', 'line-through']
  },
  {
    name: 'text-indent',
    description: '规定文本块中首行文本的缩进'
  },
  {
    name: 'text-overflow',
    description: '规定当文本溢出包含元素时发生的事情',
    values: ['clip', 'ellipsis']
  },
  {
    name: 'white-space',
    description: '规定元素中空白的处理方式',
    values: ['normal', 'pre', 'nowrap', 'pre-wrap', 'pre-line']
  },
  {
    name: 'word-break',
    description: '规定自动换行的处理方式',
    values: ['normal', 'break-all', 'keep-all']
  },
  {
    name: 'display',
    description: '规定元素应该生成的框的类型',
    values: ['none', 'block', 'inline', 'inline-block', 'flex', 'inline-flex', 'grid']
  },
  {
    name: 'visibility',
    description: '规定元素是否可见',
    values: ['visible', 'hidden', 'collapse']
  },
  {
    name: 'opacity',
    description: '设置元素的不透明级别',
    values: ['0', '0.5', '1']
  },
  {
    name: 'overflow',
    description: '规定当内容溢出元素框时发生的事情',
    values: ['visible', 'hidden', 'scroll', 'auto']
  },
  {
    name: 'overflow-x',
    description: '规定是否对内容的左/右边缘进行裁剪',
    values: ['visible', 'hidden', 'scroll', 'auto']
  },
  {
    name: 'overflow-y',
    description: '规定是否对内容的上/下边缘进行裁剪',
    values: ['visible', 'hidden', 'scroll', 'auto']
  },
  {
    name: 'position',
    description: '规定元素的定位类型',
    values: ['static', 'relative', 'absolute', 'fixed', 'sticky']
  },
  {
    name: 'top',
    description: '设置定位元素的上偏移'
  },
  {
    name: 'right',
    description: '设置定位元素的右偏移'
  },
  {
    name: 'bottom',
    description: '设置定位元素的下偏移'
  },
  {
    name: 'left',
    description: '设置定位元素的左偏移'
  },
  {
    name: 'z-index',
    description: '设置元素的堆叠顺序',
    values: ['auto', '0', '1', '10', '100']
  },
  {
    name: 'float',
    description: '规定框是否应该浮动',
    values: ['left', 'right', 'none']
  },
  {
    name: 'clear',
    description: '规定元素的哪一侧不允许其他浮动元素',
    values: ['left', 'right', 'both', 'none']
  },
  {
    name: 'flex',
    description: '在一个声明中设置flex属性'
  },
  {
    name: 'flex-direction',
    description: '规定灵活项目的方向',
    values: ['row', 'row-reverse', 'column', 'column-reverse']
  },
  {
    name: 'flex-wrap',
    description: '规定灵活项目是否拆行或拆列',
    values: ['nowrap', 'wrap', 'wrap-reverse']
  },
  {
    name: 'flex-flow',
    description: '在一个声明中设置flex-direction和flex-wrap'
  },
  {
    name: 'justify-content',
    description: '设置或检索弹性盒子元素在主轴（横轴）方向上的对齐方式',
    values: ['flex-start', 'flex-end', 'center', 'space-between', 'space-around', 'space-evenly']
  },
  {
    name: 'align-items',
    description: '定义flex子项在flex容器的当前行的侧轴（纵轴）方向上的对齐方式',
    values: ['flex-start', 'flex-end', 'center', 'baseline', 'stretch']
  },
  {
    name: 'align-content',
    description: '在弹性容器内的各项没有占用交叉轴上所有可用的空间时对齐容器内的各项（垂直）',
    values: ['flex-start', 'flex-end', 'center', 'space-between', 'space-around', 'stretch']
  },
  {
    name: 'flex-grow',
    description: '规定项目将相对于其他灵活的项目进行扩展的量'
  },
  {
    name: 'flex-shrink',
    description: '规定项目将相对于其他灵活的项目进行收缩的量'
  },
  {
    name: 'flex-basis',
    description: '规定灵活项目的初始长度'
  },
  {
    name: 'align-self',
    description: '定义flex子项单独在侧轴（纵轴）方向上的对齐方式',
    values: ['auto', 'flex-start', 'flex-end', 'center', 'baseline', 'stretch']
  },
  {
    name: 'order',
    description: '设置或检索弹性盒模型对象的子元素出现的順序'
  },
  {
    name: 'box-shadow',
    description: '向框添加一个或多个阴影'
  },
  {
    name: 'text-shadow',
    description: '向文本添加一个或多个阴影'
  },
  {
    name: 'transform',
    description: '向元素应用 2D 或 3D 转换'
  },
  {
    name: 'transform-origin',
    description: '设置转换元素的位置'
  },
  {
    name: 'transition',
    description: '在一个声明中设置过渡效果'
  },
  {
    name: 'transition-property',
    description: '规定设置过渡效果的 CSS 属性的名称'
  },
  {
    name: 'transition-duration',
    description: '规定完成过渡效果需要多少秒或毫秒'
  },
  {
    name: 'transition-timing-function',
    description: '规定速度效果的速度曲线',
    values: ['linear', 'ease', 'ease-in', 'ease-out', 'ease-in-out']
  },
  {
    name: 'transition-delay',
    description: '定义过渡效果何时开始'
  },
  {
    name: 'animation',
    description: '在一个声明中设置动画属性'
  },
  {
    name: 'animation-name',
    description: '规定 @keyframes 动画的名称'
  },
  {
    name: 'animation-duration',
    description: '规定动画完成一个周期所花费的秒或毫秒'
  },
  {
    name: 'animation-timing-function',
    description: '规定动画的速度曲线',
    values: ['linear', 'ease', 'ease-in', 'ease-out', 'ease-in-out']
  },
  {
    name: 'animation-delay',
    description: '规定动画何时开始'
  },
  {
    name: 'animation-iteration-count',
    description: '规定动画被播放的次数',
    values: ['1', 'infinite']
  },
  {
    name: 'animation-direction',
    description: '规定动画是否在下一周期逆向地播放',
    values: ['normal', 'reverse', 'alternate', 'alternate-reverse']
  },
  {
    name: 'animation-play-state',
    description: '规定动画是否正在运行或暂停',
    values: ['running', 'paused']
  },
  {
    name: 'animation-fill-mode',
    description: '规定对象动画时间之外的状态',
    values: ['none', 'forwards', 'backwards', 'both']
  },
  {
    name: 'box-sizing',
    description: '规定应该如何计算元素的总宽度和总高度',
    values: ['content-box', 'border-box']
  },
  {
    name: 'pointer-events',
    description: '设置元素是否对鼠标事件做出反应',
    values: ['auto', 'none']
  },
  {
    name: 'user-select',
    description: '设置是否允许用户选中文本',
    values: ['auto', 'none', 'text', 'all']
  }
];

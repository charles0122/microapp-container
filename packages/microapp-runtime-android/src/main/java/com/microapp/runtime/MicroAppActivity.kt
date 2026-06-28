package com.microapp.runtime

import android.os.Bundle
import androidx.appcompat.app.AppCompatActivity
import com.microapp.runtime.rendering.WxmlParser
import com.microapp.runtime.rendering.StyleParser
import com.microapp.runtime.runtime.AppContext
import com.microapp.runtime.runtime.PageContext
import com.microapp.runtime.view.MpPageRenderer

/**
 * MicroApp Activity
 */
class MicroAppActivity : AppCompatActivity() {

    private var appContext: AppContext? = null
    private var pageContext: PageContext? = null
    private var pageRenderer: MpPageRenderer? = null

    private var pagePath: String = ""
    private var wxml: String = ""
    private var wxss: String = ""

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // 获取页面路径
        pagePath = intent.getStringExtra("page_path") ?: ""

        // 初始化上下文
        appContext = AppContext(this)

        // 加载页面资源
        loadPageResources()

        // 创建页面上下文
        pageContext = appContext?.createPageContext(pagePath)

        // 创建页面渲染器
        pageRenderer = pageContext?.let {
            MpPageRenderer(this, it, wxml, wxss)
        }

        pageRenderer?.let {
            setContentView(it)
        }
    }

    private fun loadPageResources() {
        // TODO: 从资源文件或远程加载 WXML 和 WXSS
        // 这里使用示例数据
        wxml = """
            <view class="container">
                <text class="title">Hello MicroApp</text>
                <button bindtap="onTap">Click Me</button>
            </view>
        """.trimIndent()

        wxss = """
            .container {
                display: flex;
                flex-direction: column;
                align-items: center;
                padding: 20px;
            }
            .title {
                font-size: 24px;
                color: #333;
                margin-bottom: 20px;
            }
        """.trimIndent()
    }

    override fun onDestroy() {
        super.onDestroy()
        pageRenderer = null
        pageContext = null
        appContext = null
    }
}
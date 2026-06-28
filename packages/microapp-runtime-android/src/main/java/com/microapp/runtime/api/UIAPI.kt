package com.microapp.runtime.api

import android.app.Activity
import android.content.Context
import android.os.Handler
import android.os.Looper
import android.view.View
import android.widget.Toast

/**
 * UI API
 */
class UIAPI(private val context: Context) {

    private val handler = Handler(Looper.getMainLooper())

    /**
     * 显示 Toast
     */
    fun showToast(message: String, duration: Int = Toast.LENGTH_SHORT) {
        handler.post {
            Toast.makeText(context, message, duration).show()
        }
    }

    /**
     * 显示 Loading
     */
    fun showLoading(title: String = "加载中", mask: Boolean = false) {
        handler.post {
            // TODO: 显示 loading 弹窗
        }
    }

    /**
     * 隐藏 Loading
     */
    fun hideLoading() {
        handler.post {
            // TODO: 隐藏 loading 弹窗
        }
    }

    /**
     * 显示 Modal 弹窗
     */
    fun showModal(
        title: String,
        content: String,
        confirmText: String = "确定",
        cancelText: String = "取消",
        callback: ((Boolean) -> Unit)? = null
    ) {
        handler.post {
            // TODO: 显示确认弹窗
        }
    }

    /**
     * 显示 ActionSheet
     */
    fun showActionSheet(
        itemList: List<String>,
        callback: ((Int) -> Unit)? = null
    ) {
        handler.post {
            // TODO: 显示底部操作菜单
        }
    }

    /**
     * 设置页面标题
     */
    fun setNavigationBarTitle(title: String) {
        handler.post {
            // TODO: 设置页面标题
            if (context is Activity) {
                context.title = title
            }
        }
    }

    /**
     * 设置页面导航栏颜色
     */
    fun setNavigationBarColor(color: Int) {
        handler.post {
            // TODO: 设置导航栏颜色
        }
    }

    /**
     * 获取设备信息
     */
    fun getDeviceInfo(): Map<String, Any> {
        return mapOf(
            "brand" to android.os.Build.BRAND,
            "model" to android.os.Build.MODEL,
            "system" to "Android ${android.os.Build.VERSION.RELEASE}",
            "platform" to "android"
        )
    }

    /**
     * 获取屏幕像素信息
     */
    fun getScreenInfo(): Map<String, Int> {
        val displayMetrics = context.resources.displayMetrics
        return mapOf(
            "width" to displayMetrics.widthPixels,
            "height" to displayMetrics.heightPixels,
            "pixelRatio" to displayMetrics.density
        )
    }

    /**
     * 动态设置 View 显示/隐藏
     */
    fun setViewVisible(view: View, visible: Boolean) {
        handler.post {
            view.visibility = if (visible) View.VISIBLE else View.GONE
        }
    }
}
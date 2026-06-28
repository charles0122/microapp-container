package com.microapp.runtime.view

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Color
import android.util.AttributeSet
import android.widget.ImageView
import com.microapp.runtime.api.NetworkAPI
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.net.URL

/**
 * Image 组件
 */
class MpImageView @JvmOverloads constructor(
    context: Context,
    attrs: AttributeSet? = null,
    defStyleAttr: Int = 0
) : ImageView(context, attrs, defStyleAttr) {

    private var src: String? = null
    private var defaultImage: Bitmap? = null
    private var errorImage: Bitmap? = null
    private var loadCallback: ((Boolean) -> Unit)? = null

    init {
        layoutParams = LayoutParams(
            LayoutParams.WRAP_CONTENT,
            LayoutParams.WRAP_CONTENT
        )
        scaleType = ScaleType.FIT_CENTER
    }

    /**
     * 设置图片源
     */
    fun setImageSrc(src: String?) {
        this.src = src
        if (src.isNullOrEmpty()) {
            setImageBitmap(null)
            return
        }

        when {
            src.startsWith("http://") || src.startsWith("https://") -> {
                loadFromNetwork(src)
            }
            src.startsWith("/") || src.startsWith("file://") -> {
                loadFromLocal(src)
            }
            else -> {
                loadFromAsset(src)
            }
        }
    }

    /**
     * 从网络加载图片
     */
    private fun loadFromNetwork(url: String) {
        CoroutineScope(Dispatchers.Main).launch {
            try {
                val bitmap = withContext(Dispatchers.IO) {
                    val connection = URL(url).openConnection()
                    connection.doInput = true
                    connection.connect()
                    BitmapFactory.decodeStream(connection.getInputStream())
                }
                setImageBitmap(bitmap)
                loadCallback?.invoke(true)
            } catch (e: Exception) {
                setImageBitmap(errorImage)
                loadCallback?.invoke(false)
            }
        }
    }

    /**
     * 从本地加载图片
     */
    private fun loadFromLocal(path: String) {
        try {
            val filePath = if (path.startsWith("file://")) {
                path.removePrefix("file://")
            } else {
                path
            }
            val bitmap = BitmapFactory.decodeFile(filePath)
            setImageBitmap(bitmap)
            loadCallback?.invoke(bitmap != null)
        } catch (e: Exception) {
            setImageBitmap(errorImage)
            loadCallback?.invoke(false)
        }
    }

    /**
     * 从 Asset 加载图片
     */
    private fun loadFromAsset(assetPath: String) {
        try {
            val bitmap = BitmapFactory.decodeStream(
                context.assets.open(assetPath)
            )
            setImageBitmap(bitmap)
            loadCallback?.invoke(true)
        } catch (e: Exception) {
            setImageBitmap(errorImage)
            loadCallback?.invoke(false)
        }
    }

    /**
     * 设置默认图片
     */
    fun setDefaultImage(bitmap: Bitmap?) {
        defaultImage = bitmap
        if (src.isNullOrEmpty()) {
            setImageBitmap(defaultImage)
        }
    }

    /**
     * 设置错误图片
     */
    fun setErrorImage(bitmap: Bitmap?) {
        errorImage = bitmap
    }

    /**
     * 设置加载完成回调
     */
    fun setLoadCallback(callback: (Boolean) -> Unit) {
        loadCallback = callback
    }

    /**
     * 设置图片填充模式
     */
    fun setImageMode(mode: String) {
        scaleType = when (mode) {
            "scaleToFill" -> ScaleType.FIT_XY
            "aspectFit" -> ScaleType.FIT_CENTER
            "aspectFill" -> ScaleType.CENTER_CROP
            "widthFix" -> ScaleType.FIT_XY
            else -> ScaleType.FIT_CENTER
        }
    }
}
package com.microapp

import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.view.View
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.ProgressBar
import android.widget.TextView
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import androidx.fragment.app.Fragment
import androidx.fragment.app.FragmentActivity
import androidx.viewpager2.adapter.FragmentStateAdapter
import androidx.viewpager2.widget.ViewPager2
import com.google.android.material.tabs.TabLayout
import com.google.android.material.tabs.TabLayoutMediator
import com.microapp.sdk.MicroAppSDK
import com.microapp.sdk.MicroAppRuntime
import com.microapp.sdk.R
import com.microapp.sdk.databinding.ActivityMicroAppletContainerBinding
import com.microapp.sdk.manager.StorageManager
import com.microapp.sdk.model.AppletInfo
import com.microapp.sdk.util.Logger
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

class MicroAppletContainerActivity : AppCompatActivity() {

    private lateinit var binding: ActivityMicroAppletContainerBinding
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)

    private var appletId: String? = null
    private var appletVersion: String? = null
    private var query: Map<String, String>? = null
    private var scene: Int? = null

    private var runtime: MicroAppRuntime? = null
    private var appletInfo: AppletInfo? = null

    private val loadingView: View by lazy {
        layoutInflater.inflate(R.layout.view_loading, binding.container, false)
    }

    private val errorView: View by lazy {
        layoutInflater.inflate(R.layout.view_error, binding.container, false)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityMicroAppletContainerBinding.inflate(layoutInflater)
        setContentView(binding.root)

        parseIntent()
        initViews()
        launchApplet()
    }

    private fun parseIntent() {
        appletId = intent.getStringExtra(EXTRA_APPLET_ID)
        appletVersion = intent.getStringExtra(EXTRA_APPLET_VERSION)
        query = intent.getStringArrayListExtra(EXTRA_QUERY)?.associate { it }
        scene = intent.getIntExtra(EXTRA_SCENE, -1).takeIf { it != -1 }

        Logger.i("MicroAppletContainer", "Parsed intent: appletId=$appletId, version=$appletVersion")
    }

    private fun initViews() {
        binding.toolbar.setNavigationOnClickListener {
            onBackPressedDispatcher.onBackPressed()
        }

        binding.errorRetryButton.setOnClickListener {
            launchApplet()
        }
    }

    private fun launchApplet() {
        val id = appletId ?: run {
            showError("小程序ID不能为空")
            return
        }

        showLoading()

        scope.launch {
            try {
                val info = MicroAppSDK.launchApplet(id, appletVersion, query, scene)
                appletInfo = info

                if (info.tabBar != null) {
                    setupTabBar(info)
                } else {
                    setupNormalView(info)
                }

                showContent()
            } catch (e: Exception) {
                Logger.e("MicroAppletContainer", "Failed to launch applet", e)
                showError(e.message ?: "加载失败")
            }
        }
    }

    private fun setupTabBar(appletInfo: AppletInfo) {
        val tabBarConfig = appletInfo.tabBar ?: return

        binding.tabLayout.visibility = View.VISIBLE
        binding.tabLayout.removeAllTabs()

        tabBarConfig.list.forEachIndexed { index, item ->
            binding.tabLayout.addTab(
                binding.tabLayout.newTab().setText(item.text)
            )
        }

        binding.viewPager.visibility = View.VISIBLE

        val pagerAdapter = TodoPagerAdapter(this, appletInfo)
        binding.viewPager.adapter = pagerAdapter

        TabLayoutMediator(binding.tabLayout, binding.viewPager) { tab, position ->
            tab.text = tabBarConfig.list[position].text
        }.attach()

        binding.toolbar.title = appletInfo.window.navigationBarTitle
    }

    private fun setupNormalView(appletInfo: AppletInfo) {
        binding.tabLayout.visibility = View.GONE
        binding.viewPager.visibility = View.GONE

        binding.toolbar.title = appletInfo.window.navigationBarTitle
    }

    private fun showLoading() {
        binding.container.removeAllViews()
        binding.container.addView(loadingView)
        binding.errorView.visibility = View.GONE
    }

    private fun showError(message: String) {
        binding.container.removeAllViews()
        binding.container.addView(errorView)
        binding.errorMessage.text = message
    }

    private fun showContent() {
        binding.container.removeAllViews()

        val contentView = layoutInflater.inflate(R.layout.view_applet_content, binding.container, true)
        binding.errorView.visibility = View.GONE
    }

    override fun onDestroy() {
        super.onDestroy()
        scope.cancel()

        scope.launch {
            try {
                MicroAppSDK.closeApplet()
            } catch (e: Exception) {
                Logger.e("MicroAppletContainer", "Error closing applet", e)
            }
        }

        runtime?.stop()
    }

    fun getAppletId(): String? = appletId

    fun getStorageManager(): StorageManager = StorageManager

    inner class TodoPagerAdapter(
        activity: FragmentActivity,
        private val appletInfo: AppletInfo
    ) : FragmentStateAdapter(activity) {

        override fun getItemCount(): Int = appletInfo.tabBar?.list?.size ?: 1

        override fun createFragment(position: Int): Fragment {
            return when (position) {
                0 -> TodoListFragment()
                1 -> StatsFragment()
                2 -> MineFragment()
                else -> TodoListFragment()
            }
        }
    }

    companion object {
        const val EXTRA_APPLET_ID = "applet_id"
        const val EXTRA_APPLET_VERSION = "applet_version"
        const val EXTRA_QUERY = "query"
        const val EXTRA_SCENE = "scene"

        fun createIntent(
            context: Context,
            appletId: String,
            version: String? = null,
            query: Map<String, String>? = null,
            scene: Int? = null
        ): Intent {
            return Intent(context, MicroAppletContainerActivity::class.java).apply {
                putExtra(EXTRA_APPLET_ID, appletId)
                version?.let { putExtra(EXTRA_APPLET_VERSION, it) }
                query?.let { putStringArrayListExtra(EXTRA_QUERY, ArrayList(it.entries.map { entry -> "${entry.key}=${entry.value}" })) }
                scene?.let { putExtra(EXTRA_SCENE, it) }
            }
        }
    }
}
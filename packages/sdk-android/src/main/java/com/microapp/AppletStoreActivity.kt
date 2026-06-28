package com.microapp

import android.content.Intent
import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.BaseAdapter
import android.widget.Button
import android.widget.EditText
import android.widget.GridView
import android.widget.ImageView
import android.widget.TextView
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import androidx.appcompat.widget.SearchView
import com.microapp.sdk.databinding.ActivityAppletStoreBinding
import com.microapp.sdk.model.AppletInfo

class AppletStoreActivity : AppCompatActivity() {

    private lateinit var binding: ActivityAppletStoreBinding

    private val applets = mutableListOf<AppletInfo>()
    private lateinit var adapter: AppletAdapter

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityAppletStoreBinding.inflate(layoutInflater)
        setContentView(binding.root)

        initViews()
        loadApplets()
    }

    private fun initViews() {
        setSupportActionBar(binding.toolbar)
        supportActionBar?.setDisplayHomeAsUpEnabled(true)
        binding.toolbar.setNavigationOnClickListener {
            finish()
        }

        adapter = AppletAdapter()
        binding.appletGrid.adapter = adapter

        binding.searchView.setOnQueryTextListener(object : SearchView.OnQueryTextListener {
            override fun onQueryTextSubmit(query: String?): Boolean {
                query?.let { searchApplets(it) }
                return true
            }

            override fun onQueryTextChange(newText: String?): Boolean {
                newText?.let { searchApplets(it) }
                return true
            }
        })

        binding.appletGrid.setOnItemClickListener { _, _, position, _ ->
            val applet = applets[position]
            launchApplet(applet)
        }
    }

    private fun loadApplets() {
        applets.clear()

        applets.add(
            AppletInfo(
                id = "todo",
                name = "Todo小程序",
                version = "1.0.0",
                description = "待办事项管理",
                icon = "",
                mainScript = "",
                pages = listOf("pages/index/index"),
                mainPage = "pages/index/index"
            )
        )

        applets.add(
            AppletInfo(
                id = "demo",
                name = "示例小程序",
                version = "1.0.0",
                description = "SDK示例",
                icon = "",
                mainScript = "",
                pages = listOf("pages/index/index"),
                mainPage = "pages/index/index"
            )
        )

        applets.add(
            AppletInfo(
                id = "weather",
                name = "天气小程序",
                version = "1.0.0",
                description = "查询天气",
                icon = "",
                mainScript = "",
                pages = listOf("pages/index/index"),
                mainPage = "pages/index/index"
            )
        )

        applets.add(
            AppletInfo(
                id = "news",
                name = "新闻小程序",
                version = "1.0.0",
                description = "最新资讯",
                icon = "",
                mainScript = "",
                pages = listOf("pages/index/index"),
                mainPage = "pages/index/index"
            )
        )

        applets.add(
            AppletInfo(
                id = "calculator",
                name = "计算器小程序",
                version = "1.0.0",
                description = "简单计算",
                icon = "",
                mainScript = "",
                pages = listOf("pages/index/index"),
                mainPage = "pages/index/index"
            )
        )

        applets.add(
            AppletInfo(
                id = "timer",
                name = "计时器小程序",
                version = "1.0.0",
                description = "倒计时工具",
                icon = "",
                mainScript = "",
                pages = listOf("pages/index/index"),
                mainPage = "pages/index/index"
            )
        )

        adapter.notifyDataSetChanged()
    }

    private fun searchApplets(query: String) {
        if (query.isEmpty()) {
            loadApplets()
            return
        }

        val filteredApplets = applets.filter {
            it.name.contains(query, ignoreCase = true) ||
            it.description.contains(query, ignoreCase = true) ||
            it.id.contains(query, ignoreCase = true)
        }

        applets.clear()
        applets.addAll(filteredApplets)
        adapter.notifyDataSetChanged()
    }

    private fun launchApplet(applet: AppletInfo) {
        val intent = MicroAppletContainerActivity.createIntent(this, applet.id, applet.version)
        startActivity(intent)
    }

    inner class AppletAdapter : BaseAdapter() {

        override fun getCount(): Int = applets.size

        override fun getItem(position: Int): AppletInfo = applets[position]

        override fun getItemId(position: Int): Long = position.toLong()

        override fun getView(position: Int, convertView: View?, parent: ViewGroup): View {
            val view = convertView ?: layoutInflater.inflate(R.layout.item_applet, parent, false)
            val applet = getItem(position)

            val iconView = view.findViewById<ImageView>(R.id.applet_icon)
            val nameText = view.findViewById<TextView>(R.id.applet_name)
            val descText = view.findViewById<TextView>(R.id.applet_description)

            nameText.text = applet.name
            descText.text = applet.description
            iconView.setImageResource(R.drawable.ic_applet_default)

            return view
        }
    }
}
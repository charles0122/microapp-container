package com.microapp.demo.ui.store

import android.content.Intent
import android.os.Bundle
import android.text.Editable
import android.text.TextWatcher
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.view.inputmethod.EditorInfo
import androidx.fragment.app.Fragment
import androidx.recyclerview.widget.LinearLayoutManager
import com.microapp.demo.databinding.FragmentStoreBinding
import com.microapp.sdk.MicroAppletContainerActivity

class StoreFragment : Fragment() {

    private var _binding: FragmentStoreBinding? = null
    private val binding get() = _binding!!

    private lateinit var categoryAdapter: CategoryAdapter
    private lateinit var appletAdapter: AppletAdapter

    private val categories = listOf(
        "全部", "工具", "生活", "娱乐", "社交", "教育", "购物", "游戏"
    )

    private val allApplets = listOf(
        AppletItem("todo_app", "待办清单", "高效管理你的每日任务", "工具", com.microapp.demo.R.drawable.ic_checklist),
        AppletItem("weather_app", "天气预报", "实时天气与未来预报", "生活", com.microapp.demo.R.drawable.ic_weather),
        AppletItem("calculator_app", "计算器", "科学计算器，支持复杂运算", "工具", com.microapp.demo.R.drawable.ic_calculator),
        AppletItem("notes_app", "便签笔记", "快速记录灵感和想法", "工具", com.microapp.demo.R.drawable.ic_notes),
        AppletItem("news_app", "新闻资讯", "每日热点新闻推送", "生活", com.microapp.demo.R.drawable.ic_apps),
        AppletItem("music_app", "音乐播放器", "海量音乐随心听", "娱乐", com.microapp.demo.R.drawable.ic_apps),
        AppletItem("game_app", "休闲小游戏", "打发时间的好选择", "游戏", com.microapp.demo.R.drawable.ic_apps),
        AppletItem("shop_app", "在线商城", "精选好物等你来", "购物", com.microapp.demo.R.drawable.ic_store)
    )

    private var currentCategory = "全部"
    private var searchQuery = ""

    override fun onCreateView(
        inflater: LayoutInflater,
        container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View {
        _binding = FragmentStoreBinding.inflate(inflater, container, false)
        return binding.root
    }

    override fun onViewCreated(view: View, savedInstanceState: Bundle?) {
        super.onViewCreated(view, savedInstanceState)
        
        setupSearchBar()
        setupCategoryRecyclerView()
        setupAppletRecyclerView()
        filterApplets()
    }
    
    private fun setupSearchBar() {
        binding.searchEditText.addTextChangedListener(object : TextWatcher {
            override fun beforeTextChanged(s: CharSequence?, start: Int, count: Int, after: Int) {}
            
            override fun onTextChanged(s: CharSequence?, start: Int, before: Int, count: Int) {
                searchQuery = s?.toString() ?: ""
                filterApplets()
            }
            
            override fun afterTextChanged(s: Editable?) {}
        })
        
        binding.searchEditText.setOnEditorActionListener { _, actionId, _ ->
            if (actionId == EditorInfo.IME_ACTION_SEARCH) {
                searchQuery = binding.searchEditText.text?.toString() ?: ""
                filterApplets()
                true
            } else {
                false
            }
        }
    }

    private fun setupCategoryRecyclerView() {
        categoryAdapter = CategoryAdapter(categories) { category ->
            currentCategory = category
            filterApplets()
        }
        
        binding.categoryRecyclerView.apply {
            layoutManager = LinearLayoutManager(context, LinearLayoutManager.HORIZONTAL, false)
            adapter = categoryAdapter
        }
    }

    private fun setupAppletRecyclerView() {
        appletAdapter = AppletAdapter(emptyList()) { appletId ->
            openApplet(appletId)
        }
        
        binding.appletRecyclerView.apply {
            layoutManager = LinearLayoutManager(context)
            adapter = appletAdapter
        }
    }

    private fun filterApplets() {
        var filteredList = if (currentCategory == "全部") {
            allApplets
        } else {
            allApplets.filter { it.category == currentCategory }
        }
        
        if (searchQuery.isNotEmpty()) {
            filteredList = filteredList.filter {
                it.name.contains(searchQuery, ignoreCase = true) ||
                        it.description.contains(searchQuery, ignoreCase = true)
            }
        }
        
        appletAdapter.updateData(filteredList)
    }

    private fun openApplet(appletId: String) {
        try {
            val intent = MicroAppletContainerActivity.createIntent(
                context = requireContext(),
                appletId = appletId
            )
            startActivity(intent)
        } catch (e: Exception) {
            android.widget.Toast.makeText(
                requireContext(),
                "小程序加载中，请稍后再试",
                android.widget.Toast.LENGTH_SHORT
            ).show()
        }
    }

    override fun onDestroyView() {
        super.onDestroyView()
        _binding = null
    }

    data class AppletItem(
        val appletId: String,
        val name: String,
        val description: String,
        val category: String,
        val iconRes: Int
    )
}

package com.microapp.demo.ui.home

import android.content.Intent
import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import androidx.fragment.app.Fragment
import androidx.recyclerview.widget.LinearLayoutManager
import com.microapp.demo.databinding.FragmentHomeBinding
import com.microapp.demo.ui.store.StoreFragment
import com.microapp.sdk.MicroAppletContainerActivity

class HomeFragment : Fragment() {

    private var _binding: FragmentHomeBinding? = null
    private val binding get() = _binding!!

    private lateinit var quickEntryAdapter: QuickEntryAdapter
    private lateinit var recentAppletAdapter: RecentAppletAdapter

    override fun onCreateView(
        inflater: LayoutInflater,
        container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View {
        _binding = FragmentHomeBinding.inflate(inflater, container, false)
        return binding.root
    }

    override fun onViewCreated(view: View, savedInstanceState: Bundle?) {
        super.onViewCreated(view, savedInstanceState)
        
        setupQuickEntry()
        setupRecentApplets()
        setupClickListeners()
    }

    private fun setupQuickEntry() {
        val quickEntries = listOf(
            QuickEntryItem("待办清单", com.microapp.demo.R.drawable.ic_checklist, "todo_app"),
            QuickEntryItem("天气预报", com.microapp.demo.R.drawable.ic_weather, "weather_app"),
            QuickEntryItem("计算器", com.microapp.demo.R.drawable.ic_calculator, "calculator_app"),
            QuickEntryItem("便签笔记", com.microapp.demo.R.drawable.ic_notes, "notes_app")
        )
        
        quickEntryAdapter = QuickEntryAdapter(quickEntries) { appletId ->
            openApplet(appletId)
        }
        
        binding.quickEntryRecyclerView.apply {
            layoutManager = LinearLayoutManager(context, LinearLayoutManager.HORIZONTAL, false)
            adapter = quickEntryAdapter
        }
    }

    private fun setupRecentApplets() {
        val recentApplets = listOf(
            AppletItem("todo_app", "待办清单", "高效管理你的每日任务", com.microapp.demo.R.drawable.ic_checklist),
            AppletItem("weather_app", "天气预报", "实时天气与未来预报", com.microapp.demo.R.drawable.ic_weather)
        )
        
        recentAppletAdapter = RecentAppletAdapter(recentApplets) { appletId ->
            openApplet(appletId)
        }
        
        binding.recentRecyclerView.apply {
            layoutManager = LinearLayoutManager(context, LinearLayoutManager.HORIZONTAL, false)
            adapter = recentAppletAdapter
        }
    }

    private fun setupClickListeners() {
        binding.storeEntryCard.setOnClickListener {
            navigateToStore()
        }
        
        binding.viewAllRecent.setOnClickListener {
            navigateToStore()
        }
    }
    
    private fun navigateToStore() {
        activity?.findViewById<com.google.android.material.bottomnavigation.BottomNavigationView>(
            com.microapp.demo.R.id.bottomNavigation
        )?.selectedItemId = com.microapp.demo.R.id.navigation_store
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

    data class QuickEntryItem(
        val name: String,
        val iconRes: Int,
        val appletId: String
    )

    data class AppletItem(
        val appletId: String,
        val name: String,
        val description: String,
        val iconRes: Int
    )
}

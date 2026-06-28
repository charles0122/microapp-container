package com.microapp

import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.TextView
import androidx.fragment.app.Fragment
import com.microapp.sdk.manager.StorageManager

class StatsFragment : Fragment() {

    private lateinit var totalCountText: TextView
    private lateinit var completedCountText: TextView
    private lateinit var pendingCountText: TextView
    private lateinit var completionRateText: TextView

    private val appletId: String
        get() = (activity as? MicroAppletContainerActivity)?.getAppletId() ?: "todo"

    override fun onCreateView(
        inflater: LayoutInflater,
        container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View? {
        return inflater.inflate(R.layout.fragment_stats, container, false)
    }

    override fun onViewCreated(view: View, savedInstanceState: Bundle?) {
        super.onViewCreated(view, savedInstanceState)

        totalCountText = view.findViewById(R.id.stats_total_count)
        completedCountText = view.findViewById(R.id.stats_completed_count)
        pendingCountText = view.findViewById(R.id.stats_pending_count)
        completionRateText = view.findViewById(R.id.stats_completion_rate)
    }

    override fun onResume() {
        super.onResume()
        loadStats()
    }

    private fun loadStats() {
        try {
            val todosJson = StorageManager.getSync<String>(requireContext(), appletId, "todos")
            var totalCount = 0
            var completedCount = 0

            if (!todosJson.isNullOrEmpty()) {
                val jsonArray = org.json.JSONArray(todosJson)
                totalCount = jsonArray.length()

                for (i in 0 until jsonArray.length()) {
                    val obj = jsonArray.getJSONObject(i)
                    if (obj.optBoolean("completed", false)) {
                        completedCount++
                    }
                }
            }

            val pendingCount = totalCount - completedCount
            val completionRate = if (totalCount > 0) {
                (completedCount * 100.0 / totalCount).toInt()
            } else {
                0
            }

            totalCountText.text = totalCount.toString()
            completedCountText.text = completedCount.toString()
            pendingCountText.text = pendingCount.toString()
            completionRateText.text = "${completionRate}%"
        } catch (e: Exception) {
            totalCountText.text = "0"
            completedCountText.text = "0"
            pendingCountText.text = "0"
            completionRateText.text = "0%"
        }
    }
}
package com.microapp

import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.Button
import android.widget.TextView
import androidx.appcompat.app.AlertDialog
import androidx.fragment.app.Fragment
import com.microapp.sdk.manager.StorageManager
import com.microapp.sdk.util.Logger

class MineFragment : Fragment() {

    private lateinit var usernameText: TextView
    private lateinit var clearDataButton: Button
    private lateinit var aboutButton: Button

    private val appletId: String
        get() = (activity as? MicroAppletContainerActivity)?.getAppletId() ?: "todo"

    override fun onCreateView(
        inflater: LayoutInflater,
        container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View? {
        return inflater.inflate(R.layout.fragment_mine, container, false)
    }

    override fun onViewCreated(view: View, savedInstanceState: Bundle?) {
        super.onViewCreated(view, savedInstanceState)

        usernameText = view.findViewById(R.id.mine_username)
        clearDataButton = view.findViewById(R.id.mine_clear_data)
        aboutButton = view.findViewById(R.id.mine_about)

        usernameText.text = "Todo用户"

        clearDataButton.setOnClickListener {
            showClearDataDialog()
        }

        aboutButton.setOnClickListener {
            showAboutDialog()
        }
    }

    private fun showClearDataDialog() {
        AlertDialog.Builder(requireContext())
            .setTitle("清除数据")
            .setMessage("确定要清除所有待办数据吗？此操作不可恢复。")
            .setPositiveButton("清除") { _, _ ->
                clearAllData()
            }
            .setNegativeButton("取消", null)
            .show()
    }

    private fun clearAllData() {
        try {
            StorageManager.clearSync(appletId)
            Logger.i("MineFragment", "All data cleared")

            AlertDialog.Builder(requireContext())
                .setTitle("提示")
                .setMessage("数据已清除")
                .setPositiveButton("确定", null)
                .show()
        } catch (e: Exception) {
            Logger.e("MineFragment", "Failed to clear data", e)

            AlertDialog.Builder(requireContext())
                .setTitle("错误")
                .setMessage("清除数据失败：${e.message}")
                .setPositiveButton("确定", null)
                .show()
        }
    }

    private fun showAboutDialog() {
        AlertDialog.Builder(requireContext())
            .setTitle("关于")
            .setMessage("Todo小程序 v1.0.0\n\n一个简单易用的待办事项管理小程序\n\n© 2024 MicroApp SDK")
            .setPositiveButton("确定", null)
            .show()
    }
}
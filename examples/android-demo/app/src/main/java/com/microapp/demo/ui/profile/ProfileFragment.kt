package com.microapp.demo.ui.profile

import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.Toast
import androidx.fragment.app.Fragment
import com.microapp.demo.databinding.FragmentProfileBinding
import com.microapp.sdk.storage.StorageManager
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

class ProfileFragment : Fragment() {

    private var _binding: FragmentProfileBinding? = null
    private val binding get() = _binding!!

    override fun onCreateView(
        inflater: LayoutInflater,
        container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View {
        _binding = FragmentProfileBinding.inflate(inflater, container, false)
        return binding.root
    }

    override fun onViewCreated(view: View, savedInstanceState: Bundle?) {
        super.onViewCreated(view, savedInstanceState)
        
        setupClickListeners()
        updateCacheSize()
        updateVersionInfo()
    }

    private fun setupClickListeners() {
        binding.clearCacheLayout.setOnClickListener {
            clearCache()
        }
        
        binding.aboutLayout.setOnClickListener {
            Toast.makeText(requireContext(), "MicroApp Demo v1.0.0", Toast.LENGTH_SHORT).show()
        }
        
        binding.feedbackLayout.setOnClickListener {
            Toast.makeText(requireContext(), "意见反馈功能开发中", Toast.LENGTH_SHORT).show()
        }
    }

    private fun updateCacheSize() {
        CoroutineScope(Dispatchers.IO).launch {
            try {
                val cacheSize = StorageManager.getInstance().getCacheSize()
                val formattedSize = formatFileSize(cacheSize)
                withContext(Dispatchers.Main) {
                    binding.cacheSizeTextView.text = formattedSize
                }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) {
                    binding.cacheSizeTextView.text = "0 MB"
                }
            }
        }
    }

    private fun clearCache() {
        CoroutineScope(Dispatchers.IO).launch {
            try {
                StorageManager.getInstance().clearCache()
                withContext(Dispatchers.Main) {
                    Toast.makeText(
                        requireContext(),
                        com.microapp.demo.R.string.cache_cleared,
                        Toast.LENGTH_SHORT
                    ).show()
                    binding.cacheSizeTextView.text = "0 MB"
                }
            } catch (e: Exception) {
                withContext(Dispatchers.Main) {
                    Toast.makeText(
                        requireContext(),
                        "清除缓存失败",
                        Toast.LENGTH_SHORT
                    ).show()
                }
            }
        }
    }

    private fun updateVersionInfo() {
        try {
            val packageInfo = requireContext().packageManager.getPackageInfo(
                requireContext().packageName,
                0
            )
            binding.versionTextView.text = packageInfo.versionName
        } catch (e: Exception) {
            binding.versionTextView.text = "1.0.0"
        }
    }

    private fun formatFileSize(size: Long): String {
        return when {
            size < 1024 -> "$size B"
            size < 1024 * 1024 -> "${size / 1024} KB"
            else -> "${size / (1024 * 1024)} MB"
        }
    }

    override fun onDestroyView() {
        super.onDestroyView()
        _binding = null
    }
}

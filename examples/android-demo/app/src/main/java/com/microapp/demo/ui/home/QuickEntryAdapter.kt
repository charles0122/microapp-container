package com.microapp.demo.ui.home

import android.view.LayoutInflater
import android.view.ViewGroup
import androidx.recyclerview.widget.RecyclerView
import com.microapp.demo.databinding.ItemQuickEntryBinding

class QuickEntryAdapter(
    private val items: List<HomeFragment.QuickEntryItem>,
    private val onItemClick: (String) -> Unit
) : RecyclerView.Adapter<QuickEntryAdapter.ViewHolder>() {

    inner class ViewHolder(private val binding: ItemQuickEntryBinding) :
        RecyclerView.ViewHolder(binding.root) {

        fun bind(item: HomeFragment.QuickEntryItem) {
            binding.quickEntryName.text = item.name
            binding.quickEntryIcon.setImageResource(item.iconRes)
            
            binding.root.setOnClickListener {
                onItemClick(item.appletId)
            }
        }
    }

    override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): ViewHolder {
        val binding = ItemQuickEntryBinding.inflate(
            LayoutInflater.from(parent.context),
            parent,
            false
        )
        return ViewHolder(binding)
    }

    override fun onBindViewHolder(holder: ViewHolder, position: Int) {
        holder.bind(items[position])
    }

    override fun getItemCount(): Int = items.size
}

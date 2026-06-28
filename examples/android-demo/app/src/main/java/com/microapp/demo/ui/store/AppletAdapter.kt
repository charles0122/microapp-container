package com.microapp.demo.ui.store

import android.view.LayoutInflater
import android.view.ViewGroup
import androidx.recyclerview.widget.RecyclerView
import com.microapp.demo.databinding.ItemAppletBinding

class AppletAdapter(
    private var items: List<StoreFragment.AppletItem>,
    private val onItemClick: (String) -> Unit
) : RecyclerView.Adapter<AppletAdapter.ViewHolder>() {

    inner class ViewHolder(private val binding: ItemAppletBinding) :
        RecyclerView.ViewHolder(binding.root) {

        fun bind(item: StoreFragment.AppletItem) {
            binding.appletName.text = item.name
            binding.appletDescription.text = item.description
            binding.appletIcon.setImageResource(item.iconRes)
            
            binding.root.setOnClickListener {
                onItemClick(item.appletId)
            }
            
            binding.openButton.setOnClickListener {
                onItemClick(item.appletId)
            }
        }
    }

    override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): ViewHolder {
        val binding = ItemAppletBinding.inflate(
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

    fun updateData(newItems: List<StoreFragment.AppletItem>) {
        items = newItems
        notifyDataSetChanged()
    }
}

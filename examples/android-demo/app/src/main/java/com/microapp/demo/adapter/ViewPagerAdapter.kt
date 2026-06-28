package com.microapp.demo.adapter

import androidx.fragment.app.Fragment
import androidx.fragment.app.FragmentActivity
import androidx.viewpager2.adapter.FragmentStateAdapter
import com.microapp.demo.ui.home.HomeFragment
import com.microapp.demo.ui.store.StoreFragment
import com.microapp.demo.ui.profile.ProfileFragment

class ViewPagerAdapter(fragmentActivity: FragmentActivity) : FragmentStateAdapter(fragmentActivity) {

    override fun getItemCount(): Int = 3

    override fun createFragment(position: Int): Fragment {
        return when (position) {
            0 -> HomeFragment()
            1 -> StoreFragment()
            2 -> ProfileFragment()
            else -> HomeFragment()
        }
    }
}

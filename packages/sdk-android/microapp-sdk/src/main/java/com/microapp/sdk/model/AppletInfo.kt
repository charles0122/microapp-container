package com.microapp.sdk.model

data class AppletInfo(
    val id: String,
    val name: String,
    val version: String,
    val description: String,
    val icon: String,
    val mainScript: String,
    val pages: List<String>,
    val mainPage: String,
    val window: WindowConfig = WindowConfig(),
    val tabBar: TabBarConfig? = null
) {
    data class WindowConfig(
        val navigationBarTitle: String = "小程序",
        val navigationBarBackgroundColor: String = "#ffffff",
        val navigationBarTextStyle: String = "black",
        val backgroundColor: String = "#f5f5f5",
        val enablePullDownRefresh: Boolean = false,
        val onReachBottomDistance: Int = 50
    )

    data class TabBarConfig(
        val color: String,
        val selectedColor: String,
        val backgroundColor: String,
        val list: List<TabBarItem>
    )

    data class TabBarItem(
        val pagePath: String,
        val text: String,
        val iconPath: String
    )
}
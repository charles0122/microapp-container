package com.microapp.sdk

/**
 * Extension functions for MicroAppInfo
 */
fun MicroAppInfo.getWindowConfigOrDefault(): WindowConfig {
    return window ?: WindowConfig()
}

fun MicroAppInfo.getTabBarConfigOrDefault(): TabBarConfig? {
    return tabBar
}

fun MicroAppInfo.hasTabBar(): Boolean {
    return tabBar?.list?.isNotEmpty() == true
}

fun WindowConfig.toMap(): Map<String, Any?> {
    return mapOf(
        "navigationBarTitle" to navigationBarTitle,
        "navigationBarBackgroundColor" to navigationBarBackgroundColor,
        "navigationBarTextStyle" to navigationBarTextStyle,
        "backgroundColor" to backgroundColor,
        "backgroundTextStyle" to backgroundTextStyle,
        "enablePullDownRefresh" to enablePullDownRefresh
    )
}

fun TabBarConfig.toMap(): Map<String, Any?> {
    return mapOf(
        "list" to list?.map { it.toMap() },
        "color" to color,
        "selectedColor" to selectedColor,
        "backgroundColor" to backgroundColor,
        "borderStyle" to borderStyle
    )
}

fun TabBarItem.toMap(): Map<String, String?> {
    return mapOf(
        "pagePath" to pagePath,
        "text" to text,
        "iconPath" to iconPath,
        "selectedIconPath" to selectedIconPath
    )
}

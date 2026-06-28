package com.microapp.sdk.manager

import com.microapp.sdk.model.AppletInfo
import com.microapp.sdk.model.AppletVersion
import com.microapp.sdk.util.Logger
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock

object AppletManager {
    private val mutex = Mutex()
    private val loadedApplets = mutableMapOf<String, AppletInfo>()
    private val preloadedApplets = mutableMapOf<String, AppletInfo>()
    private val appletCache = mutableMapOf<String, MutableList<AppletVersion>>()

    fun init() {
        Logger.d("AppletManager", "Initializing AppletManager")
    }

    suspend fun loadApplet(appletId: String, version: String? = null): AppletInfo = mutex.withLock {
        Logger.i("AppletManager", "Loading applet: $appletId, version: $version")

        val appletInfo = loadedApplets[appletId]
        if (appletInfo != null) {
            Logger.d("AppletManager", "Applet already loaded: $appletId")
            return@withLock appletInfo
        }

        val newApplet = createAppletInfo(appletId, version)
        loadedApplets[appletId] = newApplet

        Logger.i("AppletManager", "Applet loaded: ${newApplet.name}")
        return@withLock newApplet
    }

    suspend fun preloadApplet(appletId: String, version: String? = null) = mutex.withLock {
        Logger.i("AppletManager", "Preloading applet: $appletId")

        val applet = createAppletInfo(appletId, version)
        preloadedApplets[appletId] = applet

        Logger.i("AppletManager", "Applet preloaded: ${applet.name}")
    }

    suspend fun unloadApplet(appletId: String) = mutex.withLock {
        Logger.i("AppletManager", "Unloading applet: $appletId")

        loadedApplets.remove(appletId)
        preloadedApplets.remove(appletId)

        Logger.i("AppletManager", "Applet unloaded: $appletId")
    }

    suspend fun getApplet(appletId: String): AppletInfo? = mutex.withLock {
        return@withLock loadedApplets[appletId] ?: preloadedApplets[appletId]
    }

    suspend fun getLoadedApplets(): List<AppletInfo> = mutex.withLock {
        return@withLock loadedApplets.values.toList()
    }

    suspend fun updateApplet(appletId: String, version: String) = mutex.withLock {
        Logger.i("AppletManager", "Updating applet: $appletId to version: $version")

        val currentApplet = loadedApplets[appletId]
        if (currentApplet != null) {
            val updatedApplet = currentApplet.copy(version = version)
            loadedApplets[appletId] = updatedApplet
            Logger.i("AppletManager", "Applet updated: ${updatedApplet.name}")
        }
    }

    suspend fun getAppletVersions(appletId: String): List<AppletVersion> = mutex.withLock {
        return@withLock appletCache[appletId] ?: emptyList()
    }

    suspend fun addAppletVersion(appletId: String, version: AppletVersion) = mutex.withLock {
        appletCache.getOrPut(appletId) { mutableListOf() }.add(version)
    }

    private fun createAppletInfo(appletId: String, version: String?): AppletInfo {
        return when (appletId) {
            "todo" -> createTodoApplet(version)
            "demo" -> createDemoApplet(version)
            else -> createDefaultApplet(appletId, version)
        }
    }

    private fun createTodoApplet(version: String?): AppletInfo {
        return AppletInfo(
            id = "todo",
            name = "Todo小程序",
            version = version ?: "1.0.0",
            description = "待办事项管理小程序",
            icon = "https://example.com/todo-icon.png",
            mainScript = createTodoScript(),
            pages = listOf("pages/index/index", "pages/stats/stats", "pages/mine/mine"),
            mainPage = "pages/index/index",
            window = AppletInfo.WindowConfig(
                navigationBarTitle = "Todo",
                navigationBarBackgroundColor = "#ffffff",
                navigationBarTextStyle = "black",
                backgroundColor = "#f5f5f5",
                enablePullDownRefresh = true
            ),
            tabBar = AppletInfo.TabBarConfig(
                color = "#999999",
                selectedColor = "#1890ff",
                backgroundColor = "#ffffff",
                list = listOf(
                    AppletInfo.TabBarItem("todo", "待办", "https://example.com/todo.png"),
                    AppletInfo.TabBarItem("stats", "统计", "https://example.com/stats.png"),
                    AppletInfo.TabBarItem("mine", "我的", "https://example.com/mine.png")
                )
            )
        )
    }

    private fun createTodoScript(): String {
        return """
            App({
                onLaunch() {
                    console.log('Todo app launched');
                },
                onShow() {
                    console.log('Todo app shown');
                },
                onHide() {
                    console.log('Todo app hidden');
                }
            });

            Page({
                data: {
                    todos: [],
                    completedCount: 0,
                    pendingCount: 0
                },
                onLoad() {
                    this.loadTodos();
                },
                loadTodos() {
                    const todos = wx.getStorage('todos') || [];
                    this.setData({
                        todos: todos,
                        completedCount: todos.filter(t => t.completed).length,
                        pendingCount: todos.filter(t => !t.completed).length
                    });
                },
                addTodo(e) {
                    const content = e.detail.value;
                    if (!content) return;
                    const todos = this.data.todos;
                    todos.push({ id: Date.now(), content: content, completed: false });
                    this.setData({ todos: todos });
                    wx.setStorage({ key: 'todos', data: todos });
                },
                toggleTodo(id) {
                    const todos = this.data.todos.map(t => 
                        t.id === id ? { ...t, completed: !t.completed } : t
                    );
                    this.setData({
                        todos: todos,
                        completedCount: todos.filter(t => t.completed).length,
                        pendingCount: todos.filter(t => !t.completed).length
                    });
                    wx.setStorage({ key: 'todos', data: todos });
                },
                deleteTodo(id) {
                    const todos = this.data.todos.filter(t => t.id !== id);
                    this.setData({
                        todos: todos,
                        completedCount: todos.filter(t => t.completed).length,
                        pendingCount: todos.filter(t => !t.completed).length
                    });
                    wx.setStorage({ key: 'todos', data: todos });
                }
            });
        """.trimIndent()
    }

    private fun createDemoApplet(version: String?): AppletInfo {
        return AppletInfo(
            id = "demo",
            name = "示例小程序",
            version = version ?: "1.0.0",
            description = "SDK示例小程序",
            icon = "https://example.com/demo-icon.png",
            mainScript = "console.log('Demo app');",
            pages = listOf("pages/index/index"),
            mainPage = "pages/index/index",
            window = AppletInfo.WindowConfig(
                navigationBarTitle = "Demo",
                navigationBarBackgroundColor = "#ffffff",
                navigationBarTextStyle = "black",
                backgroundColor = "#f5f5f5"
            )
        )
    }

    private fun createDefaultApplet(appletId: String, version: String?): AppletInfo {
        return AppletInfo(
            id = appletId,
            name = "小程序",
            version = version ?: "1.0.0",
            description = "小程序应用",
            icon = "",
            mainScript = "",
            pages = listOf("pages/index/index"),
            mainPage = "pages/index/index",
            window = AppletInfo.WindowConfig()
        )
    }
}
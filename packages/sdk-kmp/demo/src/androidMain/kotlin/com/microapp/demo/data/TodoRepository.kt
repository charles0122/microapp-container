package com.microapp.demo.data

import com.microapp.sdk.MicroAppInfo
import com.microapp.sdk.MicroAppSDK
import com.microapp.sdk.bridge.APIBridge
import com.microapp.sdk.storage.StorageKeys
import com.microapp.sdk.storage.StorageManager
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock

/**
 * Todo data model
 */
data class TodoItem(
    val id: String,
    val title: String,
    val completed: Boolean = false,
    val createdAt: Long = System.currentTimeMillis()
)

/**
 * Todo repository for managing todo items
 */
class TodoRepository(private val appletId: String = "todo_app") {
    
    private val storage = StorageManager(appletId)
    private val bridge = APIBridge.getBridge(appletId)
    private val mutex = Mutex()
    
    companion object {
        private const val KEY_TODOS = "todos"
    }
    
    suspend fun getAllTodos(): List<TodoItem> = mutex.withLock {
        val todosJson = storage.getString(KEY_TODOS) ?: return@withLock emptyList()
        return@withLock parseTodos(todosJson)
    }
    
    suspend fun addTodo(title: String): TodoItem = mutex.withLock {
        val todos = getAllTodosInternal().toMutableList()
        val newTodo = TodoItem(
            id = generateId(),
            title = title,
            completed = false
        )
        todos.add(newTodo)
        saveTodos(todos)
        newTodo
    }
    
    suspend fun toggleTodo(id: String): TodoItem? = mutex.withLock {
        val todos = getAllTodosInternal().toMutableList()
        val index = todos.indexOfFirst { it.id == id }
        if (index == -1) return@withLock null
        
        val todo = todos[index]
        val updatedTodo = todo.copy(completed = !todo.completed)
        todos[index] = updatedTodo
        saveTodos(todos)
        updatedTodo
    }
    
    suspend fun deleteTodo(id: String): Boolean = mutex.withLock {
        val todos = getAllTodosInternal().toMutableList()
        val removed = todos.removeAll { it.id == id }
        if (removed) saveTodos(todos)
        removed
    }
    
    suspend fun clearCompleted(): Int = mutex.withLock {
        val todos = getAllTodosInternal().toMutableList()
        val initialSize = todos.size
        todos.removeAll { it.completed }
        saveTodos(todos)
        initialSize - todos.size
    }
    
    private suspend fun getAllTodosInternal(): List<TodoItem> {
        val todosJson = storage.getString(KEY_TODOS) ?: return emptyList()
        return parseTodos(todosJson)
    }
    
    private suspend fun saveTodos(todos: List<TodoItem>) {
        val todosJson = serializeTodos(todos)
        storage.setString(KEY_TODOS, todosJson)
    }
    
    private fun parseTodos(json: String): List<TodoItem> {
        // Simple JSON parsing - in production would use a proper JSON library
        return try {
            if (json.isBlank() || json == "[]") return emptyList()
            
            val items = mutableListOf<TodoItem>()
            val pattern = """\{[^}]+\}".toRegex()
            pattern.findAll(json).forEach { match ->
                val item = parseTodoItem(match.value)
                if (item != null) items.add(item)
            }
            items
        } catch (e: Exception) {
            emptyList()
        }
    }
    
    private fun parseTodoItem(json: String): TodoItem? {
        return try {
            val id = json.extract("\"id\"", "\"")
            val title = json.extract("\"title\"", "\"")
            val completed = json.extract("\"completed\"", null)
            val createdAt = json.extract("\"createdAt\"", null)?.toLongOrNull() ?: System.currentTimeMillis()
            
            if (id != null && title != null) {
                TodoItem(
                    id = id,
                    title = title,
                    completed = completed?.toBoolean() ?: false,
                    createdAt = createdAt
                )
            } else null
        } catch (e: Exception) {
            null
        }
    }
    
    private fun String.extract(key: String, quote: String?): String? {
        val pattern = """$key\s*:\s*${quote ?: ""}([^${quote ?: ",}"]+)${quote ?: ""}""".toRegex()
        return pattern.find(this)?.groupValues?.get(1)
    }
    
    private fun serializeTodos(todos: List<TodoItem>): String {
        return "[" + todos.joinToString(",") { todo ->
            """{"id":"${todo.id}","title":"${todo.title}","completed":${todo.completed},"createdAt":${todo.createdAt}}"""
        } + "]"
    }
    
    private fun generateId(): String {
        return "todo_${System.currentTimeMillis()}_${(Math.random() * 1000).toInt()}"
    }
}

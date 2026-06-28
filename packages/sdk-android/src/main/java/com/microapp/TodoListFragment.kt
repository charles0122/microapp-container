package com.microapp

import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.BaseAdapter
import android.widget.Button
import android.widget.CheckBox
import android.widget.EditText
import android.widget.ListView
import android.widget.TextView
import androidx.appcompat.app.AlertDialog
import androidx.fragment.app.Fragment
import com.microapp.sdk.manager.StorageManager
import com.microapp.sdk.util.Logger
import org.json.JSONArray
import org.json.JSONObject

class TodoListFragment : Fragment() {

    private lateinit var listView: ListView
    private lateinit var inputEditText: EditText
    private lateinit var addButton: Button

    private val todoList = mutableListOf<TodoItem>()
    private lateinit var adapter: TodoAdapter

    private val appletId: String
        get() = (activity as? MicroAppletContainerActivity)?.getAppletId() ?: "todo"

    data class TodoItem(
        val id: Long,
        val content: String,
        var completed: Boolean
    )

    override fun onCreateView(
        inflater: LayoutInflater,
        container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View? {
        return inflater.inflate(R.layout.fragment_todo_list, container, false)
    }

    override fun onViewCreated(view: View, savedInstanceState: Bundle?) {
        super.onViewCreated(view, savedInstanceState)

        listView = view.findViewById(R.id.todo_list_view)
        inputEditText = view.findViewById(R.id.todo_input)
        addButton = view.findViewById(R.id.todo_add_button)

        adapter = TodoAdapter()
        listView.adapter = adapter

        addButton.setOnClickListener {
            addTodo()
        }

        loadTodos()
    }

    private fun loadTodos() {
        try {
            val todosJson = StorageManager.getSync< String>(requireContext(), appletId, "todos")
            if (!todosJson.isNullOrEmpty()) {
                val jsonArray = JSONArray(todosJson)
                todoList.clear()
                for (i in 0 until jsonArray.length()) {
                    val obj = jsonArray.getJSONObject(i)
                    todoList.add(
                        TodoItem(
                            id = obj.optLong("id", System.currentTimeMillis()),
                            content = obj.optString("content", ""),
                            completed = obj.optBoolean("completed", false)
                        )
                    )
                }
                adapter.notifyDataSetChanged()
            }
        } catch (e: Exception) {
            Logger.e("TodoListFragment", "Failed to load todos", e)
        }
    }

    private fun saveTodos() {
        try {
            val jsonArray = JSONArray()
            todoList.forEach { todo ->
                jsonArray.put(
                    JSONObject().apply {
                        put("id", todo.id)
                        put("content", todo.content)
                        put("completed", todo.completed)
                    }
                )
            }
            StorageManager.set(requireContext(), appletId, "todos", jsonArray.toString())
        } catch (e: Exception) {
            Logger.e("TodoListFragment", "Failed to save todos", e)
        }
    }

    private fun addTodo() {
        val content = inputEditText.text.toString().trim()
        if (content.isEmpty()) {
            return
        }

        val todo = TodoItem(
            id = System.currentTimeMillis(),
            content = content,
            completed = false
        )

        todoList.add(0, todo)
        adapter.notifyDataSetChanged()
        inputEditText.text.clear()

        saveTodos()
        updateStats()
    }

    private fun toggleTodo(todo: TodoItem) {
        todo.completed = !todo.completed
        adapter.notifyDataSetChanged()
        saveTodos()
        updateStats()
    }

    private fun deleteTodo(todo: TodoItem) {
        AlertDialog.Builder(requireContext())
            .setTitle("删除待办")
            .setMessage("确定要删除这个待办事项吗？")
            .setPositiveButton("删除") { _, _ ->
                todoList.remove(todo)
                adapter.notifyDataSetChanged()
                saveTodos()
                updateStats()
            }
            .setNegativeButton("取消", null)
            .show()
    }

    private fun updateStats() {
        try {
            val completedCount = todoList.count { it.completed }
            val pendingCount = todoList.count { !it.completed }

            StorageManager.set(requireContext(), appletId, "completedCount", completedCount)
            StorageManager.set(requireContext(), appletId, "pendingCount", pendingCount)
        } catch (e: Exception) {
            Logger.e("TodoListFragment", "Failed to update stats", e)
        }
    }

    inner class TodoAdapter : BaseAdapter() {

        override fun getCount(): Int = todoList.size

        override fun getItem(position: Int): TodoItem = todoList[position]

        override fun getItemId(position: Int): Long = todoList[position].id

        override fun getView(position: Int, convertView: View?, parent: ViewGroup): View {
            val view = convertView ?: layoutInflater.inflate(R.layout.item_todo, parent, false)
            val todo = getItem(position)

            val checkBox = view.findViewById<CheckBox>(R.id.todo_checkbox)
            val contentText = view.findViewById<TextView>(R.id.todo_content)
            val deleteButton = view.findViewById<Button>(R.id.todo_delete)

            checkBox.isChecked = todo.completed
            contentText.text = todo.content
            contentText.alpha = if (todo.completed) 0.5f else 1.0f

            checkBox.setOnClickListener {
                toggleTodo(todo)
            }

            deleteButton.setOnClickListener {
                deleteTodo(todo)
            }

            return view
        }
    }
}
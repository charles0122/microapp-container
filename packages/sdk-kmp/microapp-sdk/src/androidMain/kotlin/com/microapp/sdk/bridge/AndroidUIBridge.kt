package com.microapp.sdk.bridge

import android.widget.Toast
import androidx.appcompat.app.AlertDialog
import com.microapp.sdk.storage.StorageManager

/**
 * Android-specific UIBridge implementation
 */
class AndroidUIBridge(appletId: String) : UIBridge(appletId) {
    
    private val context
        get() = StorageManager.applicationContext
    
    private var currentToast: Toast? = null
    private var currentDialog: AlertDialog? = null
    
    override suspend fun showToastImpl(title: String, icon: String?, duration: Long) {
        currentToast?.cancel()
        
        val toast = Toast.makeText(context, title, Toast.LENGTH_SHORT)
        toast.setGravity(android.view.Gravity.CENTER, 0, 0)
        toast.show()
        currentToast = toast
    }
    
    override suspend fun showModalImpl(
        title: String,
        content: String,
        confirmText: String,
        cancelText: String
    ): Boolean {
        var result = false
        
        val activity = context as? android.app.Activity
        if (activity != null) {
            activity.runOnUiThread {
                currentDialog = AlertDialog.Builder(activity)
                    .setTitle(title)
                    .setMessage(content)
                    .setPositiveButton(confirmText) { dialog, _ ->
                        result = true
                        dialog.dismiss()
                    }
                    .setNegativeButton(cancelText) { dialog, _ ->
                        result = false
                        dialog.dismiss()
                    }
                    .setCancelable(false)
                    .create()
                
                currentDialog?.show()
            }
        }
        
        return result
    }
    
    override suspend fun showLoadingImpl(title: String) {
        // Implementation would show a loading dialog
        // For now, just show a toast
        showToastImpl(title, "loading", 0)
    }
    
    override suspend fun hideLoadingImpl() {
        currentToast?.cancel()
        currentDialog?.dismiss()
    }
    
    override suspend fun setNavigationBarTitleImpl(title: String) {
        val activity = context as? android.app.Activity
        activity?.runOnUiThread {
            activity.actionBar?.title = title
        }
    }
    
    override suspend fun showActionSheetImpl(title: String?, itemList: List<String>): Int? {
        // Implementation would show a bottom sheet
        // Return null for now (cancelled)
        return null
    }
}

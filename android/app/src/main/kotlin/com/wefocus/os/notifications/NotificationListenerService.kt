package com.wefocus.os.notifications

import android.content.Intent
import android.os.Build
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import android.util.Log
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class NotificationListenerService : NotificationListenerService() {
    companion object {
        private const val CHANNEL = "com.wefocus.os/notifications"
        private const val TAG = "NotificationListener"
        private var flutterEngine: FlutterEngine? = null
        private var methodChannel: MethodChannel? = null

        fun setFlutterEngine(engine: FlutterEngine) {
            flutterEngine = engine
            methodChannel = MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
        }
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        if (sbn == null) return

        try {
            val notification = sbn.notification ?: return
            val extras = notification.extras

            val appName = sbn.packageName
            val title = extras.getString(android.app.Notification.EXTRA_TITLE) ?: ""
            val text =
                extras.getString(android.app.Notification.EXTRA_TEXT) ?: ""
            val timestamp = sbn.postTime

            val notificationData = mapOf(
                "id" to sbn.key,
                "appName" to appName,
                "packageName" to appName,
                "title" to title,
                "content" to text,
                "timestamp" to timestamp,
                "isProcessed" to false,
            )

            Log.d(
                TAG,
                "Notification posted: $appName - $title"
            )

            // Send to Flutter
            methodChannel?.invokeMethod(
                "onNotificationReceived",
                notificationData
            )

        } catch (e: Exception) {
            Log.e(TAG, "Error processing notification", e)
        }
    }

    override fun onNotificationRemoved(sbn: StatusBarNotification?) {
        if (sbn == null) return
        Log.d(TAG, "Notification removed: ${sbn.packageName}")
    }

    override fun onListenerConnected() {
        super.onListenerConnected()
        Log.d(TAG, "Notification Listener connected")
    }

    override fun onListenerDisconnected() {
        super.onListenerDisconnected()
        Log.d(TAG, "Notification Listener disconnected")
    }
}

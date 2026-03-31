package com.wefocus.os

import android.content.Intent
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.wefocus.os/notifications"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "initNotificationListener" -> {
                        initNotificationListener()
                        result.success(true)
                    }

                    "requestNotificationAccess" -> {
                        requestNotificationAccess()
                        result.success(true)
                    }

                    "hasNotificationAccess" -> {
                        val hasAccess = checkNotificationAccess()
                        result.success(hasAccess)
                    }

                    "executeAction" -> {
                        val key = call.argument<String>("key")
                        val action = call.argument<String>("action")
                        if (key != null && action != null) {
                            executeNotificationAction(key, action)
                            result.success(true)
                        } else {
                            result.error("INVALID_ARGS", "Missing key or action", null)
                        }
                    }

                    "dismissNotification" -> {
                        val key = call.argument<String>("key")
                        if (key != null) {
                            dismissNotification(key)
                            result.success(true)
                        } else {
                            result.error("INVALID_ARGS", "Missing key", null)
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun initNotificationListener() {
        val intent = Intent("android.settings.ACTION_NOTIFICATION_LISTENER_SETTINGS")
        startActivity(intent)
    }

    private fun requestNotificationAccess() {
        if (!checkNotificationAccess()) {
            val intent = Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)
            startActivity(intent)
        }
    }

    private fun checkNotificationAccess(): Boolean {
        val enabledServices = Settings.Secure.getString(
            contentResolver,
            "enabled_notification_listeners"
        )
        val thisPackageName = packageName
        return enabledServices?.contains(thisPackageName) ?: false
    }

    private fun executeNotificationAction(key: String, action: String) {
        // Action execution would be handled by NotificationListenerService
        // This is a placeholder for the notification action handler
    }

    private fun dismissNotification(key: String) {
        // Notification dismissal would be handled by NotificationListenerService
        // This is a placeholder for the notification dismissal handler
    }
}

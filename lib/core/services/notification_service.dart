import 'package:flutter/services.dart';
import 'package:logger/logger.dart';

class NotificationService {
  static const platform = MethodChannel('com.wefocus.os/notifications');
  static final logger = Logger();

  static Future<void> init() async {
    try {
      // Initialize the native notification listener
      await platform.invokeMethod('initNotificationListener');
      logger.i('Notification listener initialized');
    } catch (e) {
      logger.e('Failed to initialize notification listener: $e');
    }
  }

  static Future<bool> requestNotificationAccess() async {
    try {
      final result =
          await platform.invokeMethod<bool>('requestNotificationAccess');
      return result ?? false;
    } catch (e) {
      logger.e('Failed to request notification access: $e');
      return false;
    }
  }

  static Future<bool> hasNotificationAccess() async {
    try {
      final result =
          await platform.invokeMethod<bool>('hasNotificationAccess');
      return result ?? false;
    } catch (e) {
      logger.e('Failed to check notification access: $e');
      return false;
    }
  }

  static Future<void> executeAction(
    String notificationKey,
    String action,
  ) async {
    try {
      await platform.invokeMethod('executeAction', {
        'key': notificationKey,
        'action': action,
      });
    } catch (e) {
      logger.e('Failed to execute action: $e');
    }
  }

  static Future<void> dismissNotification(String notificationKey) async {
    try {
      await platform.invokeMethod('dismissNotification', {
        'key': notificationKey,
      });
    } catch (e) {
      logger.e('Failed to dismiss notification: $e');
    }
  }

  // Set up callback for incoming notifications
  static void setupIncomingNotificationCallback(
    Function(Map<String, dynamic>) callback,
  ) {
    platform.setMethodCallHandler((call) async {
      if (call.method == 'onNotificationReceived') {
        final notification = Map<String, dynamic>.from(call.arguments);
        callback(notification);
      }
    });
  }
}

import '../models/notification_model.dart';
import '../../core/services/hive_service.dart';
import '../../domain/entities/notification_entity.dart';

abstract class LocalNotificationDataSource {
  Future<void> saveNotification(NotificationModel notification);
  Future<List<NotificationModel>> getNotifications({
    int limit = 50,
    int offset = 0,
  });
  Future<List<NotificationModel>> getNotificationsByDate(DateTime date);
  Future<void> deleteNotification(String id);
  Future<int> getNotificationCount();
  Future<Map<String, int>> getNotificationStats();
}

class LocalNotificationDataSourceImpl implements LocalNotificationDataSource {
  final box = HiveService.getNotificationsBox();

  @override
  Future<void> saveNotification(NotificationModel notification) async {
    await box.put(notification.id, notification);
  }

  @override
  Future<List<NotificationModel>> getNotifications({
    int limit = 50,
    int offset = 0,
  }) async {
    final allNotifications =
        box.values.toList().cast<NotificationModel>();
    allNotifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    final end = offset + limit;
    if (offset >= allNotifications.length) return [];

    return allNotifications.sublist(
      offset,
      end > allNotifications.length ? allNotifications.length : end,
    );
  }

  @override
  Future<List<NotificationModel>> getNotificationsByDate(DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay =
        startOfDay.add(const Duration(days: 1)).subtract(const Duration(seconds: 1));

    final notifications = box.values
        .where((n) => n.timestamp.isAfter(startOfDay) && n.timestamp.isBefore(endOfDay))
        .toList()
        .cast<NotificationModel>();

    notifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return notifications;
  }

  @override
  Future<void> deleteNotification(String id) async {
    await box.delete(id);
  }

  @override
  Future<int> getNotificationCount() async {
    return box.length;
  }

  @override
  Future<Map<String, int>> getNotificationStats() async {
    final notifications = box.values.cast<NotificationModel>();

    int important = 0;
    int notImportant = 0;
    int unknown = 0;

    for (final n in notifications) {
      switch (n.importance) {
        case NotificationImportance.important:
          important++;
          break;
        case NotificationImportance.notImportant:
          notImportant++;
          break;
        case NotificationImportance.unknown:
          unknown++;
          break;
      }
    }

    return {
      'important': important,
      'notImportant': notImportant,
      'unknown': unknown,
      'total': notifications.length,
    };
  }
}

extension NotificationImportanceX on String {
  NotificationImportance toImportance() {
    return NotificationImportance.values.firstWhere(
      (e) => e.toString().split('.').last == this,
      orElse: () => NotificationImportance.unknown,
    );
  }
}

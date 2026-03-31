import '../entities/notification_entity.dart';

abstract class NotificationRepository {
  Future<void> saveNotification(NotificationEntity notification);
  Future<List<NotificationEntity>> getNotifications({
    int limit = 50,
    int offset = 0,
  });
  Future<List<NotificationEntity>> getNotificationsByDate(DateTime date);
  Future<void> deleteNotification(String id);
  Future<int> getNotificationCount();
  Future<Map<String, int>> getNotificationStats();
  Stream<NotificationEntity> watchNewNotifications();
}

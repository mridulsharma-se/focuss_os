import '../../domain/entities/notification_entity.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/local_notification_datasource.dart';
import '../models/notification_model.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final LocalNotificationDataSource dataSource;

  NotificationRepositoryImpl(this.dataSource);

  @override
  Future<void> saveNotification(NotificationEntity notification) async {
    final model = NotificationModel.fromEntity(notification);
    await dataSource.saveNotification(model);
  }

  @override
  Future<List<NotificationEntity>> getNotifications({
    int limit = 50,
    int offset = 0,
  }) async {
    final models = await dataSource.getNotifications(limit: limit, offset: offset);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<NotificationEntity>> getNotificationsByDate(DateTime date) async {
    final models = await dataSource.getNotificationsByDate(date);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> deleteNotification(String id) async {
    await dataSource.deleteNotification(id);
  }

  @override
  Future<int> getNotificationCount() async {
    return dataSource.getNotificationCount();
  }

  @override
  Future<Map<String, int>> getNotificationStats() async {
    return dataSource.getNotificationStats();
  }

  @override
  Stream<NotificationEntity> watchNewNotifications() async* {
    // This would be implemented with real-time updates from native layer
    // For now, returning empty stream
    yield* const Stream.empty();
  }
}

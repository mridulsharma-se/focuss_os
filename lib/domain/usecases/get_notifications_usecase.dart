import '../entities/notification_entity.dart';
import '../repositories/notification_repository.dart';

class GetNotificationsUseCase {
  final NotificationRepository repository;

  GetNotificationsUseCase(this.repository);

  Future<List<NotificationEntity>> call({
    int limit = 50,
    int offset = 0,
  }) {
    return repository.getNotifications(limit: limit, offset: offset);
  }
}

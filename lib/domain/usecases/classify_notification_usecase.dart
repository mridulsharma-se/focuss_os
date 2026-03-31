import '../entities/notification_entity.dart';
import '../repositories/classification_repository.dart';

class ClassifyNotificationUseCase {
  final ClassificationRepository repository;

  ClassifyNotificationUseCase(this.repository);

  Future<(NotificationImportance, String?)> call(
    NotificationEntity notification,
  ) {
    return repository.classify(notification);
  }
}

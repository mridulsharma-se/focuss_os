import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/local_notification_datasource.dart';
import '../../data/datasources/local_classification_datasource.dart';
import '../../data/repositories/notification_repository_impl.dart';
import '../../data/repositories/classification_repository_impl.dart';
import '../../data/repositories/focus_mode_repository_impl.dart';
import '../../domain/repositories/notification_repository.dart';
import '../../domain/repositories/classification_repository.dart';
import '../../domain/repositories/focus_mode_repository.dart';
import '../../domain/usecases/classify_notification_usecase.dart';
import '../../domain/usecases/get_notifications_usecase.dart';
import '../../domain/usecases/manage_rules_usecase.dart';

// Data Sources
final localNotificationDataSourceProvider =
    Provider<LocalNotificationDataSource>((ref) {
  return LocalNotificationDataSourceImpl();
});

final localClassificationDataSourceProvider =
    Provider<LocalClassificationDataSource>((ref) {
  return LocalClassificationDataSourceImpl();
});

// Repositories
final notificationRepositoryProvider =
    Provider<NotificationRepository>((ref) {
  final dataSource = ref.watch(localNotificationDataSourceProvider);
  return NotificationRepositoryImpl(dataSource);
});

final classificationRepositoryProvider =
    Provider<ClassificationRepository>((ref) {
  final dataSource = ref.watch(localClassificationDataSourceProvider);
  return ClassificationRepositoryImpl(dataSource);
});

final focusModeRepositoryProvider =
    Provider<FocusModeRepository>((ref) {
  return FocusModeRepositoryImpl();
});

// Use Cases
final classifyNotificationUseCaseProvider =
    Provider<ClassifyNotificationUseCase>((ref) {
  final repository = ref.watch(classificationRepositoryProvider);
  return ClassifyNotificationUseCase(repository);
});

final getNotificationsUseCaseProvider =
    Provider<GetNotificationsUseCase>((ref) {
  final repository = ref.watch(notificationRepositoryProvider);
  return GetNotificationsUseCase(repository);
});

final manageRulesUseCaseProvider =
    Provider<ManageRulesUseCase>((ref) {
  final repository = ref.watch(classificationRepositoryProvider);
  return ManageRulesUseCase(repository);
});

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/providers.dart';
import '../../domain/entities/notification_entity.dart';

final notificationListProvider =
    FutureProvider<List<NotificationEntity>>((ref) async {
  final useCase = ref.watch(getNotificationsUseCaseProvider);
  return useCase(limit: 100);
});

final notificationStatsProvider =
    FutureProvider<Map<String, int>>((ref) async {
  final repository = ref.watch(notificationRepositoryProvider);
  return repository.getNotificationStats();
});

final notificationCountProvider =
    FutureProvider<int>((ref) async {
  final repository = ref.watch(notificationRepositoryProvider);
  return repository.getNotificationCount();
});

// Refresh notifications list
final notificationListRefreshProvider =
    StateNotifierProvider<NotificationListNotifier, AsyncValue<List<NotificationEntity>>>((ref) {
  return NotificationListNotifier(ref);
});

class NotificationListNotifier extends StateNotifier<AsyncValue<List<NotificationEntity>>> {
  final Ref ref;

  NotificationListNotifier(this.ref) : super(const AsyncValue.loading()) {
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    state = const AsyncValue.loading();
    try {
      final useCase = ref.read(getNotificationsUseCaseProvider);
      final notifications = await useCase(limit: 100);
      state = AsyncValue.data(notifications);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteNotification(String id) async {
    try {
      final repository = ref.read(notificationRepositoryProvider);
      await repository.deleteNotification(id);
      await loadNotifications();
    } catch (e) {
      rethrow;
    }
  }
}

import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_entity.freezed.dart';

enum NotificationImportance {
  important,
  notImportant,
  unknown,
}

enum NotificationAction {
  allow,
  delay,
  silence,
  block,
}

@freezed
class NotificationEntity with _$NotificationEntity {
  const factory NotificationEntity({
    required String id,
    required String appName,
    required String packageName,
    required String title,
    required String? content,
    required DateTime timestamp,
    required NotificationImportance importance,
    required NotificationAction? action,
    required String? rule,
    required bool isProcessed,
  }) = _NotificationEntity;
}

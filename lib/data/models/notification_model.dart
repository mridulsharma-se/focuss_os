import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/notification_entity.dart';

part 'notification_model.freezed.dart';
part 'notification_model.g.dart';

@freezed
class NotificationModel with _$NotificationModel {
  const factory NotificationModel({
    required String id,
    required String appName,
    required String packageName,
    required String title,
    required String? content,
    required DateTime timestamp,
    @JsonKey(toJson: _importanceToJson, fromJson: _importanceFromJson)
    required NotificationImportance importance,
    @JsonKey(toJson: _actionToJson, fromJson: _actionFromJson)
    required NotificationAction? action,
    required String? rule,
    required bool isProcessed,
  }) = _NotificationModel;

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationModelFromJson(json);

  factory NotificationModel.fromEntity(NotificationEntity entity) {
    return NotificationModel(
      id: entity.id,
      appName: entity.appName,
      packageName: entity.packageName,
      title: entity.title,
      content: entity.content,
      timestamp: entity.timestamp,
      importance: entity.importance,
      action: entity.action,
      rule: entity.rule,
      isProcessed: entity.isProcessed,
    );
  }
}

extension NotificationModelX on NotificationModel {
  NotificationEntity toEntity() {
    return NotificationEntity(
      id: id,
      appName: appName,
      packageName: packageName,
      title: title,
      content: content,
      timestamp: timestamp,
      importance: importance,
      action: action,
      rule: rule,
      isProcessed: isProcessed,
    );
  }
}

String _importanceToJson(NotificationImportance importance) {
  return importance.toString().split('.').last;
}

NotificationImportance _importanceFromJson(String json) {
  return NotificationImportance.values.firstWhere(
    (e) => e.toString().split('.').last == json,
    orElse: () => NotificationImportance.unknown,
  );
}

String? _actionToJson(NotificationAction? action) {
  return action?.toString().split('.').last;
}

NotificationAction? _actionFromJson(String? json) {
  if (json == null) return null;
  return NotificationAction.values.firstWhere(
    (e) => e.toString().split('.').last == json,
    orElse: () => NotificationAction.allow,
  );
}

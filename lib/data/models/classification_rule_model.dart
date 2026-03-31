import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/classification_rule.dart';

part 'classification_rule_model.freezed.dart';
part 'classification_rule_model.g.dart';

@freezed
class ClassificationRuleModel with _$ClassificationRuleModel {
  const factory ClassificationRuleModel({
    required String id,
    @JsonKey(toJson: _ruleTypeToJson, fromJson: _ruleTypeFromJson)
    required RuleType type,
    required String value,
    @JsonKey(toJson: _ruleActionToJson, fromJson: _ruleActionFromJson)
    required RuleAction action,
    required bool isEnabled,
    required DateTime createdAt,
    required int priority,
  }) = _ClassificationRuleModel;

  factory ClassificationRuleModel.fromJson(Map<String, dynamic> json) =>
      _$ClassificationRuleModelFromJson(json);

  factory ClassificationRuleModel.fromEntity(ClassificationRule entity) {
    return ClassificationRuleModel(
      id: entity.id,
      type: entity.type,
      value: entity.value,
      action: entity.action,
      isEnabled: entity.isEnabled,
      createdAt: entity.createdAt,
      priority: entity.priority,
    );
  }
}

extension ClassificationRuleModelX on ClassificationRuleModel {
  ClassificationRule toEntity() {
    return ClassificationRule(
      id: id,
      type: type,
      value: value,
      action: action,
      isEnabled: isEnabled,
      createdAt: createdAt,
      priority: priority,
    );
  }
}

String _ruleTypeToJson(RuleType type) {
  return type.toString().split('.').last;
}

RuleType _ruleTypeFromJson(String json) {
  return RuleType.values.firstWhere(
    (e) => e.toString().split('.').last == json,
    orElse: () => RuleType.packageName,
  );
}

String _ruleActionToJson(RuleAction action) {
  return action.toString().split('.').last;
}

RuleAction _ruleActionFromJson(String json) {
  return RuleAction.values.firstWhere(
    (e) => e.toString().split('.').last == json,
    orElse: () => RuleAction.block,
  );
}

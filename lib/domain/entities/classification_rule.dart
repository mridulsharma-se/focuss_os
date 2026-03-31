import 'package:freezed_annotation/freezed_annotation.dart';

part 'classification_rule.freezed.dart';

enum RuleType {
  packageName,
  contact,
  keyword,
  appCategory,
}

enum RuleAction {
  allow,
  block,
  delay,
  silence,
}

@freezed
class ClassificationRule with _$ClassificationRule {
  const factory ClassificationRule({
    required String id,
    required RuleType type,
    required String value,
    required RuleAction action,
    required bool isEnabled,
    required DateTime createdAt,
    required int priority,
  }) = _ClassificationRule;
}

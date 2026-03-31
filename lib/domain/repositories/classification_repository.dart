import '../entities/classification_rule.dart';
import '../entities/notification_entity.dart';

abstract class ClassificationRepository {
  Future<void> saveRule(ClassificationRule rule);
  Future<void> deleteRule(String ruleId);
  Future<void> updateRule(ClassificationRule rule);
  Future<List<ClassificationRule>> getAllRules();
  Future<List<ClassificationRule>> getRulesByType(RuleType type);
  Future<ClassificationRule?> getRuleById(String id);
  Future<void> clearAllRules();

  /// Classifies a notification based on rules
  /// Returns the importance classification and the rule that matched
  Future<(NotificationImportance importance, String? matchedRule)> classify(
    NotificationEntity notification,
  );
}

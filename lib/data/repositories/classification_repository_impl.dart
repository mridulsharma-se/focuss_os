import '../../core/classifiers/rule_based_classifier.dart';
import '../../domain/entities/classification_rule.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/repositories/classification_repository.dart';
import '../datasources/local_classification_datasource.dart';
import '../models/classification_rule_model.dart';

class ClassificationRepositoryImpl implements ClassificationRepository {
  final LocalClassificationDataSource dataSource;

  ClassificationRepositoryImpl(this.dataSource);

  @override
  Future<void> saveRule(ClassificationRule rule) async {
    final model = ClassificationRuleModel.fromEntity(rule);
    await dataSource.saveRule(model);
  }

  @override
  Future<void> deleteRule(String ruleId) async {
    await dataSource.deleteRule(ruleId);
  }

  @override
  Future<void> updateRule(ClassificationRule rule) async {
    final model = ClassificationRuleModel.fromEntity(rule);
    await dataSource.updateRule(model);
  }

  @override
  Future<List<ClassificationRule>> getAllRules() async {
    final models = await dataSource.getAllRules();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<ClassificationRule>> getRulesByType(RuleType type) async {
    final models = await dataSource.getRulesByType(type);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<ClassificationRule?> getRuleById(String id) async {
    final model = await dataSource.getRuleById(id);
    return model?.toEntity();
  }

  @override
  Future<void> clearAllRules() async {
    await dataSource.clearAllRules();
  }

  @override
  Future<(NotificationImportance, String?)> classify(
    NotificationEntity notification,
  ) async {
    final rules = await getAllRules();
    final classifier = RuleBasedClassifier(rules);
    return classifier.classify(notification);
  }
}

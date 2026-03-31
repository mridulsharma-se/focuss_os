import '../models/classification_rule_model.dart';
import '../../core/services/hive_service.dart';
import '../../domain/entities/classification_rule.dart';

abstract class LocalClassificationDataSource {
  Future<void> saveRule(ClassificationRuleModel rule);
  Future<void> deleteRule(String ruleId);
  Future<void> updateRule(ClassificationRuleModel rule);
  Future<List<ClassificationRuleModel>> getAllRules();
  Future<List<ClassificationRuleModel>> getRulesByType(RuleType type);
  Future<ClassificationRuleModel?> getRuleById(String id);
  Future<void> clearAllRules();
}

class LocalClassificationDataSourceImpl
    implements LocalClassificationDataSource {
  final box = HiveService.getRulesBox();

  @override
  Future<void> saveRule(ClassificationRuleModel rule) async {
    await box.put(rule.id, rule);
  }

  @override
  Future<void> deleteRule(String ruleId) async {
    await box.delete(ruleId);
  }

  @override
  Future<void> updateRule(ClassificationRuleModel rule) async {
    await box.put(rule.id, rule);
  }

  @override
  Future<List<ClassificationRuleModel>> getAllRules() async {
    final rules = box.values.toList().cast<ClassificationRuleModel>();
    rules.sort((a, b) => b.priority.compareTo(a.priority));
    return rules;
  }

  @override
  Future<List<ClassificationRuleModel>> getRulesByType(RuleType type) async {
    final rules = box.values
        .where((r) => r.type == type)
        .toList()
        .cast<ClassificationRuleModel>();
    rules.sort((a, b) => b.priority.compareTo(a.priority));
    return rules;
  }

  @override
  Future<ClassificationRuleModel?> getRuleById(String id) async {
    return box.get(id);
  }

  @override
  Future<void> clearAllRules() async {
    await box.clear();
  }
}

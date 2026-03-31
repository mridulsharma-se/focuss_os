import '../entities/classification_rule.dart';
import '../repositories/classification_repository.dart';

class ManageRulesUseCase {
  final ClassificationRepository repository;

  ManageRulesUseCase(this.repository);

  Future<void> addRule(ClassificationRule rule) {
    return repository.saveRule(rule);
  }

  Future<void> deleteRule(String ruleId) {
    return repository.deleteRule(ruleId);
  }

  Future<void> updateRule(ClassificationRule rule) {
    return repository.updateRule(rule);
  }

  Future<List<ClassificationRule>> getAllRules() {
    return repository.getAllRules();
  }
}

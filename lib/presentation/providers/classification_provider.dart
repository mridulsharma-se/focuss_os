import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/providers.dart';
import '../../domain/entities/classification_rule.dart';

final classificationRulesProvider =
    FutureProvider<List<ClassificationRule>>((ref) async {
  final useCase = ref.watch(manageRulesUseCaseProvider);
  return useCase.getAllRules();
});

final classificationRulesRefreshProvider =
    StateNotifierProvider<ClassificationRulesNotifier, AsyncValue<List<ClassificationRule>>>((ref) {
  return ClassificationRulesNotifier(ref);
});

class ClassificationRulesNotifier extends StateNotifier<AsyncValue<List<ClassificationRule>>> {
  final Ref ref;

  ClassificationRulesNotifier(this.ref) : super(const AsyncValue.loading()) {
    loadRules();
  }

  Future<void> loadRules() async {
    state = const AsyncValue.loading();
    try {
      final useCase = ref.read(manageRulesUseCaseProvider);
      final rules = await useCase.getAllRules();
      state = AsyncValue.data(rules);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addRule(ClassificationRule rule) async {
    try {
      final useCase = ref.read(manageRulesUseCaseProvider);
      await useCase.addRule(rule);
      await loadRules();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteRule(String ruleId) async {
    try {
      final useCase = ref.read(manageRulesUseCaseProvider);
      await useCase.deleteRule(ruleId);
      await loadRules();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateRule(ClassificationRule rule) async {
    try {
      final useCase = ref.read(manageRulesUseCaseProvider);
      await useCase.updateRule(rule);
      await loadRules();
    } catch (e) {
      rethrow;
    }
  }
}

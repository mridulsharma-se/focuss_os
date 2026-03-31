import '../../domain/entities/classification_rule.dart';
import '../../domain/entities/notification_entity.dart';

/// Rule-based classifier for notifications
/// This is designed to be flexible for future AI model integration
class RuleBasedClassifier {
  final List<ClassificationRule> rules;

  RuleBasedClassifier(this.rules);

  /// Classifies a notification and returns (importance, matchedRule)
  (NotificationImportance, String?) classify(NotificationEntity notification) {
    // Sort rules by priority (higher priority first)
    final sortedRules = List<ClassificationRule>.from(rules)
      ..sort((a, b) => b.priority.compareTo(a.priority));

    for (final rule in sortedRules) {
      if (!rule.isEnabled) continue;

      if (_ruleMatches(rule, notification)) {
        final importance = _actionToImportance(rule.action);
        return (importance, rule.id);
      }
    }

    // Default: unknown importance
    return (NotificationImportance.unknown, null);
  }

  bool _ruleMatches(ClassificationRule rule, NotificationEntity notification) {
    switch (rule.type) {
      case RuleType.packageName:
        return _matchPackageName(rule.value, notification.packageName);

      case RuleType.keyword:
        return _matchKeyword(
          rule.value,
          notification.title,
          notification.content,
        );

      case RuleType.contact:
        // TODO: Implement contact matching once contact info is available
        return false;

      case RuleType.appCategory:
        // TODO: Implement category matching with app metadata
        return false;
    }
  }

  bool _matchPackageName(String pattern, String packageName) {
    if (pattern == packageName) return true;
    if (pattern.contains('*')) {
      // Simple wildcard matching
      final regexPattern = pattern.replaceAll('*', '.*');
      final regex = RegExp('^$regexPattern\$');
      return regex.hasMatch(packageName);
    }
    return false;
  }

  bool _matchKeyword(String keyword, String title, String? content) {
    final searchText = '$title ${content ?? ''}'.toLowerCase();
    return searchText.contains(keyword.toLowerCase());
  }

  NotificationImportance _actionToImportance(RuleAction action) {
    switch (action) {
      case RuleAction.allow:
        return NotificationImportance.important;
      case RuleAction.block:
      case RuleAction.delay:
      case RuleAction.silence:
        return NotificationImportance.notImportant;
    }
  }
}

import '../../domain/entities/notification_entity.dart';

/// Rule-based importance classifier without ML
/// Uses heuristics: sender reputation, content keywords, app priority
class ImportanceClassifier {
  // High-priority system apps
  static const _systemApps = {
    'com.android.systemui',
    'com.android.phone',
    'com.android.messaging',
    'com.google.android.gms',
  };

  // Priority senders (contacts, work emails)
  final List<String> priorityContacts;
  final List<String> workEmails;

  // Importance keywords
  static const _importantKeywords = [
    'urgent',
    'important',
    'alert',
    'emergency',
    'critical',
    'verify',
    'confirm',
    'action required',
    'expires',
    'deadline',
  ];

  static const _lowKeywords = [
    'like',
    'follow',
    'promo',
    'sale',
    'discount',
    'trending',
    'new friend',
    'view your profile',
  ];

  ImportanceClassifier({
    this.priorityContacts = const [],
    this.workEmails = const [],
  });

  /// Classify notification importance without ML
  NotificationImportance classify(NotificationEntity notification) {
    double score = 0.0;

    // System apps (high priority)
    if (_systemApps.contains(notification.packageName)) {
      return NotificationImportance.important;
    }

    // Check content keywords
    final title = notification.title.toLowerCase();
    final content = notification.content?.toLowerCase() ?? '';
    final combined = '$title $content';

    for (final keyword in _importantKeywords) {
      if (combined.contains(keyword)) {
        score += 3.0;
      }
    }

    for (final keyword in _lowKeywords) {
      if (combined.contains(keyword)) {
        score -= 2.0;
      }
    }

    // Check sender reputation
    if (_isImportantSender(notification.appName)) {
      score += 2.0;
    }

    // Check if from priority contact
    if (_isPriorityContact(notification.appName)) {
      score += 3.0;
    }

    // Check time sensitivity (mentions of time/dates)
    if (_hasTimeSensitiveContent(combined)) {
      score += 2.0;
    }

    // Classify based on score
    if (score >= 4.0) {
      return NotificationImportance.important;
    } else if (score <= -2.0) {
      return NotificationImportance.notImportant;
    } else {
      return NotificationImportance.unknown;
    }
  }

  bool _isImportantSender(String sender) {
    final lower = sender.toLowerCase();
    return lower.contains('bank') ||
        lower.contains('payment') ||
        lower.contains('security') ||
        lower.contains('google') ||
        lower.contains('microsoft') ||
        lower.contains('amazon') ||
        lower.contains('work') ||
        lower.contains('office');
  }

  bool _isPriorityContact(String sender) {
    return priorityContacts.any((contact) =>
        sender.toLowerCase().contains(contact.toLowerCase()));
  }

  bool _hasTimeSensitiveContent(String content) {
    return content.contains(RegExp(r'\d{1,2}:\d{2}|today|tomorrow|now|asap'));
  }

  /// Train-free model: Simple confidence scoring
  /// Returns (importance, confidence_score)
  (NotificationImportance, double) classifyWithConfidence(
      NotificationEntity notification) {
    final importance = classify(notification);
    final confidence = _calculateConfidence(notification, importance);
    return (importance, confidence);
  }

  double _calculateConfidence(
      NotificationEntity notification, NotificationImportance classified) {
    double confidence = 0.5; // Base confidence

    // System apps have high confidence
    if (_systemApps.contains(notification.packageName)) {
      confidence = 0.95;
    }

    // Keywords increase confidence
    final content = '${notification.title} ${notification.content ?? ''}'.toLowerCase();
    final keywordMatches = _importantKeywords
        .where((kw) => content.contains(kw))
        .length;
    confidence += (keywordMatches * 0.1).clamp(0.0, 0.3);

    // Priority contacts increase confidence
    if (_isPriorityContact(notification.appName)) {
      confidence += 0.2;
    }

    return confidence.clamp(0.0, 1.0);
  }
}

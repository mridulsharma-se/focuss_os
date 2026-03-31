import '../../domain/entities/notification_entity.dart';

/// Abstract interface for notification classifiers
/// Allows plugging in different classification strategies:
/// - Rule-based
/// - ML model-based
/// - Hybrid approaches
abstract class NotificationClassifier {
  /// Classifies a notification
  /// Returns the importance level
  Future<NotificationImportance> classify(NotificationEntity notification);

  /// Gets metadata about what matched (for logging/debugging)
  String? getMatchInfo(NotificationEntity notification);
}

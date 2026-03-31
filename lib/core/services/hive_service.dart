import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/notification_model.dart';
import '../../data/models/classification_rule_model.dart';

class HiveService {
  static const String notificationsBox = 'notifications';
  static const String rulesBox = 'classification_rules';
  static const String focusModeBox = 'focus_mode';
  static const String settingsBox = 'app_settings';

  static Future<void> init() async {
    await Hive.initFlutter();

    // Open boxes - using JSON serialization from Freezed
    await Hive.openBox(notificationsBox);
    await Hive.openBox(rulesBox);
    await Hive.openBox(focusModeBox);
    await Hive.openBox(settingsBox);
  }

  static Box getNotificationsBox() {
    return Hive.box(notificationsBox);
  }

  static Box getRulesBox() {
    return Hive.box(rulesBox);
  }

  static Box getFocusModeBox() {
    return Hive.box(focusModeBox);
  }

  static Box getSettingsBox() {
    return Hive.box(settingsBox);
  }

  static Future<void> clearAllBoxes() async {
    await Hive.box<NotificationModel>(notificationsBox).clear();
    await Hive.box<ClassificationRuleModel>(rulesBox).clear();
    await Hive.box(focusModeBox).clear();
    await Hive.box(settingsBox).clear();
  }
}

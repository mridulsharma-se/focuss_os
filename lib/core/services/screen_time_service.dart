import 'package:hive_flutter/hive_flutter.dart';

class ScreenTimeData {
  final String appName;
  final String packageName;
  final int duration; // in milliseconds
  final DateTime date;

  ScreenTimeData({
    required this.appName,
    required this.packageName,
    required this.duration,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
    'appName': appName,
    'packageName': packageName,
    'duration': duration,
    'date': date.toIso8601String(),
  };

  factory ScreenTimeData.fromMap(Map<String, dynamic> map) => ScreenTimeData(
    appName: map['appName'] as String,
    packageName: map['packageName'] as String,
    duration: map['duration'] as int,
    date: DateTime.parse(map['date'] as String),
  );
}

class ScreenTimeService {
  static const String _screenTimeBox = 'screen_time_data';
  static final _instance = ScreenTimeService._();

  ScreenTimeService._();
  factory ScreenTimeService() => _instance;

  late Box _box;

  Future<void> init() async {
    _box = await Hive.openBox(_screenTimeBox);
  }

  /// Record app usage
  Future<void> recordAppUsage(String appName, String packageName, int durationMs) async {
    final today = DateTime.now();
    final key = '${packageName}_${today.year}_${today.month}_${today.day}';

    final existing = _box.get(key) as Map<String, dynamic>?;
    final totalDuration = (existing?['duration'] as int? ?? 0) + durationMs;

    await _box.put(key, {
      'appName': appName,
      'packageName': packageName,
      'duration': totalDuration,
      'date': today.toIso8601String(),
    });
  }

  /// Get today's screen time
  Future<int> getTodayScreenTime() async {
    final today = DateTime.now();
    int total = 0;

    for (final value in _box.values) {
      final data = value as Map<String, dynamic>;
      final date = DateTime.parse(data['date'] as String);
      if (date.year == today.year &&
          date.month == today.month &&
          date.day == today.day) {
        total += data['duration'] as int;
      }
    }

    return total;
  }

  /// Get app-specific screen time for today
  Future<int> getAppScreenTime(String packageName) async {
    final today = DateTime.now();
    final key = '${packageName}_${today.year}_${today.month}_${today.day}';
    final data = _box.get(key) as Map<String, dynamic>?;
    return data?['duration'] as int? ?? 0;
  }

  /// Get last 7 days screen time data
  Future<Map<DateTime, int>> get7DaysScreenTime() async {
    final result = <DateTime, int>{};
    final now = DateTime.now();

    for (int i = 0; i < 7; i++) {
      final date = now.subtract(Duration(days: i));
      int dayTotal = 0;

      for (final value in _box.values) {
        final data = value as Map<String, dynamic>;
        final recordDate = DateTime.parse(data['date'] as String);
        if (recordDate.year == date.year &&
            recordDate.month == date.month &&
            recordDate.day == date.day) {
          dayTotal += data['duration'] as int;
        }
      }

      result[date] = dayTotal;
    }

    return result;
  }

  /// Get all apps' screen time for today
  Future<List<ScreenTimeData>> getTodayAppBreakdown() async {
    final today = DateTime.now();
    final apps = <String, ScreenTimeData>{};

    for (final value in _box.values) {
      final data = value as Map<String, dynamic>;
      final date = DateTime.parse(data['date'] as String);
      if (date.year == today.year &&
          date.month == today.month &&
          date.day == today.day) {
        final packageName = data['packageName'] as String;
        if (apps.containsKey(packageName)) {
          apps[packageName] = ScreenTimeData(
            appName: data['appName'] as String,
            packageName: packageName,
            duration: (apps[packageName]?.duration ?? 0) + (data['duration'] as int),
            date: today,
          );
        } else {
          apps[packageName] = ScreenTimeData(
            appName: data['appName'] as String,
            packageName: packageName,
            duration: data['duration'] as int,
            date: today,
          );
        }
      }
    }

    return apps.values.toList()..sort((a, b) => b.duration.compareTo(a.duration));
  }
}

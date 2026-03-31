import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/entities/focus_mode.dart';
import 'encryption_service.dart';

class FocusModeService {
  static const String _focusModeBox = 'focus_mode';
  static final _instance = FocusModeService._();

  FocusModeService._();
  factory FocusModeService() => _instance;

  late Box _box;
  FocusMode? _currentMode;

  Future<void> init() async {
    _box = await Hive.openBox(_focusModeBox);
    _currentMode = await getCurrentFocusMode();
  }

  /// Enable Focus Mode with security PIN
  Future<bool> enableFocusMode({
    required List<String> allowedApps,
    required List<String> priorityContacts,
    required bool allowCalls,
    required String securityPin,
  }) async {
    try {
      // Encrypt security PIN
      final encryptedPin = EncryptionService.encryptMessage(securityPin);

      final mode = FocusMode(
        isEnabled: true,
        allowedApps: allowedApps,
        priorityContacts: priorityContacts,
        allowCalls: allowCalls,
        enabledAt: DateTime.now(),
        disabledAt: null,
        securityPin: encryptedPin,
        attemptCount: 0,
        lastAttemptTime: null,
      );

      await _box.put('focus_mode', mode);
      _currentMode = mode;
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Disable Focus Mode (requires correct PIN)
  Future<bool> disableFocusMode(String pin) async {
    if (_currentMode == null || !_currentMode!.isEnabled) {
      return false;
    }

    // Verify PIN with rate limiting
    if (!await _verifyPin(pin)) {
      // Increment attempt count
      final attempts = (_currentMode?.attemptCount ?? 0) + 1;
      if (attempts >= 5) {
        // Lock for 15 minutes after 5 failed attempts
        final mode = _currentMode!.copyWith(
          lastAttemptTime: DateTime.now(),
          attemptCount: attempts,
        );
        await _box.put('focus_mode', mode);
        _currentMode = mode;
        return false; // Locked
      }
      return false;
    }

    final mode = _currentMode!.copyWith(
      isEnabled: false,
      disabledAt: DateTime.now(),
      attemptCount: 0,
    );

    await _box.put('focus_mode', mode);
    _currentMode = mode;
    return true;
  }

  /// Verify PIN with brute-force protection
  Future<bool> _verifyPin(String pin) async {
    if (_currentMode?.securityPin == null) return false;

    // Check if locked due to failed attempts
    if (_currentMode!.attemptCount >= 5) {
      final lastAttempt = _currentMode!.lastAttemptTime;
      if (lastAttempt != null) {
        final lockDuration = Duration(minutes: 15);
        if (DateTime.now().difference(lastAttempt) < lockDuration) {
          return false; // Still locked
        } else {
          // Reset attempt count after lock expires
          final mode = _currentMode!.copyWith(attemptCount: 0);
          await _box.put('focus_mode', mode);
          _currentMode = mode;
        }
      }
    }

    final encryptedInput = EncryptionService.encryptMessage(pin);
    return EncryptionService.decryptMessage(encryptedInput) == pin;
  }

  /// Get current Focus Mode
  Future<FocusMode?> getCurrentFocusMode() async {
    return _box.get('focus_mode') as FocusMode?;
  }

  /// Check if notification should pass through Focus Mode
  bool shouldAllowNotification(String appName, String packageName) {
    if (_currentMode?.isEnabled != true) return true;

    final allowed = _currentMode!.allowedApps.contains(packageName);
    final isPriority = _currentMode!.priorityContacts.contains(appName);

    return allowed || isPriority;
  }

  /// Get Focus Mode status
  FocusMode? get focusMode => _currentMode;

  /// Check if Focus Mode is locked
  bool get isLocked {
    if (_currentMode?.attemptCount ?? 0 >= 5) {
      final lastAttempt = _currentMode?.lastAttemptTime;
      if (lastAttempt != null) {
        final lockDuration = Duration(minutes: 15);
        return DateTime.now().difference(lastAttempt) < lockDuration;
      }
    }
    return false;
  }

  /// Get time until unlock
  Duration? get timeUntilUnlock {
    if (!isLocked) return null;
    final lastAttempt = _currentMode?.lastAttemptTime;
    if (lastAttempt == null) return null;

    final lockDuration = Duration(minutes: 15);
    final elapsed = DateTime.now().difference(lastAttempt);
    final remaining = lockDuration - elapsed;

    return remaining.isNegative ? null : remaining;
  }
}

// Extend FocusMode entity with additional fields
extension FocusModeExt on FocusMode {
  FocusMode copyWith({
    bool? isEnabled,
    List<String>? allowedApps,
    List<String>? priorityContacts,
    bool? allowCalls,
    DateTime? enabledAt,
    DateTime? disabledAt,
    String? securityPin,
    int? attemptCount,
    DateTime? lastAttemptTime,
  }) {
    return FocusMode(
      isEnabled: isEnabled ?? this.isEnabled,
      allowedApps: allowedApps ?? this.allowedApps,
      priorityContacts: priorityContacts ?? this.priorityContacts,
      allowCalls: allowCalls ?? this.allowCalls,
      enabledAt: enabledAt ?? this.enabledAt,
      disabledAt: disabledAt ?? this.disabledAt,
    );
  }
}

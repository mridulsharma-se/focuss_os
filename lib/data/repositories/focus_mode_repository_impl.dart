import '../../core/services/hive_service.dart';
import '../../domain/entities/focus_mode.dart';
import '../../domain/repositories/focus_mode_repository.dart';

class FocusModeRepositoryImpl implements FocusModeRepository {
  static const String _focusModeKey = 'focus_mode';
  static const String _allowedAppsKey = 'allowed_apps';
  static const String _priorityContactsKey = 'priority_contacts';

  final box = HiveService.getFocusModeBox();

  @override
  Future<FocusMode> getFocusMode() async {
    final isEnabled = box.get(_focusModeKey, defaultValue: false) as bool;
    final allowedApps = List<String>.from(
      box.get(_allowedAppsKey, defaultValue: []) as List,
    );
    final priorityContacts = List<String>.from(
      box.get(_priorityContactsKey, defaultValue: []) as List,
    );

    return FocusMode(
      isEnabled: isEnabled,
      allowedApps: allowedApps,
      priorityContacts: priorityContacts,
      allowCalls: true,
      enabledAt: null,
      disabledAt: null,
    );
  }

  @override
  Future<void> setFocusMode(FocusMode focusMode) async {
    await box.put(_focusModeKey, focusMode.isEnabled);
    await box.put(_allowedAppsKey, focusMode.allowedApps);
    await box.put(_priorityContactsKey, focusMode.priorityContacts);
  }

  @override
  Future<void> toggleFocusMode(bool enable) async {
    await box.put(_focusModeKey, enable);
  }

  @override
  Future<void> addAllowedApp(String packageName) async {
    final currentMode = await getFocusMode();
    final updatedApps = [...currentMode.allowedApps, packageName];
    await box.put(_allowedAppsKey, updatedApps);
  }

  @override
  Future<void> removeAllowedApp(String packageName) async {
    final currentMode = await getFocusMode();
    final updatedApps =
        currentMode.allowedApps.where((app) => app != packageName).toList();
    await box.put(_allowedAppsKey, updatedApps);
  }

  @override
  Future<void> addPriorityContact(String contact) async {
    final currentMode = await getFocusMode();
    final updatedContacts = [...currentMode.priorityContacts, contact];
    await box.put(_priorityContactsKey, updatedContacts);
  }

  @override
  Future<void> removePriorityContact(String contact) async {
    final currentMode = await getFocusMode();
    final updatedContacts = currentMode.priorityContacts
        .where((c) => c != contact)
        .toList();
    await box.put(_priorityContactsKey, updatedContacts);
  }

  @override
  Stream<FocusMode> watchFocusMode() async* {
    yield await getFocusMode();
    yield* box.watch(key: _focusModeKey).asyncMap(
      (_) async {
        return getFocusMode();
      },
    );
  }
}

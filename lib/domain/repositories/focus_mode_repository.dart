import '../entities/focus_mode.dart';

abstract class FocusModeRepository {
  Future<FocusMode> getFocusMode();
  Future<void> setFocusMode(FocusMode focusMode);
  Future<void> toggleFocusMode(bool enable);
  Future<void> addAllowedApp(String packageName);
  Future<void> removeAllowedApp(String packageName);
  Future<void> addPriorityContact(String contact);
  Future<void> removePriorityContact(String contact);
  Stream<FocusMode> watchFocusMode();
}

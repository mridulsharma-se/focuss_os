import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/providers.dart';
import '../../domain/entities/focus_mode.dart';

final focusModeProvider =
    FutureProvider<FocusMode>((ref) async {
  final repository = ref.watch(focusModeRepositoryProvider);
  return repository.getFocusMode();
});

final focusModeStreamProvider =
    StreamProvider<FocusMode>((ref) async* {
  final repository = ref.watch(focusModeRepositoryProvider);
  yield* repository.watchFocusMode();
});

final focusModeNotifierProvider =
    StateNotifierProvider<FocusModeNotifier, AsyncValue<FocusMode>>((ref) {
  return FocusModeNotifier(ref);
});

class FocusModeNotifier extends StateNotifier<AsyncValue<FocusMode>> {
  final Ref ref;

  FocusModeNotifier(this.ref) : super(const AsyncValue.loading()) {
    loadFocusMode();
  }

  Future<void> loadFocusMode() async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(focusModeRepositoryProvider);
      final focusMode = await repository.getFocusMode();
      state = AsyncValue.data(focusMode);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggleFocusMode(bool enable) async {
    try {
      final repository = ref.read(focusModeRepositoryProvider);
      await repository.toggleFocusMode(enable);
      await loadFocusMode();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addAllowedApp(String packageName) async {
    try {
      final repository = ref.read(focusModeRepositoryProvider);
      await repository.addAllowedApp(packageName);
      await loadFocusMode();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> removeAllowedApp(String packageName) async {
    try {
      final repository = ref.read(focusModeRepositoryProvider);
      await repository.removeAllowedApp(packageName);
      await loadFocusMode();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addPriorityContact(String contact) async {
    try {
      final repository = ref.read(focusModeRepositoryProvider);
      await repository.addPriorityContact(contact);
      await loadFocusMode();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> removePriorityContact(String contact) async {
    try {
      final repository = ref.read(focusModeRepositoryProvider);
      await repository.removePriorityContact(contact);
      await loadFocusMode();
    } catch (e) {
      rethrow;
    }
  }
}

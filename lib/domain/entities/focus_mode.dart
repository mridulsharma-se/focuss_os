import 'package:freezed_annotation/freezed_annotation.dart';

part 'focus_mode.freezed.dart';

@freezed
class FocusMode with _$FocusMode {
  const factory FocusMode({
    required bool isEnabled,
    required List<String> allowedApps,
    required List<String> priorityContacts,
    required bool allowCalls,
    required DateTime? enabledAt,
    required DateTime? disabledAt,
  }) = _FocusMode;

  factory FocusMode.disabled() => const FocusMode(
    isEnabled: false,
    allowedApps: [],
    priorityContacts: [],
    allowCalls: true,
    enabledAt: null,
    disabledAt: null,
  );
}

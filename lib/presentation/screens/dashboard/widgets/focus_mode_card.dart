import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../config/theme/app_theme.dart';
import '../../../../domain/entities/focus_mode.dart';
import '../../../../presentation/providers/focus_mode_provider.dart';

class FocusModeCard extends ConsumerWidget {
  final FocusMode focusMode;
  const FocusModeCard({required this.focusMode, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEnabled = focusMode.isEnabled;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: isEnabled
            ? AppTheme.primaryGradient
            : const LinearGradient(
                colors: [Color(0xFF1E1E35), Color(0xFF1A1A2E)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        border: Border.all(
          color: isEnabled
              ? AppTheme.primary.withOpacity(0.5)
              : AppTheme.darkBorder,
        ),
        boxShadow: isEnabled
            ? [
                BoxShadow(
                  color: AppTheme.primary.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                )
              ]
            : [],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isEnabled ? Icons.do_not_disturb_on : Icons.do_not_disturb_off,
                    size: 22,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Deep Focus Mode',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: Colors.white,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isEnabled
                            ? 'Blocking distractions'
                            : 'Tap to start focusing',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.65),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => ref
                      .read(focusModeNotifierProvider.notifier)
                      .toggleFocusMode(!isEnabled),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 52,
                    height: 30,
                    decoration: BoxDecoration(
                      color: isEnabled
                          ? Colors.white
                          : Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Stack(
                      children: [
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeInOut,
                          left: isEnabled ? 24 : 2,
                          top: 2,
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: isEnabled
                                  ? AppTheme.primary
                                  : Colors.white.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (isEnabled) ...[
              const SizedBox(height: 18),
              Divider(color: Colors.white.withOpacity(0.15)),
              const SizedBox(height: 14),
              Row(
                children: [
                  _InfoChip(
                    icon: Icons.phone_outlined,
                    label: focusMode.allowCalls ? 'Calls On' : 'Calls Off',
                    active: focusMode.allowCalls,
                  ),
                  const SizedBox(width: 8),
                  _InfoChip(
                    icon: Icons.apps_outlined,
                    label: '${focusMode.allowedApps.length} Apps',
                    active: focusMode.allowedApps.isNotEmpty,
                  ),
                  const SizedBox(width: 8),
                  _InfoChip(
                    icon: Icons.people_outline,
                    label: '${focusMode.priorityContacts.length} Contacts',
                    active: focusMode.priorityContacts.isNotEmpty,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  const _InfoChip({required this.icon, required this.label, required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white.withOpacity(0.85)),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.white.withOpacity(0.85),
            ),
          ),
        ],
      ),
    );
  }
}

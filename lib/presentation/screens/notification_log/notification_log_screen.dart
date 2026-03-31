import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../presentation/providers/notification_provider.dart';
import '../../../config/theme/app_theme.dart';
import '../../../domain/entities/notification_entity.dart';

class NotificationLogScreen extends ConsumerStatefulWidget {
  const NotificationLogScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<NotificationLogScreen> createState() => _NotificationLogScreenState();
}

class _NotificationLogScreenState extends ConsumerState<NotificationLogScreen> {
  String _filter = 'all'; // all, important, notImportant, unknown

  @override
  Widget build(BuildContext context) {
    final notificationsAsync = ref.watch(notificationListRefreshProvider);

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      appBar: AppBar(
        backgroundColor: AppTheme.darkSurface,
        title: const Text('Notification Log'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
            onPressed: () => ref
                .read(notificationListRefreshProvider.notifier)
                .loadNotifications(),
          ),
        ],
      ),
      body: Column(
        children: [
          _FilterBar(
            selected: _filter,
            onSelect: (f) => setState(() => _filter = f),
          ),
          Expanded(
            child: notificationsAsync.when(
              data: (all) {
                final notifications = _applyFilter(all, _filter);
                if (notifications.isEmpty) {
                  return _EmptyView(filter: _filter);
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                  physics: const BouncingScrollPhysics(),
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    final notif = notifications[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _NotificationTile(
                        notif: notif,
                        onDelete: () => ref
                            .read(notificationListRefreshProvider.notifier)
                            .deleteNotification(notif.id),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(
                  color: AppTheme.primary,
                  strokeWidth: 2,
                ),
              ),
              error: (e, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 40, color: AppTheme.danger),
                    const SizedBox(height: 12),
                    Text('Failed to load notifications',
                        style: const TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text('$e',
                        style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref
                          .read(notificationListRefreshProvider.notifier)
                          .loadNotifications(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<NotificationEntity> _applyFilter(List<NotificationEntity> list, String filter) {
    if (filter == 'all') return list;
    return list.where((n) {
      final imp = n.importance.toString().split('.').last;
      return imp == filter;
    }).toList();
  }
}

class _FilterBar extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelect;
  const _FilterBar({required this.selected, required this.onSelect});

  static const filters = [
    ('all', 'All', null),
    ('important', 'Allowed', AppTheme.accent),
    ('notImportant', 'Blocked', AppTheme.danger),
    ('unknown', 'Unknown', AppTheme.textMuted),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.darkSurface,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        children: filters.map((f) {
          final isSelected = selected == f.$1;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => onSelect(f.$1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? (f.$3 ?? AppTheme.primary).withOpacity(0.15)
                        : AppTheme.darkCard,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? (f.$3 ?? AppTheme.primary)
                          : AppTheme.darkBorder,
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Text(
                    f.$2,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? (f.$3 ?? AppTheme.primary)
                          : AppTheme.textMuted,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationEntity notif;
  final VoidCallback onDelete;
  const _NotificationTile({required this.notif, required this.onDelete});

  Color _importanceColor(String imp) {
    if (imp == 'important') return AppTheme.accent;
    if (imp == 'notImportant') return AppTheme.danger;
    return AppTheme.textMuted;
  }

  String _importanceLabel(String imp) {
    if (imp == 'important') return 'Allowed';
    if (imp == 'notImportant') return 'Blocked';
    return 'Unknown';
  }

  IconData _appIcon(String pkg) {
    final p = pkg.toLowerCase();
    if (p.contains('whatsapp') || p.contains('telegram') || p.contains('message')) return Icons.chat_bubble_outline;
    if (p.contains('gmail') || p.contains('mail') || p.contains('email')) return Icons.mail_outline;
    if (p.contains('phone') || p.contains('dialer') || p.contains('call')) return Icons.call_outlined;
    if (p.contains('instagram') || p.contains('facebook') || p.contains('twitter') || p.contains('social')) return Icons.photo_size_select_actual_outlined;
    if (p.contains('bank') || p.contains('pay') || p.contains('upi')) return Icons.account_balance_outlined;
    if (p.contains('youtube') || p.contains('video')) return Icons.play_circle_outline;
    if (p.contains('chrome') || p.contains('browser')) return Icons.language_outlined;
    return Icons.apps_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final importanceStr = notif.importance.toString().split('.').last;
    final color = _importanceColor(importanceStr);
    final label = _importanceLabel(importanceStr);

    return Dismissible(
      key: Key(notif.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppTheme.danger.withOpacity(0.15),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.danger.withOpacity(0.4)),
        ),
        child: const Icon(Icons.delete_outline, color: AppTheme.danger, size: 22),
      ),
      onDismissed: (_) => onDelete(),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.darkCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.darkBorder),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // App icon
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(_appIcon(notif.packageName), size: 20, color: color),
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          notif.appName,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: color,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              label,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: color,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _formatTime(notif.timestamp),
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    notif.title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (notif.content != null && notif.content!.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      notif.content!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    notif.packageName,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return 'Now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${dt.day}/${dt.month} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }
}

class _EmptyView extends StatelessWidget {
  final String filter;
  const _EmptyView({required this.filter});

  @override
  Widget build(BuildContext context) {
    String msg = filter == 'all'
        ? 'No notifications captured yet'
        : 'No ${filter == "important" ? "allowed" : filter == "notImportant" ? "blocked" : "unknown"} notifications';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.notifications_off_outlined, size: 48, color: AppTheme.textMuted),
            const SizedBox(height: 16),
            Text(msg,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary,
                )),
            const SizedBox(height: 8),
            const Text(
              'Notifications will appear here\nas they are received from apps.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

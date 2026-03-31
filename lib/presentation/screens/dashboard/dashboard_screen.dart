import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../config/theme/app_theme.dart';
import '../../../presentation/providers/notification_provider.dart';
import '../../../presentation/providers/focus_mode_provider.dart';
import '../../../domain/entities/notification_entity.dart';
import 'widgets/focus_mode_card.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(notificationStatsProvider);
    final focusModeAsync = ref.watch(focusModeNotifierProvider);

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: _buildBody(statsAsync, focusModeAsync),
      bottomNavigationBar: _BottomNav(
        selectedIndex: _selectedIndex,
        onTap: (i) {
          setState(() => _selectedIndex = i);
          switch (i) {
            case 0: context.goNamed('dashboard'); break;
            case 1: context.pushNamed('notifications'); break;
            case 2: context.pushNamed('whitelist'); break;
            case 3: context.pushNamed('settings'); break;
          }
        },
      ),
    );
  }

  Widget _buildBody(
    AsyncValue<Map<String, int>> statsAsync,
    AsyncValue focusModeAsync,
  ) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        _buildAppBar(),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Focus Mode Card
                focusModeAsync.when(
                  data: (focusMode) => FocusModeCard(focusMode: focusMode),
                  loading: () => const _ShimmerCard(height: 130),
                  error: (e, _) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 28),

                // Stats
                _SectionLabel(
                  title: "Today's Activity",
                  action: TextButton(
                    onPressed: () => context.pushNamed('notifications'),
                    child: const Text('See All'),
                  ),
                ),
                const SizedBox(height: 12),
                statsAsync.when(
                  data: (stats) => _StatsRow(stats: stats),
                  loading: () => Row(
                    children: List.generate(4, (i) => Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: i < 3 ? 10 : 0),
                        child: const _ShimmerCard(height: 90),
                      ),
                    )),
                  ),
                  error: (e, _) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 28),

                // Recent Notifications
                _SectionLabel(
                  title: 'Recent Notifications',
                  action: TextButton(
                    onPressed: () => context.pushNamed('notifications'),
                    child: const Text('View All'),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
        _RecentNotificationsSliver(),
        const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
      ],
    );
  }

  SliverAppBar _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 100,
      collapsedHeight: 60,
      pinned: true,
      backgroundColor: AppTheme.darkBg,
      surfaceTintColor: Colors.transparent,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _greeting(),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Text(
                  'We Focus OS',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                    letterSpacing: -0.4,
                  ),
                ),
              ],
            ),
            _NotifBadge(),
          ],
        ),
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning 🌅';
    if (hour < 17) return 'Good afternoon ☀️';
    return 'Good evening 🌙';
  }
}

class _NotifBadge extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countAsync = ref.watch(notificationCountProvider);
    return GestureDetector(
      onTap: () => context.pushNamed('notifications'),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppTheme.darkCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.darkBorder),
            ),
            child: const Icon(
              Icons.notifications_outlined,
              size: 20,
              color: AppTheme.textSecondary,
            ),
          ),
          countAsync.when(
            data: (count) => count > 0
                ? Positioned(
                    top: -4,
                    right: -4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppTheme.danger,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        count > 99 ? '99+' : '$count',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String title;
  final Widget? action;
  const _SectionLabel({required this.title, this.action});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
            letterSpacing: -0.2,
          ),
        ),
        if (action != null)
          Transform.translate(
            offset: const Offset(8, 0),
            child: action!,
          ),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  final Map<String, int> stats;
  const _StatsRow({required this.stats});

  @override
  Widget build(BuildContext context) {
    final items = [
      _StatItem('Allowed', stats['important'] ?? 0, AppTheme.accent, Icons.check_circle_outline),
      _StatItem('Blocked', stats['notImportant'] ?? 0, AppTheme.danger, Icons.block_outlined),
      _StatItem('Total', stats['total'] ?? 0, AppTheme.primaryLight, Icons.inbox_outlined),
      _StatItem('Unknown', stats['unknown'] ?? 0, AppTheme.textMuted, Icons.help_outline),
    ];

    return Row(
      children: items.asMap().entries.map((e) {
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: e.key < 3 ? 10 : 0),
            child: _StatCard(item: e.value),
          ),
        );
      }).toList(),
    );
  }
}

class _StatItem {
  final String label;
  final int value;
  final Color color;
  final IconData icon;
  const _StatItem(this.label, this.value, this.color, this.icon);
}

class _StatCard extends StatelessWidget {
  final _StatItem item;
  const _StatCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(item.icon, size: 16, color: item.color),
          const SizedBox(height: 8),
          Text(
            '${item.value}',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: item.color,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item.label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: AppTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentNotificationsSliver extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationListProvider);

    return notificationsAsync.when(
      data: (notifications) {
        if (notifications.isEmpty) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
              child: _EmptyState(
                icon: Icons.notifications_off_outlined,
                title: 'No notifications yet',
                subtitle: 'Notifications will appear here as they come in',
              ),
            ),
          );
        }

        final preview = notifications.take(5).toList();
        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _NotifCard(notif: preview[index]),
              ),
              childCount: preview.length,
            ),
          ),
        );
      },
      loading: () => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: List.generate(
              3,
              (_) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: const _ShimmerCard(height: 80),
              ),
            ),
          ),
        ),
      ),
      error: (e, _) => SliverToBoxAdapter(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text('Error loading notifications: $e',
                style: const TextStyle(color: AppTheme.textMuted)),
          ),
        ),
      ),
    );
  }
}

class _NotifCard extends StatelessWidget {
  final NotificationEntity notif;
  const _NotifCard({required this.notif});

  @override
  Widget build(BuildContext context) {
    final importanceStr = notif.importance.toString().split('.').last;
    final isImportant = importanceStr == 'important';
    final statusColor = isImportant ? AppTheme.accent : AppTheme.danger;
    final statusLabel = isImportant ? 'Allowed' : 'Blocked';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.darkBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_getAppIcon(notif.packageName), size: 20, color: statusColor),
          ),
          const SizedBox(width: 12),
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
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      _formatTime(notif.timestamp),
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  notif.title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (notif.content != null && notif.content!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    notif.content!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              statusLabel,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getAppIcon(String packageName) {
    final pkg = packageName.toLowerCase();
    if (pkg.contains('whatsapp') || pkg.contains('telegram')) return Icons.chat_bubble_outline;
    if (pkg.contains('gmail') || pkg.contains('mail')) return Icons.mail_outline;
    if (pkg.contains('phone') || pkg.contains('dialer')) return Icons.call_outlined;
    if (pkg.contains('instagram') || pkg.contains('facebook') || pkg.contains('twitter')) return Icons.photo_size_select_actual_outlined;
    if (pkg.contains('youtube')) return Icons.play_circle_outline;
    if (pkg.contains('bank') || pkg.contains('pay')) return Icons.account_balance_outlined;
    return Icons.apps_outlined;
  }

  String _formatTime(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inSeconds < 60) return 'Now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return '${dateTime.day}/${dateTime.month}';
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _EmptyState({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.darkBorder),
      ),
      child: Column(
        children: [
          Icon(icon, size: 40, color: AppTheme.textMuted),
          const SizedBox(height: 12),
          Text(title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              )),
          const SizedBox(height: 6),
          Text(subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppTheme.textMuted)),
        ],
      ),
    );
  }
}

class _ShimmerCard extends StatefulWidget {
  final double height;
  const _ShimmerCard({required this.height});

  @override
  State<_ShimmerCard> createState() => _ShimmerCardState();
}

class _ShimmerCardState extends State<_ShimmerCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.3, end: 0.6).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        height: widget.height,
        decoration: BoxDecoration(
          color: AppTheme.darkCard.withOpacity(_anim.value + 0.4),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.darkBorder),
        ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;
  const _BottomNav({required this.selectedIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.darkSurface,
        border: Border(top: BorderSide(color: AppTheme.darkBorder)),
      ),
      child: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onTap,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            selectedIcon: Icon(Icons.notifications_rounded),
            label: 'Logs',
          ),
          NavigationDestination(
            icon: Icon(Icons.shield_outlined),
            selectedIcon: Icon(Icons.shield_rounded),
            label: 'Focus',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune_rounded),
            label: 'Rules',
          ),
        ],
      ),
    );
  }
}

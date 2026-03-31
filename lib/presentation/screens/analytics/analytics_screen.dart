import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/theme/app_theme.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      appBar: AppBar(
        title: const Text('Daily Analytics'),
        backgroundColor: AppTheme.darkSurface,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDailyUsageCard(),
            const SizedBox(height: 20),
            _buildScreenTimeChart(),
            const SizedBox(height: 20),
            _buildNotificationStats(),
            const SizedBox(height: 20),
            _buildTopAppsSection(),
            const SizedBox(height: 20),
            _buildNotificationDetails(),
          ],
        ),
      ),
    );
  }

  Widget _buildDailyUsageCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primary, AppTheme.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '📱 Today\'s Usage',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Icon(Icons.trending_up, color: Colors.white),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildUsageMetric('Total Time', '5h 42m', Colors.white),
              _buildUsageMetric('Active Apps', '12', Colors.white70),
              _buildUsageMetric('Screen Unlocks', '87', Colors.white60),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUsageMetric(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white54,
          ),
        ),
      ],
    );
  }

  Widget _buildScreenTimeChart() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.darkBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '📊 7-Day Screen Time Trend',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _buildBarChart(),
        ],
      ),
    );
  }

  Widget _buildBarChart() {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final usage = [4.2, 5.1, 4.8, 6.2, 5.5, 7.2, 5.9];
    final maxUsage = 8.0;

    return SizedBox(
      height: 200,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(7, (index) {
          final height = (usage[index] / maxUsage) * 150;
          final isToday = index == 6;

          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Tooltip(
                message: '${usage[index]}h',
                child: Container(
                  width: 35,
                  height: height,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isToday
                          ? [AppTheme.accent, AppTheme.accent.withOpacity(0.6)]
                          : [AppTheme.primary, AppTheme.primary.withOpacity(0.6)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(6),
                      topRight: Radius.circular(6),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                days[index],
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildNotificationStats() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.darkBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '🔔 Notification Statistics',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _buildStatItem('Total Notifications', '156', AppTheme.accent),
          const SizedBox(height: 12),
          _buildStatItem('Important Messages', '28', AppTheme.primary),
          const SizedBox(height: 12),
          _buildStatItem('Filtered Out', '128', AppTheme.accentWarm),
          const SizedBox(height: 12),
          _buildStatItem('Blocked Apps', '15', AppTheme.danger),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: AppTheme.textSecondary,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTopAppsSection() {
    final topApps = [
      {'name': 'Gmail', 'time': '1h 45m', 'notifications': 28},
      {'name': 'WhatsApp', 'time': '1h 32m', 'notifications': 82},
      {'name': 'Chrome', 'time': '1h 15m', 'notifications': 15},
      {'name': 'Instagram', 'time': '45m', 'notifications': 34},
      {'name': 'YouTube', 'time': '32m', 'notifications': 8},
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.darkBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '⭐ Top Apps by Usage',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(topApps.length, (index) {
            final app = topApps[index];
            return Padding(
              padding: EdgeInsets.only(bottom: index < topApps.length - 1 ? 12 : 0),
              child: _buildAppUsageItem(
                app['name'] as String,
                app['time'] as String,
                app['notifications'] as int,
                index + 1,
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildAppUsageItem(
    String appName,
    String duration,
    int notificationCount,
    int rank,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.darkSurface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primary, AppTheme.primaryLight],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '$rank',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  '$notificationCount notifications',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.accent.withOpacity(0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              duration,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationDetails() {
    final notifications = [
      {
        'app': 'Gmail',
        'title': 'New message from John',
        'time': '2m ago',
        'status': 'Important',
        'icon': '✉️'
      },
      {
        'app': 'WhatsApp',
        'title': 'Team meeting at 3 PM',
        'time': '15m ago',
        'status': 'Important',
        'icon': '💬'
      },
      {
        'app': 'Instagram',
        'title': 'John liked your post',
        'time': '1h ago',
        'status': 'Normal',
        'icon': '❤️'
      },
      {
        'app': 'YouTube',
        'title': 'New video uploaded',
        'time': '2h ago',
        'status': 'Normal',
        'icon': '▶️'
      },
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.darkBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '📬 Recent Notifications',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(notifications.length, (index) {
            final notif = notifications[index];
            return Padding(
              padding: EdgeInsets.only(bottom: index < notifications.length - 1 ? 12 : 0),
              child: _buildNotificationItem(
                notif['icon'] as String,
                notif['app'] as String,
                notif['title'] as String,
                notif['time'] as String,
                notif['status'] as String,
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(
    String icon,
    String app,
    String title,
    String time,
    String status,
  ) {
    final isImportant = status == 'Important';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isImportant
            ? AppTheme.primary.withOpacity(0.1)
            : AppTheme.darkSurface,
        borderRadius: BorderRadius.circular(10),
        border: isImportant
            ? Border.all(color: AppTheme.primary.withOpacity(0.3), width: 1)
            : null,
      ),
      child: Row(
        children: [
          Text(
            icon,
            style: const TextStyle(fontSize: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      app,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      time,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isImportant
                  ? AppTheme.primary.withOpacity(0.3)
                  : AppTheme.accent.withOpacity(0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              status,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isImportant ? AppTheme.primary : AppTheme.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/screens/dashboard/dashboard_v2.dart';
import '../../presentation/screens/notification_log/notification_log_screen.dart';
import '../../presentation/screens/settings/settings_screen.dart';
import '../../presentation/screens/whitelist/whitelist_screen.dart';
import '../../presentation/screens/analytics/analytics_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'dashboard',
        builder: (context, state) => const DashboardV2(),
      ),
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const NotificationLogScreen(),
      ),
      GoRoute(
        path: '/whitelist',
        name: 'whitelist',
        builder: (context, state) => const WhitelistScreen(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/analytics',
        name: 'analytics',
        builder: (context, state) => const AnalyticsScreen(),
      ),
    ],
  );
});

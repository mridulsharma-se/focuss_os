import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/theme/app_theme.dart';
import '../../../presentation/providers/focus_mode_provider.dart';

class WhitelistScreen extends ConsumerStatefulWidget {
  const WhitelistScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<WhitelistScreen> createState() => _WhitelistScreenState();
}

class _WhitelistScreenState extends ConsumerState<WhitelistScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focusModeAsync = ref.watch(focusModeNotifierProvider);

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      appBar: AppBar(
        backgroundColor: AppTheme.darkSurface,
        title: const Text('Focus Whitelist'),
        bottom: TabBar(
          controller: _tabController,
          dividerColor: Colors.transparent,
          indicatorColor: AppTheme.primary,
          indicatorWeight: 2,
          labelColor: AppTheme.primaryLight,
          unselectedLabelColor: AppTheme.textMuted,
          labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          tabs: const [
            Tab(icon: Icon(Icons.apps_outlined, size: 18), text: 'Allowed Apps'),
            Tab(icon: Icon(Icons.people_outline, size: 18), text: 'Priority Contacts'),
          ],
        ),
      ),
      body: focusModeAsync.when(
        data: (focusMode) => TabBarView(
          controller: _tabController,
          children: [
            _AppsTab(
              apps: focusMode.allowedApps,
              onRemove: (app) => ref
                  .read(focusModeNotifierProvider.notifier)
                  .removeAllowedApp(app),
              onAdd: () => _showAddDialog(
                context,
                title: 'Add Allowed App',
                hint: 'e.g. com.whatsapp',
                onSubmit: (v) => ref
                    .read(focusModeNotifierProvider.notifier)
                    .addAllowedApp(v),
              ),
            ),
            _ContactsTab(
              contacts: focusMode.priorityContacts,
              onRemove: (contact) => ref
                  .read(focusModeNotifierProvider.notifier)
                  .removePriorityContact(contact),
              onAdd: () => _showAddDialog(
                context,
                title: 'Add Priority Contact',
                hint: 'e.g. Mom, +91 98765 43210',
                onSubmit: (v) => ref
                    .read(focusModeNotifierProvider.notifier)
                    .addPriorityContact(v),
              ),
            ),
          ],
        ),
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppTheme.primary, strokeWidth: 2),
        ),
        error: (e, _) => Center(
          child: Text('Error: $e',
              style: const TextStyle(color: AppTheme.textMuted)),
        ),
      ),
    );
  }

  void _showAddDialog(
    BuildContext context, {
    required String title,
    required String hint,
    required void Function(String) onSubmit,
  }) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.darkCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppTheme.darkBorder),
        ),
        title: Text(title,
            style: const TextStyle(
                color: AppTheme.textPrimary, fontWeight: FontWeight.w700)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: AppTheme.textPrimary),
          decoration: InputDecoration(hintText: hint),
          onSubmitted: (v) {
            if (v.trim().isNotEmpty) {
              onSubmit(v.trim());
              Navigator.pop(ctx);
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                onSubmit(controller.text.trim());
                Navigator.pop(ctx);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _AppsTab extends StatelessWidget {
  final List<String> apps;
  final void Function(String) onRemove;
  final VoidCallback onAdd;
  const _AppsTab({required this.apps, required this.onRemove, required this.onAdd});

  IconData _iconForPackage(String pkg) {
    final p = pkg.toLowerCase();
    if (p.contains('whatsapp') || p.contains('telegram') || p.contains('signal')) return Icons.chat_bubble_outline;
    if (p.contains('gmail') || p.contains('mail') || p.contains('outlook')) return Icons.mail_outline;
    if (p.contains('phone') || p.contains('dialer')) return Icons.call_outlined;
    if (p.contains('maps') || p.contains('navigation')) return Icons.map_outlined;
    if (p.contains('calendar')) return Icons.calendar_today_outlined;
    if (p.contains('bank') || p.contains('pay')) return Icons.account_balance_outlined;
    return Icons.app_shortcut_outlined;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: apps.isEmpty
          ? _EmptySection(
              icon: Icons.apps_outage_outlined,
              title: 'No apps whitelisted',
              subtitle: 'Add apps that should always pass through\nduring Focus Mode.',
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              physics: const BouncingScrollPhysics(),
              itemCount: apps.length,
              itemBuilder: (context, i) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ItemTile(
                  icon: _iconForPackage(apps[i]),
                  title: _friendlyName(apps[i]),
                  subtitle: apps[i],
                  iconColor: AppTheme.accent,
                  onRemove: () => onRemove(apps[i]),
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: onAdd,
        icon: const Icon(Icons.add),
        label: const Text('Add App'),
        backgroundColor: AppTheme.primary,
      ),
    );
  }

  String _friendlyName(String pkg) {
    final parts = pkg.split('.');
    if (parts.length >= 2) {
      final name = parts.last.isNotEmpty ? parts.last : parts[parts.length - 2];
      return name[0].toUpperCase() + name.substring(1);
    }
    return pkg;
  }
}

class _ContactsTab extends StatelessWidget {
  final List<String> contacts;
  final void Function(String) onRemove;
  final VoidCallback onAdd;
  const _ContactsTab({required this.contacts, required this.onRemove, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: contacts.isEmpty
          ? _EmptySection(
              icon: Icons.people_outline,
              title: 'No priority contacts',
              subtitle: 'Add contacts whose calls and messages\nalways come through Focus Mode.',
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              physics: const BouncingScrollPhysics(),
              itemCount: contacts.length,
              itemBuilder: (context, i) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ItemTile(
                  icon: Icons.person_outline,
                  title: contacts[i],
                  iconColor: AppTheme.accentWarm,
                  onRemove: () => onRemove(contacts[i]),
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: onAdd,
        icon: const Icon(Icons.person_add_outlined),
        label: const Text('Add Contact'),
        backgroundColor: AppTheme.primary,
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color iconColor;
  final VoidCallback onRemove;
  const _ItemTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.iconColor,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: AppTheme.textPrimary,
                    )),
                if (subtitle != null)
                  Text(subtitle!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textMuted,
                      )),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close_rounded, size: 18),
            color: AppTheme.textMuted,
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}

class _EmptySection extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _EmptySection({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.darkCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.darkBorder),
              ),
              child: Icon(icon, size: 40, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 20),
            Text(title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textSecondary,
                )),
            const SizedBox(height: 8),
            Text(subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: AppTheme.textMuted)),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../config/theme/app_theme.dart';
import '../../../domain/entities/classification_rule.dart';
import '../../../presentation/providers/classification_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rulesAsync = ref.watch(classificationRulesRefreshProvider);

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      appBar: AppBar(
        backgroundColor: AppTheme.darkSurface,
        title: const Text('Classification Rules'),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline_rounded),
            tooltip: 'Help',
            onPressed: () => _showHelp(context),
          ),
        ],
      ),
      body: rulesAsync.when(
        data: (rules) => _RulesList(rules: rules),
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppTheme.primary, strokeWidth: 2),
        ),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 40, color: AppTheme.danger),
              const SizedBox(height: 12),
              Text('Failed to load rules',
                  style: const TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(classificationRulesRefreshProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddRuleDialog(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Rule'),
        backgroundColor: AppTheme.primary,
      ),
    );
  }

  void _showHelp(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.darkCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppTheme.darkBorder),
        ),
        title: const Text('How Rules Work',
            style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700)),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HelpItem(icon: Icons.app_shortcut_outlined, text: 'Package Name — Match by app ID (e.g. com.instagram)'),
            SizedBox(height: 10),
            _HelpItem(icon: Icons.text_fields_outlined, text: 'Keyword — Match notification text'),
            SizedBox(height: 10),
            _HelpItem(icon: Icons.person_outline, text: 'Contact — Match by sender name'),
            SizedBox(height: 10),
            _HelpItem(icon: Icons.category_outlined, text: 'App Category — Match by app type'),
            SizedBox(height: 16),
            _HelpItem(icon: Icons.check_circle_outline, color: AppTheme.accent, text: 'Allow — Always let through'),
            SizedBox(height: 10),
            _HelpItem(icon: Icons.block_outlined, color: AppTheme.danger, text: 'Block — Always block'),
            SizedBox(height: 10),
            _HelpItem(icon: Icons.volume_off_outlined, color: AppTheme.textMuted, text: 'Silence — Deliver silently'),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _showAddRuleDialog(BuildContext context, WidgetRef ref) {
    String selectedType = 'packageName';
    String selectedAction = 'block';
    int priority = 100;
    final valueController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: AppTheme.darkCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppTheme.darkBorder),
          ),
          title: const Text('Add Rule',
              style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Type selector
                const _Label('Rule Type'),
                const SizedBox(height: 8),
                _TypeSelector(
                  selected: selectedType,
                  onSelect: (t) => setState(() => selectedType = t),
                ),
                const SizedBox(height: 16),

                // Value input
                const _Label('Match Value'),
                const SizedBox(height: 8),
                TextField(
                  controller: valueController,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: InputDecoration(
                    hintText: _hintForType(selectedType),
                    prefixIcon: Icon(
                      _iconForType(selectedType),
                      color: AppTheme.textMuted,
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Action selector
                const _Label('Action'),
                const SizedBox(height: 8),
                _ActionSelector(
                  selected: selectedAction,
                  onSelect: (a) => setState(() => selectedAction = a),
                ),
                const SizedBox(height: 16),

                // Priority slider
                _Label('Priority: $priority'),
                Slider(
                  value: priority.toDouble(),
                  min: 1,
                  max: 200,
                  divisions: 199,
                  activeColor: AppTheme.primary,
                  onChanged: (v) => setState(() => priority = v.round()),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final value = valueController.text.trim();
                if (value.isEmpty) return;

                final ruleType = RuleType.values.firstWhere(
                  (e) => e.toString().split('.').last == selectedType,
                );
                final ruleAction = RuleAction.values.firstWhere(
                  (e) => e.toString().split('.').last == selectedAction,
                );

                final rule = ClassificationRule(
                  id: const Uuid().v4(),
                  type: ruleType,
                  value: value,
                  action: ruleAction,
                  isEnabled: true,
                  createdAt: DateTime.now(),
                  priority: priority,
                );

                ref.read(classificationRulesRefreshProvider.notifier).addRule(rule);
                Navigator.pop(context);
              },
              child: const Text('Add Rule'),
            ),
          ],
        ),
      ),
    );
  }

  static String _hintForType(String type) {
    switch (type) {
      case 'packageName': return 'e.g. com.instagram';
      case 'keyword': return 'e.g. OTP, sale, urgent';
      case 'contact': return 'e.g. Mom, Boss';
      case 'appCategory': return 'e.g. social, finance';
      default: return '';
    }
  }

  static IconData _iconForType(String type) {
    switch (type) {
      case 'packageName': return Icons.app_shortcut_outlined;
      case 'keyword': return Icons.text_fields_outlined;
      case 'contact': return Icons.person_outlined;
      case 'appCategory': return Icons.category_outlined;
      default: return Icons.tune_outlined;
    }
  }
}

class _RulesList extends ConsumerWidget {
  final List<ClassificationRule> rules;
  const _RulesList({required this.rules});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (rules.isEmpty) {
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
                child: const Icon(Icons.rule_outlined, size: 40, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 20),
              const Text('No rules yet',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textSecondary,
                  )),
              const SizedBox(height: 8),
              const Text(
                'Add rules to control which notifications\nget through during Focus Mode.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
              ),
            ],
          ),
        ),
      );
    }

    // Group by action
    final enabled = rules.where((r) => r.isEnabled).toList();
    final disabled = rules.where((r) => !r.isEnabled).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      physics: const BouncingScrollPhysics(),
      children: [
        // Summary cards
        Row(
          children: [
            Expanded(child: _SummaryChip(
              label: 'Active', value: enabled.length, color: AppTheme.accent)),
            const SizedBox(width: 10),
            Expanded(child: _SummaryChip(
              label: 'Disabled', value: disabled.length, color: AppTheme.textMuted)),
            const SizedBox(width: 10),
            Expanded(child: _SummaryChip(
              label: 'Total', value: rules.length, color: AppTheme.primaryLight)),
          ],
        ),
        const SizedBox(height: 20),

        if (enabled.isNotEmpty) ...[
          _GroupHeader(title: 'Active Rules', count: enabled.length),
          const SizedBox(height: 10),
          ...enabled.map((r) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _RuleCard(
              rule: r,
              onDelete: () => ref.read(classificationRulesRefreshProvider.notifier).deleteRule(r.id),
              onToggle: () => ref.read(classificationRulesRefreshProvider.notifier)
                  .updateRule(r.copyWith(isEnabled: !r.isEnabled)),
            ),
          )),
        ],

        if (disabled.isNotEmpty) ...[
          const SizedBox(height: 10),
          _GroupHeader(title: 'Disabled', count: disabled.length),
          const SizedBox(height: 10),
          ...disabled.map((r) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _RuleCard(
              rule: r,
              onDelete: () => ref.read(classificationRulesRefreshProvider.notifier).deleteRule(r.id),
              onToggle: () => ref.read(classificationRulesRefreshProvider.notifier)
                  .updateRule(r.copyWith(isEnabled: !r.isEnabled)),
            ),
          )),
        ],

        const SizedBox(height: 20),
        const _DefaultRulesInfo(),
      ],
    );
  }
}

class _GroupHeader extends StatelessWidget {
  final String title;
  final int count;
  const _GroupHeader({required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppTheme.textMuted,
              letterSpacing: 0.5,
            )),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: AppTheme.darkCard,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppTheme.darkBorder),
          ),
          child: Text('$count',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.textMuted,
              )),
        ),
      ],
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  const _SummaryChip({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text('$value',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: color,
                letterSpacing: -0.5,
              )),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppTheme.textMuted,
              )),
        ],
      ),
    );
  }
}

class _RuleCard extends StatelessWidget {
  final ClassificationRule rule;
  final VoidCallback onDelete;
  final VoidCallback onToggle;
  const _RuleCard({required this.rule, required this.onDelete, required this.onToggle});

  Color _actionColor(RuleAction action) {
    switch (action) {
      case RuleAction.allow: return AppTheme.accent;
      case RuleAction.block: return AppTheme.danger;
      case RuleAction.delay: return AppTheme.warning;
      case RuleAction.silence: return AppTheme.textMuted;
    }
  }

  IconData _typeIcon(RuleType type) {
    switch (type) {
      case RuleType.packageName: return Icons.app_shortcut_outlined;
      case RuleType.keyword: return Icons.text_fields_outlined;
      case RuleType.contact: return Icons.person_outline;
      case RuleType.appCategory: return Icons.category_outlined;
    }
  }

  String _actionLabel(RuleAction action) {
    switch (action) {
      case RuleAction.allow: return 'Allow';
      case RuleAction.block: return 'Block';
      case RuleAction.delay: return 'Delay';
      case RuleAction.silence: return 'Silence';
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _actionColor(rule.action);
    final disabled = !rule.isEnabled;

    return AnimatedOpacity(
      opacity: disabled ? 0.5 : 1.0,
      duration: const Duration(milliseconds: 200),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.darkCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: disabled ? AppTheme.darkBorder : color.withOpacity(0.3),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(_typeIcon(rule.type), size: 18, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          rule.value,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: AppTheme.textPrimary,
                            decoration: disabled ? TextDecoration.lineThrough : null,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          _actionLabel(rule.action),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Text(
                        rule.type.toString().split('.').last,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textMuted,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Priority ${rule.priority}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                rule.isEnabled ? Icons.toggle_on_rounded : Icons.toggle_off_rounded,
                size: 28,
                color: rule.isEnabled ? AppTheme.primary : AppTheme.textMuted,
              ),
              onPressed: onToggle,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, size: 20),
              color: AppTheme.danger.withOpacity(0.7),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

class _DefaultRulesInfo extends StatelessWidget {
  const _DefaultRulesInfo();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _GroupHeader(title: 'Built-in Defaults', count: 3),
        const SizedBox(height: 10),
        _DefaultTile(
          icon: Icons.phone_outlined,
          color: AppTheme.accent,
          title: 'Calls & Messages',
          subtitle: 'Always allowed — uses contact whitelist',
        ),
        const SizedBox(height: 8),
        _DefaultTile(
          icon: Icons.security_outlined,
          color: AppTheme.info,
          title: 'OTP & Verification',
          subtitle: 'Always allowed — detected by keywords',
        ),
        const SizedBox(height: 8),
        _DefaultTile(
          icon: Icons.people_outline,
          color: AppTheme.warning,
          title: 'Social Media',
          subtitle: 'Blocked during focus — configurable',
        ),
      ],
    );
  }
}

class _DefaultTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  const _DefaultTile({required this.icon, required this.color, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: color,
                    )),
                Text(subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textMuted,
                    )),
              ],
            ),
          ),
          const Icon(Icons.lock_outline, size: 14, color: AppTheme.textMuted),
        ],
      ),
    );
  }
}

class _TypeSelector extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelect;
  const _TypeSelector({required this.selected, required this.onSelect});

  static const types = [
    ('packageName', Icons.app_shortcut_outlined, 'Package'),
    ('keyword', Icons.text_fields_outlined, 'Keyword'),
    ('contact', Icons.person_outline, 'Contact'),
    ('appCategory', Icons.category_outlined, 'Category'),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: types.map((t) {
        final isSelected = selected == t.$1;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: GestureDetector(
              onTap: () => onSelect(t.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.primary.withOpacity(0.15) : AppTheme.darkBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected ? AppTheme.primary : AppTheme.darkBorder,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(t.$2, size: 16, color: isSelected ? AppTheme.primaryLight : AppTheme.textMuted),
                    const SizedBox(height: 3),
                    Text(t.$3,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? AppTheme.primaryLight : AppTheme.textMuted,
                        )),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ActionSelector extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelect;
  const _ActionSelector({required this.selected, required this.onSelect});

  static const actions = [
    ('allow', Icons.check_circle_outline, 'Allow', AppTheme.accent),
    ('block', Icons.block_outlined, 'Block', AppTheme.danger),
    ('silence', Icons.volume_off_outlined, 'Silence', AppTheme.textMuted),
    ('delay', Icons.schedule_outlined, 'Delay', AppTheme.warning),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: actions.map((a) {
        final isSelected = selected == a.$1;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: GestureDetector(
              onTap: () => onSelect(a.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? a.$4.withOpacity(0.15) : AppTheme.darkBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected ? a.$4 : AppTheme.darkBorder,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(a.$2, size: 16, color: isSelected ? a.$4 : AppTheme.textMuted),
                    const SizedBox(height: 3),
                    Text(a.$3,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? a.$4 : AppTheme.textMuted,
                        )),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppTheme.textMuted,
          letterSpacing: 0.3,
        ));
  }
}

class _HelpItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  const _HelpItem({required this.icon, required this.text, this.color = AppTheme.textSecondary});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 10),
        Flexible(child: Text(text, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary))),
      ],
    );
  }
}

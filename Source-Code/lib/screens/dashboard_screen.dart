import 'package:flutter/material.dart';

import '../routes/app_routes.dart';
import '../services/firebase_service.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    this.onAddEntry,
    this.onViewPayslips,
    this.onOpenScripts,
    this.onOpenHistory,
  });

  final VoidCallback? onAddEntry;
  final VoidCallback? onViewPayslips;
  final VoidCallback? onOpenScripts;
  final VoidCallback? onOpenHistory;

  String _greetingForNow() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final displayName = FirebaseService.instance.currentUser?.displayName;
    final greetingName =
        (displayName != null && displayName.trim().isNotEmpty)
            ? displayName.trim()
            : 'there';

    const double currentSalary = 82000;
    const double targetSalary = 95000;
    const double progress = currentSalary / targetSalary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SalaryBase'),
        actions: [
          IconButton(
            tooltip: 'Salary Calculator',
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.calculator),
            icon: const Icon(Icons.calculate_outlined),
          ),
          IconButton(
            tooltip: 'Add salary entry',
            onPressed: onAddEntry,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Personalized Greeting
          Text(
            '${_greetingForNow()}, $greetingName 👋',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Know your worth, negotiate with confidence.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),

          // Salary Target Card
          Card(
            color: colors.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Salary Target',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                      Text(
                        '${(progress * 100).round()}%',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '\$${currentSalary.toStringAsFixed(0)} / \$${targetSalary.toStringAsFixed(0)}',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress.clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor:
                          colors.onPrimaryContainer.withValues(alpha: 0.16),
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '\$${(targetSalary - currentSalary).toStringAsFixed(0)} to reach your goal.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onPrimaryContainer.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: const [
              Expanded(
                child: StatCard(
                  title: 'Current Base',
                  value: '\$82,000',
                  icon: Icons.account_balance_wallet_outlined,
                  subtitle: 'Annualized',
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  title: 'Target Base',
                  value: '\$95,000',
                  icon: Icons.flag_outlined,
                  subtitle: '+15.8% goal',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Achievements
          SectionHeader(
            title: 'Achievements',
            actionLabel: 'Manage',
            onAction: () =>
                Navigator.of(context).pushNamed(AppRoutes.achievements),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 108,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: const [
                _AchievementBadge(
                  icon: Icons.verified_outlined,
                  title: 'First Entry',
                  subtitle: 'Profile started',
                ),
                SizedBox(width: 10),
                _AchievementBadge(
                  icon: Icons.trending_up_rounded,
                  title: '86% to Goal',
                  subtitle: 'Strong progress',
                ),
                SizedBox(width: 10),
                _AchievementBadge(
                  icon: Icons.record_voice_over_outlined,
                  title: 'Prep Ready',
                  subtitle: '2 scripts saved',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Negotiation Scripts
          SectionHeader(
            title: 'Negotiation Scripts',
            actionLabel: 'View all',
            onAction: onOpenScripts ??
                () => Navigator.of(context).pushNamed(AppRoutes.scripts),
          ),
          const SizedBox(height: 8),
          _ScriptTile(
            title: 'Annual Review Raise',
            subtitle: 'Highlight measurable impact & market benchmarks',
            onTap: onOpenScripts ??
                () => Navigator.of(context).pushNamed(AppRoutes.scripts),
          ),
          const SizedBox(height: 8),
          _ScriptTile(
            title: 'Counter-Offer Response',
            subtitle: 'Stay collaborative while anchoring your value',
            onTap: onOpenScripts ??
                () => Navigator.of(context).pushNamed(AppRoutes.scripts),
          ),
          const SizedBox(height: 24),

          // Negotiation History
          SectionHeader(
            title: 'Negotiation History',
            actionLabel: 'View all',
            onAction: onOpenHistory ??
                () => Navigator.of(context).pushNamed(AppRoutes.history),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.history_rounded, color: colors.primary),
                  title: const Text('Q4 Compensation Check-in'),
                  subtitle: const Text('Dec 2026 • Prepared counter-offer'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: onOpenHistory ??
                      () => Navigator.of(context).pushNamed(AppRoutes.history),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.history_rounded, color: colors.primary),
                  title: const Text('Mid-Year Review'),
                  subtitle: const Text('Jun 2026 • +8% base adjustment'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: onOpenHistory ??
                      () => Navigator.of(context).pushNamed(AppRoutes.history),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _AchievementBadge extends StatelessWidget {
  const _AchievementBadge({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SizedBox(
      width: 140,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: colors.primary, size: 22),
              const SizedBox(height: 8),
              Text(
                title,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScriptTile extends StatelessWidget {
  const _ScriptTile({
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colors.secondaryContainer,
          child: Icon(
            Icons.chat_bubble_outline_rounded,
            color: colors.onSecondaryContainer,
            size: 20,
          ),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

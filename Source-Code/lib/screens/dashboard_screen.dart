import 'package:flutter/material.dart';

import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    this.onAddEntry,
    this.onViewPayslips,
  });

  final VoidCallback? onAddEntry;
  final VoidCallback? onViewPayslips;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SalaryBase'),
        actions: [
          IconButton(
            tooltip: 'Add entry',
            onPressed: onAddEntry,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: theme.colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Current Monthly Net Pay',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '\$0.00',
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Add your first payslip to start tracking earnings.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer
                          .withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: const [
              Expanded(
                child: StatCard(
                  title: 'Gross Pay',
                  value: '\$0.00',
                  icon: Icons.account_balance_wallet_outlined,
                  subtitle: 'This month',
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  title: 'Deductions',
                  value: '\$0.00',
                  icon: Icons.receipt_long_outlined,
                  subtitle: 'Taxes & benefits',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Recent Activity',
            actionLabel: 'View all',
            onAction: onViewPayslips,
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('No salary records yet'),
              subtitle: const Text('Tap the Add tab to log your first entry.'),
              onTap: onAddEntry,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../models/negotiation_outcome.dart';
import '../services/firebase_service.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final useFirebase = FirebaseService.instance.isInitialized;

    return Scaffold(
      appBar: AppBar(title: const Text('Negotiation Analytics')),
      body: useFirebase
          ? StreamBuilder<List<NegotiationOutcome>>(
              stream: FirebaseService.instance.watchNegotiationOutcomes(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final items = snapshot.data ?? const [];
                return _AnalyticsBody(outcomes: items);
              },
            )
          : const _AnalyticsBody(outcomes: []),
    );
  }
}

class _AnalyticsBody extends StatelessWidget {
  const _AnalyticsBody({required this.outcomes});

  final List<NegotiationOutcome> outcomes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final total = outcomes.length;
    final accepted =
        outcomes.where((o) => o.status == NegotiationStatus.accepted).toList();
    final successful = accepted.length;
    final successRate = total > 0 ? (successful / total) * 100 : 0.0;

    final increases = accepted
        .where((o) => o.initialOffer > 0 && o.finalSalary > 0)
        .map((o) => ((o.finalSalary - o.initialOffer) / o.initialOffer) * 100)
        .toList();
    final avgIncrease = increases.isEmpty
        ? 0.0
        : increases.reduce((a, b) => a + b) / increases.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: StatCard(
                title: 'Total',
                value: '$total',
                icon: Icons.handshake_outlined,
                subtitle: 'Negotiations',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatCard(
                title: 'Successful',
                value: '$successful',
                icon: Icons.check_circle_outline,
                subtitle: '${successRate.toStringAsFixed(0)}% win rate',
                accentColor: Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        StatCard(
          title: 'Average Salary Increase',
          value: '+${avgIncrease.toStringAsFixed(1)}%',
          icon: Icons.trending_up_rounded,
          subtitle: 'From initial offer to final accepted salary',
          accentColor: colors.primary,
        ),
        const SizedBox(height: 24),
        const SectionHeader(title: 'Outcome Breakdown'),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: NegotiationStatus.values.map((status) {
                final count = outcomes.where((o) => o.status == status).length;
                final ratio = total > 0 ? count / total : 0.0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(status.label, style: theme.textTheme.labelLarge),
                          Text('$count'),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 10,
                          color: _statusColor(status, colors),
                          backgroundColor: colors.surfaceContainerHighest,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 24),
        const SectionHeader(title: 'Performance by Offer'),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: outcomes.take(5).map((item) {
                final maxSalary = [
                  item.initialOffer,
                  item.requestedSalary,
                  item.finalSalary,
                  1.0,
                ].reduce((a, b) => a > b ? a : b);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.companyName,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _MiniBar(
                        label: 'Initial',
                        value: item.initialOffer,
                        ratio: item.initialOffer / maxSalary,
                        color: colors.outline,
                      ),
                      const SizedBox(height: 4),
                      _MiniBar(
                        label: 'Final',
                        value: item.finalSalary > 0
                            ? item.finalSalary
                            : item.requestedSalary,
                        ratio: (item.finalSalary > 0
                                ? item.finalSalary
                                : item.requestedSalary) /
                            maxSalary,
                        color: colors.primary,
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Color _statusColor(NegotiationStatus status, ColorScheme colors) {
    switch (status) {
      case NegotiationStatus.accepted:
        return Colors.green;
      case NegotiationStatus.countered:
        return colors.tertiary;
      case NegotiationStatus.pending:
        return colors.primary;
      case NegotiationStatus.rejected:
        return colors.error;
    }
  }
}

class _MiniBar extends StatelessWidget {
  const _MiniBar({
    required this.label,
    required this.value,
    required this.ratio,
    required this.color,
  });

  final String label;
  final double value;
  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 48,
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio.clamp(0.0, 1.0),
              minHeight: 8,
              color: color,
              backgroundColor:
                  Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 58,
          child: Text(
            '\$${value.toStringAsFixed(0)}',
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ],
    );
  }
}

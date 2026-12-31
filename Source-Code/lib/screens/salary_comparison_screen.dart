import 'package:flutter/material.dart';

import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';

class SalaryComparisonScreen extends StatefulWidget {
  const SalaryComparisonScreen({super.key});

  @override
  State<SalaryComparisonScreen> createState() => _SalaryComparisonScreenState();
}

class _SalaryComparisonScreenState extends State<SalaryComparisonScreen> {
  final _expectedController = TextEditingController(text: '92000');
  final _offerController = TextEditingController(text: '86000');
  final _marketController = TextEditingController(text: '90000');

  double _expected = 92000;
  double _offer = 86000;
  double _market = 90000;

  @override
  void dispose() {
    _expectedController.dispose();
    _offerController.dispose();
    _marketController.dispose();
    super.dispose();
  }

  double _parse(String text) =>
      double.tryParse(text.trim().replaceAll(',', '')) ?? 0;

  void _update() {
    setState(() {
      _expected = _parse(_expectedController.text);
      _offer = _parse(_offerController.text);
      _market = _parse(_marketController.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final maxVal = [_expected, _offer, _market, 1.0]
        .reduce((a, b) => a > b ? a : b);
    final vsMarket = _offer - _market;
    final vsExpected = _offer - _expected;

    return Scaffold(
      appBar: AppBar(title: const Text('Salary Comparison')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionHeader(title: 'Enter Figures (Annual)'),
          const SizedBox(height: 12),
          TextField(
            controller: _expectedController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => _update(),
            decoration: const InputDecoration(
              labelText: 'Your Expected Salary',
              prefixIcon: Icon(Icons.flag_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _offerController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => _update(),
            decoration: const InputDecoration(
              labelText: 'Company Offer',
              prefixIcon: Icon(Icons.payments_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _marketController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => _update(),
            decoration: const InputDecoration(
              labelText: 'Market Salary (Manual)',
              prefixIcon: Icon(Icons.analytics_outlined),
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Visual Comparison'),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _ComparisonBar(
                    label: 'Expected Salary',
                    amount: _expected,
                    ratio: _expected / maxVal,
                    color: colors.primary,
                  ),
                  const SizedBox(height: 14),
                  _ComparisonBar(
                    label: 'Market Salary',
                    amount: _market,
                    ratio: _market / maxVal,
                    color: colors.tertiary,
                  ),
                  const SizedBox(height: 14),
                  _ComparisonBar(
                    label: 'Company Offer',
                    amount: _offer,
                    ratio: _offer / maxVal,
                    color: vsMarket >= 0 ? Colors.green : colors.error,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  title: 'Offer vs Market',
                  value:
                      '${vsMarket >= 0 ? '+' : '-'}\$${vsMarket.abs().toStringAsFixed(0)}',
                  icon: Icons.analytics_outlined,
                  subtitle: vsMarket >= 0 ? 'At/above market' : 'Below market',
                  accentColor: vsMarket >= 0 ? Colors.green : colors.error,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  title: 'Offer vs Expected',
                  value:
                      '${vsExpected >= 0 ? '+' : '-'}\$${vsExpected.abs().toStringAsFixed(0)}',
                  icon: Icons.compare_arrows_rounded,
                  subtitle:
                      vsExpected >= 0 ? 'Meets target' : 'Gap to negotiate',
                  accentColor: vsExpected >= 0 ? Colors.green : colors.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Tip: If the company offer is below the market salary, cite market benchmarks in your counter-offer.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ComparisonBar extends StatelessWidget {
  const _ComparisonBar({
    required this.label,
    required this.amount,
    required this.ratio,
    required this.color,
  });

  final String label;
  final double amount;
  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: theme.textTheme.labelLarge),
            Text(
              '\$${amount.toStringAsFixed(0)}',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: ratio.clamp(0.0, 1.0),
            minHeight: 12,
            color: color,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
          ),
        ),
      ],
    );
  }
}

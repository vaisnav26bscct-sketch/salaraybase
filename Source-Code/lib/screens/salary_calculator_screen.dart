import 'package:flutter/material.dart';

import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';

class SalaryCalculatorScreen extends StatefulWidget {
  const SalaryCalculatorScreen({super.key});

  @override
  State<SalaryCalculatorScreen> createState() => _SalaryCalculatorScreenState();
}

class _SalaryCalculatorScreenState extends State<SalaryCalculatorScreen> {
  final _currentController = TextEditingController(text: '75000');
  final _expectedController = TextEditingController(text: '90000');
  final _offeredController = TextEditingController(text: '86000');

  double _current = 75000;
  double _expected = 90000;
  double _offered = 86000;

  @override
  void dispose() {
    _currentController.dispose();
    _expectedController.dispose();
    _offeredController.dispose();
    super.dispose();
  }

  double _parse(String text) =>
      double.tryParse(text.trim().replaceAll(',', '')) ?? 0;

  void _recalculate() {
    setState(() {
      _current = _parse(_currentController.text);
      _expected = _parse(_expectedController.text);
      _offered = _parse(_offeredController.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final difference = _offered - _expected;
    final increaseBase = _current > 0 ? _current : _expected;
    final increasePercent =
        increaseBase > 0 ? ((_offered - increaseBase) / increaseBase) * 100 : 0.0;
    final offeredMonthly = _offered / 12;
    final expectedMonthly = _expected / 12;
    final isPositiveDiff = difference >= 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Salary Calculator')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionHeader(title: 'Enter Annual Salaries'),
          const SizedBox(height: 12),
          TextField(
            controller: _currentController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => _recalculate(),
            decoration: const InputDecoration(
              labelText: 'Current Annual Salary (optional)',
              prefixIcon: Icon(Icons.account_balance_wallet_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _expectedController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => _recalculate(),
            decoration: const InputDecoration(
              labelText: 'Expected Annual Salary',
              prefixIcon: Icon(Icons.flag_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _offeredController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => _recalculate(),
            decoration: const InputDecoration(
              labelText: 'Offered Annual Salary',
              prefixIcon: Icon(Icons.payments_outlined),
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Comparison Results'),
          const SizedBox(height: 12),
          Card(
            color: isPositiveDiff
                ? colors.primaryContainer
                : colors.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isPositiveDiff
                        ? 'Above Expected Salary'
                        : 'Gap vs. Expected Salary',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: isPositiveDiff
                          ? colors.onPrimaryContainer
                          : colors.onErrorContainer,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${isPositiveDiff ? '+' : '-'}\$${difference.abs().toStringAsFixed(0)} / year',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isPositiveDiff
                          ? colors.onPrimaryContainer
                          : colors.onErrorContainer,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  title: 'Increase %',
                  value:
                      '${increasePercent >= 0 ? '+' : ''}${increasePercent.toStringAsFixed(1)}%',
                  icon: Icons.trending_up_rounded,
                  subtitle: _current > 0 ? 'vs. Current' : 'vs. Expected',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  title: 'Offered Annual',
                  value: '\$${_offered.toStringAsFixed(0)}',
                  icon: Icons.calendar_today_outlined,
                  subtitle: 'Per year',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  title: 'Offered Monthly',
                  value: '\$${offeredMonthly.toStringAsFixed(0)}',
                  icon: Icons.payments_outlined,
                  subtitle: 'Before tax',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  title: 'Expected Monthly',
                  value: '\$${expectedMonthly.toStringAsFixed(0)}',
                  icon: Icons.flag_outlined,
                  subtitle: 'Before tax',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

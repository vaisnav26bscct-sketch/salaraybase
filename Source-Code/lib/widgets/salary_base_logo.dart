import 'package:flutter/material.dart';

/// Reusable brand logo mark for SalaryBase.
class SalaryBaseLogo extends StatelessWidget {
  const SalaryBaseLogo({
    super.key,
    this.size = 88,
    this.showLabel = true,
  });

  final double size;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colors.primary,
                colors.tertiary,
              ],
            ),
            borderRadius: BorderRadius.circular(size * 0.28),
            boxShadow: [
              BoxShadow(
                color: colors.primary.withValues(alpha: 0.28),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Center(
            child: Icon(
              Icons.account_balance_wallet_rounded,
              size: size * 0.5,
              color: colors.onPrimary,
            ),
          ),
        ),
        if (showLabel) ...[
          const SizedBox(height: 16),
          Text(
            'SalaryBase',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
              color: colors.onSurface,
            ),
          ),
        ],
      ],
    );
  }
}

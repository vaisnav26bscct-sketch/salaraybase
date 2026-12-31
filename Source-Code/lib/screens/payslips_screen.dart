import 'package:flutter/material.dart';

import '../widgets/empty_state_view.dart';

class PayslipsScreen extends StatelessWidget {
  const PayslipsScreen({super.key, this.onAddEntry});

  final VoidCallback? onAddEntry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payslips')),
      body: EmptyStateView(
        icon: Icons.description_outlined,
        title: 'No Payslips Saved',
        message: 'Your monthly salary entries and deductions will appear here.',
        buttonLabel: 'Add Salary Entry',
        onButtonPressed: onAddEntry,
      ),
    );
  }
}

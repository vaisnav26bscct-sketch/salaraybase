import 'package:flutter/material.dart';

import '../models/salary_entry.dart';
import '../services/firebase_service.dart';

class AddEntryScreen extends StatefulWidget {
  const AddEntryScreen({super.key});

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _monthController = TextEditingController();
  final _grossController = TextEditingController();
  final _deductionsController = TextEditingController();
  final _notesController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _monthController.dispose();
    _grossController.dispose();
    _deductionsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    final entry = SalaryEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      monthLabel: _monthController.text.trim(),
      grossPay: double.parse(_grossController.text.trim()),
      deductions: double.tryParse(_deductionsController.text.trim()) ?? 0.0,
      date: DateTime.now(),
      notes: _notesController.text.trim(),
    );

    await FirebaseService.instance.addSalaryEntry(entry);

    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          FirebaseService.instance.isInitialized
              ? 'Saved ${entry.monthLabel} to Firebase.'
              : 'Validated ${entry.monthLabel} (connect Firebase to sync).',
        ),
      ),
    );
    _formKey.currentState?.reset();
    _monthController.clear();
    _grossController.clear();
    _deductionsController.clear();
    _notesController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Salary Entry')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _monthController,
              decoration: const InputDecoration(
                labelText: 'Month / Period',
                hintText: 'e.g. December 2026',
                prefixIcon: Icon(Icons.calendar_today_outlined),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a period' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _grossController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Gross Pay',
                hintText: '0.00',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
              validator: (v) {
                final value = double.tryParse((v ?? '').trim());
                if (value == null || value <= 0) {
                  return 'Enter a valid gross amount';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _deductionsController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Deductions',
                hintText: '0.00',
                prefixIcon: Icon(Icons.remove_circle_outline),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                hintText: 'Bonus, overtime, or tax adjustments',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(_saving ? 'Saving...' : 'Save Entry'),
            ),
          ],
        ),
      ),
    );
  }
}

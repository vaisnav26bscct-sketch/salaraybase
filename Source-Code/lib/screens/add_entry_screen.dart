import 'package:flutter/material.dart';

import '../models/salary_entry.dart';
import '../services/firebase_service.dart';

class AddEntryScreen extends StatefulWidget {
  const AddEntryScreen({
    super.key,
    this.existingEntry,
    this.onSaved,
  });

  /// Pass an existing entry to switch the form into update mode.
  final SalaryEntry? existingEntry;
  final ValueChanged<SalaryEntry>? onSaved;

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _roleController;
  late final TextEditingController _companyController;
  late final TextEditingController _minSalaryController;
  late final TextEditingController _expectedSalaryController;
  late final TextEditingController _idealSalaryController;

  bool _saving = false;

  bool get _isEditing => widget.existingEntry != null;

  @override
  void initState() {
    super.initState();
    final entry = widget.existingEntry;
    _roleController = TextEditingController(text: entry?.jobRole ?? '');
    _companyController = TextEditingController(text: entry?.companyName ?? '');
    _minSalaryController = TextEditingController(
      text: entry != null ? entry.minSalary.toStringAsFixed(0) : '',
    );
    _expectedSalaryController = TextEditingController(
      text: entry != null ? entry.expectedSalary.toStringAsFixed(0) : '',
    );
    _idealSalaryController = TextEditingController(
      text: entry != null ? entry.idealSalary.toStringAsFixed(0) : '',
    );
  }

  @override
  void dispose() {
    _roleController.dispose();
    _companyController.dispose();
    _minSalaryController.dispose();
    _expectedSalaryController.dispose();
    _idealSalaryController.dispose();
    super.dispose();
  }

  double? _parseSalary(String text) =>
      double.tryParse(text.trim().replaceAll(',', ''));

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final minVal = _parseSalary(_minSalaryController.text)!;
    final expectedVal = _parseSalary(_expectedSalaryController.text)!;
    final idealVal = _parseSalary(_idealSalaryController.text)!;

    if (minVal > expectedVal || expectedVal > idealVal) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please ensure Minimum <= Expected <= Ideal salary.',
          ),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    final entry = SalaryEntry(
      id: widget.existingEntry?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      jobRole: _roleController.text.trim(),
      companyName: _companyController.text.trim(),
      minSalary: minVal,
      expectedSalary: expectedVal,
      idealSalary: idealVal,
      updatedAt: DateTime.now(),
    );

    try {
      await FirebaseService.instance.saveOrUpdateSalaryEntry(entry);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            FirebaseService.instance.isInitialized
                ? (_isEditing
                    ? 'Salary details updated in Firebase.'
                    : 'Salary details saved to Firebase.')
                : 'Validated ${entry.jobRole} (configure Firebase to sync).',
          ),
        ),
      );
      widget.onSaved?.call(entry);
      if (!_isEditing) {
        _formKey.currentState?.reset();
        _roleController.clear();
        _companyController.clear();
        _minSalaryController.clear();
        _expectedSalaryController.clear();
        _idealSalaryController.clear();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save entry: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Update Salary Entry' : 'Add Salary Entry'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _roleController,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Job Role',
                hintText: 'e.g. Senior Flutter Developer',
                prefixIcon: Icon(Icons.work_outline_rounded),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a job role' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _companyController,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Company Name',
                hintText: 'e.g. Acme Corp',
                prefixIcon: Icon(Icons.business_outlined),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Enter a company name'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _minSalaryController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Minimum Salary',
                hintText: '75000',
                prefixIcon: Icon(Icons.south_west_rounded),
              ),
              validator: (v) {
                final val = _parseSalary(v ?? '');
                if (val == null || val <= 0) {
                  return 'Enter a valid minimum salary';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _expectedSalaryController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Expected Salary',
                hintText: '85000',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
              validator: (v) {
                final val = _parseSalary(v ?? '');
                if (val == null || val <= 0) {
                  return 'Enter a valid expected salary';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _idealSalaryController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _save(),
              decoration: const InputDecoration(
                labelText: 'Ideal Salary',
                hintText: '95000',
                prefixIcon: Icon(Icons.north_east_rounded),
              ),
              validator: (v) {
                final val = _parseSalary(v ?? '');
                if (val == null || val <= 0) {
                  return 'Enter a valid ideal salary';
                }
                return null;
              },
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
                  : Icon(_isEditing ? Icons.update_rounded : Icons.save_outlined),
              label: Text(
                _saving
                    ? 'Saving...'
                    : (_isEditing ? 'Update Details' : 'Save Details'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

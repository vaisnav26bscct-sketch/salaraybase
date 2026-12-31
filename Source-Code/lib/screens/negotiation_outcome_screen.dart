import 'package:flutter/material.dart';

import '../models/negotiation_outcome.dart';
import '../services/firebase_service.dart';

class NegotiationOutcomeScreen extends StatefulWidget {
  const NegotiationOutcomeScreen({super.key});

  @override
  State<NegotiationOutcomeScreen> createState() =>
      _NegotiationOutcomeScreenState();
}

class _NegotiationOutcomeScreenState extends State<NegotiationOutcomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _companyController = TextEditingController();
  final _initialOfferController = TextEditingController();
  final _requestedController = TextEditingController();
  final _finalSalaryController = TextEditingController();

  NegotiationStatus _status = NegotiationStatus.pending;
  bool _saving = false;

  @override
  void dispose() {
    _companyController.dispose();
    _initialOfferController.dispose();
    _requestedController.dispose();
    _finalSalaryController.dispose();
    super.dispose();
  }

  double? _parse(String text) =>
      double.tryParse(text.trim().replaceAll(',', ''));

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    final outcome = NegotiationOutcome(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      companyName: _companyController.text.trim(),
      initialOffer: _parse(_initialOfferController.text)!,
      requestedSalary: _parse(_requestedController.text)!,
      finalSalary: _parse(_finalSalaryController.text) ?? 0.0,
      status: _status,
      updatedAt: DateTime.now(),
    );

    try {
      await FirebaseService.instance.saveNegotiationOutcome(outcome);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            FirebaseService.instance.isInitialized
                ? 'Negotiation outcome saved to Firebase.'
                : 'Validated ${outcome.companyName} (configure Firebase to sync).',
          ),
        ),
      );
      _formKey.currentState?.reset();
      _companyController.clear();
      _initialOfferController.clear();
      _requestedController.clear();
      _finalSalaryController.clear();
      setState(() => _status = NegotiationStatus.pending);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save outcome: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Negotiation Outcome')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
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
              controller: _initialOfferController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Initial Offer',
                hintText: '80000',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
              validator: (v) {
                final val = _parse(v ?? '');
                if (val == null || val <= 0) {
                  return 'Enter a valid initial offer';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _requestedController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Requested Salary',
                hintText: '92000',
                prefixIcon: Icon(Icons.flag_outlined),
              ),
              validator: (v) {
                final val = _parse(v ?? '');
                if (val == null || val <= 0) {
                  return 'Enter a valid requested salary';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _finalSalaryController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Final Salary (if decided)',
                hintText: '89000',
                prefixIcon: Icon(Icons.check_circle_outline),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<NegotiationStatus>(
              initialValue: _status,
              decoration: const InputDecoration(
                labelText: 'Negotiation Status',
                prefixIcon: Icon(Icons.track_changes_outlined),
              ),
              items: NegotiationStatus.values
                  .map(
                    (s) => DropdownMenuItem(value: s, child: Text(s.label)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _status = value);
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
                  : const Icon(Icons.save_outlined),
              label: Text(_saving ? 'Saving...' : 'Save Outcome'),
            ),
          ],
        ),
      ),
    );
  }
}

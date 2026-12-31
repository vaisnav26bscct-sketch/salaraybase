import 'package:flutter/material.dart';

import '../models/negotiation_outcome.dart';
import '../services/firebase_service.dart';
import '../widgets/empty_state_view.dart';

class NegotiationHistoryScreen extends StatefulWidget {
  const NegotiationHistoryScreen({super.key});

  @override
  State<NegotiationHistoryScreen> createState() =>
      _NegotiationHistoryScreenState();
}

class _NegotiationHistoryScreenState extends State<NegotiationHistoryScreen> {
  final _searchController = TextEditingController();
  NegotiationStatus? _statusFilter;
  final List<NegotiationOutcome> _localItems = [];

  bool get _useFirebase => FirebaseService.instance.isInitialized;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openEditor({NegotiationOutcome? existing}) async {
    final result = await showModalBottomSheet<NegotiationOutcome>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _OutcomeEditSheet(existing: existing),
    );
    if (result == null) return;

    await FirebaseService.instance.saveNegotiationOutcome(result);
    if (!_useFirebase) {
      setState(() {
        final idx = _localItems.indexWhere((e) => e.id == result.id);
        if (idx >= 0) {
          _localItems[idx] = result;
        } else {
          _localItems.insert(0, result);
        }
      });
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(existing == null ? 'Outcome added.' : 'Outcome updated.'),
      ),
    );
  }

  Future<void> _confirmDelete(NegotiationOutcome item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete negotiation?'),
        content: Text('Remove "${item.companyName}" from your history?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await FirebaseService.instance.deleteNegotiationOutcome(item.id);
    if (!_useFirebase) {
      setState(() => _localItems.removeWhere((e) => e.id == item.id));
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Negotiation deleted.')),
    );
  }

  Widget _buildList(List<NegotiationOutcome> items) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = items.where((item) {
      final matchesQuery =
          query.isEmpty || item.companyName.toLowerCase().contains(query);
      final matchesStatus =
          _statusFilter == null || item.status == _statusFilter;
      return matchesQuery && matchesStatus;
    }).toList();

    if (filtered.isEmpty) {
      return EmptyStateView(
        icon: Icons.history_rounded,
        title: 'No Matching Negotiations',
        message: 'Try adjusting your search or add a new negotiation outcome.',
        buttonLabel: 'Add Outcome',
        onButtonPressed: () => _openEditor(),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      itemCount: filtered.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = filtered[index];
        return Card(
          child: ListTile(
            title: Text(
              item.companyName,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Offer: \$${item.initialOffer.toStringAsFixed(0)} • '
                'Requested: \$${item.requestedSalary.toStringAsFixed(0)}'
                '${item.finalSalary > 0 ? ' • Final: \$${item.finalSalary.toStringAsFixed(0)}' : ''}\n'
                'Status: ${item.status.label}',
              ),
            ),
            isThreeLine: true,
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  _openEditor(existing: item);
                } else if (value == 'delete') {
                  _confirmDelete(item);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
            onTap: () => _openEditor(existing: item),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Negotiation History')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search by company name...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _statusFilter == null,
                  onSelected: (_) => setState(() => _statusFilter = null),
                ),
                const SizedBox(width: 8),
                ...NegotiationStatus.values.map(
                  (status) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(status.label),
                      selected: _statusFilter == status,
                      onSelected: (_) =>
                          setState(() => _statusFilter = status),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _useFirebase
                ? StreamBuilder<List<NegotiationOutcome>>(
                    stream:
                        FirebaseService.instance.watchNegotiationOutcomes(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }
                      return _buildList(snapshot.data ?? const []);
                    },
                  )
                : _buildList(_localItems),
          ),
        ],
      ),
    );
  }
}

class _OutcomeEditSheet extends StatefulWidget {
  const _OutcomeEditSheet({this.existing});

  final NegotiationOutcome? existing;

  @override
  State<_OutcomeEditSheet> createState() => _OutcomeEditSheetState();
}

class _OutcomeEditSheetState extends State<_OutcomeEditSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _companyController;
  late final TextEditingController _initialController;
  late final TextEditingController _requestedController;
  late final TextEditingController _finalController;
  late NegotiationStatus _status;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _companyController = TextEditingController(text: e?.companyName ?? '');
    _initialController = TextEditingController(
      text: e != null ? e.initialOffer.toStringAsFixed(0) : '',
    );
    _requestedController = TextEditingController(
      text: e != null ? e.requestedSalary.toStringAsFixed(0) : '',
    );
    _finalController = TextEditingController(
      text: e != null && e.finalSalary > 0
          ? e.finalSalary.toStringAsFixed(0)
          : '',
    );
    _status = e?.status ?? NegotiationStatus.pending;
  }

  @override
  void dispose() {
    _companyController.dispose();
    _initialController.dispose();
    _requestedController.dispose();
    _finalController.dispose();
    super.dispose();
  }

  double? _parse(String v) => double.tryParse(v.trim().replaceAll(',', ''));

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      NegotiationOutcome(
        id: widget.existing?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        companyName: _companyController.text.trim(),
        initialOffer: _parse(_initialController.text)!,
        requestedSalary: _parse(_requestedController.text)!,
        finalSalary: _parse(_finalController.text) ?? 0.0,
        status: _status,
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, bottomInset + 20),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.existing == null
                    ? 'Add Negotiation Outcome'
                    : 'Edit Negotiation Outcome',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _companyController,
                decoration: const InputDecoration(labelText: 'Company Name'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter a company name'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _initialController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Initial Offer'),
                validator: (v) =>
                    (_parse(v ?? '') ?? 0) <= 0 ? 'Enter a valid amount' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _requestedController,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'Requested Salary'),
                validator: (v) =>
                    (_parse(v ?? '') ?? 0) <= 0 ? 'Enter a valid amount' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _finalController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Final Salary (optional)',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<NegotiationStatus>(
                initialValue: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: NegotiationStatus.values
                    .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _status = v);
                },
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _save,
                child: Text(widget.existing == null ? 'Save' : 'Update'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

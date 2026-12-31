import 'package:flutter/material.dart';

import '../models/achievement.dart';
import '../routes/app_routes.dart';
import '../services/firebase_service.dart';
import '../widgets/empty_state_view.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  AchievementCategory? _selectedFilter;
  final List<Achievement> _localItems = [];

  bool get _useFirebase => FirebaseService.instance.isInitialized;

  IconData _iconFor(AchievementCategory category) {
    switch (category) {
      case AchievementCategory.academic:
        return Icons.school_outlined;
      case AchievementCategory.certifications:
        return Icons.workspace_premium_outlined;
      case AchievementCategory.projects:
        return Icons.code_rounded;
      case AchievementCategory.internships:
        return Icons.work_outline_rounded;
      case AchievementCategory.skills:
        return Icons.bolt_rounded;
    }
  }

  Future<void> _openEditor({Achievement? existing}) async {
    final result = await showModalBottomSheet<Achievement>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => _AchievementFormSheet(existing: existing),
    );
    if (result == null) return;

    try {
      await FirebaseService.instance.saveOrUpdateAchievement(result);
      if (!_useFirebase) {
        setState(() {
          final index = _localItems.indexWhere((a) => a.id == result.id);
          if (index >= 0) {
            _localItems[index] = result;
          } else {
            _localItems.insert(0, result);
          }
        });
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existing == null
                ? 'Achievement added.'
                : 'Achievement updated.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save: $e')),
      );
    }
  }

  Future<void> _confirmDelete(Achievement item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete achievement?'),
        content: Text('Remove "${item.title}" from your records?'),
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

    await FirebaseService.instance.deleteAchievement(item.id);
    if (!_useFirebase) {
      setState(() => _localItems.removeWhere((a) => a.id == item.id));
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Achievement deleted.')),
    );
  }

  Widget _buildList(List<Achievement> items) {
    final filtered = _selectedFilter == null
        ? items
        : items.where((a) => a.category == _selectedFilter).toList();

    if (filtered.isEmpty) {
      return EmptyStateView(
        icon: Icons.emoji_events_outlined,
        title: 'No Achievements Yet',
        message:
            'Add academic milestones, certifications, projects, internships, or skills.',
        buttonLabel: 'Add Achievement',
        onButtonPressed: () => _openEditor(),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      itemCount: filtered.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = filtered[index];
        final colors = Theme.of(context).colorScheme;
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: colors.secondaryContainer,
              child: Icon(
                _iconFor(item.category),
                color: colors.onSecondaryContainer,
              ),
            ),
            title: Text(
              item.title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              [
                item.category.label,
                if (item.organization.isNotEmpty) item.organization,
                if (item.dateLabel.isNotEmpty) item.dateLabel,
              ].join(' • '),
            ),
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
      appBar: AppBar(
        title: const Text('Achievements'),
        actions: [
          IconButton(
            tooltip: 'Evidence Builder',
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.evidenceBuilder),
            icon: const Icon(Icons.auto_awesome_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _selectedFilter == null,
                  onSelected: (_) => setState(() => _selectedFilter = null),
                ),
                const SizedBox(width: 8),
                ...AchievementCategory.values.map(
                  (category) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(category.label),
                      selected: _selectedFilter == category,
                      onSelected: (_) =>
                          setState(() => _selectedFilter = category),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _useFirebase
                ? StreamBuilder<List<Achievement>>(
                    stream: FirebaseService.instance.watchAchievements(),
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

class _AchievementFormSheet extends StatefulWidget {
  const _AchievementFormSheet({this.existing});

  final Achievement? existing;

  @override
  State<_AchievementFormSheet> createState() => _AchievementFormSheetState();
}

class _AchievementFormSheetState extends State<_AchievementFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late AchievementCategory _category;
  late final TextEditingController _titleController;
  late final TextEditingController _orgController;
  late final TextEditingController _dateController;
  late final TextEditingController _descController;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _category = existing?.category ?? AchievementCategory.academic;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _orgController = TextEditingController(text: existing?.organization ?? '');
    _dateController = TextEditingController(text: existing?.dateLabel ?? '');
    _descController = TextEditingController(text: existing?.description ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _orgController.dispose();
    _dateController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final achievement = Achievement(
      id: widget.existing?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      category: _category,
      organization: _orgController.text.trim(),
      dateLabel: _dateController.text.trim(),
      description: _descController.text.trim(),
      updatedAt: DateTime.now(),
    );
    Navigator.of(context).pop(achievement);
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
                    ? 'Add Achievement'
                    : 'Edit Achievement',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<AchievementCategory>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: AchievementCategory.values
                    .map(
                      (c) => DropdownMenuItem(value: c, child: Text(c.label)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'e.g. AWS Cloud Practitioner',
                  prefixIcon: Icon(Icons.title_rounded),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _orgController,
                decoration: const InputDecoration(
                  labelText: 'Organization / Issuer',
                  hintText: 'e.g. Amazon, University, Company',
                  prefixIcon: Icon(Icons.business_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _dateController,
                decoration: const InputDecoration(
                  labelText: 'Date / Year',
                  hintText: 'e.g. Dec 2026',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  hintText: 'Key impact, score, or skills gained',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _save,
                child: Text(
                  widget.existing == null ? 'Save Achievement' : 'Update',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

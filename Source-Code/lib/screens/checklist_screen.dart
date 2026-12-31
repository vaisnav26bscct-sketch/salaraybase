import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ChecklistItem {
  const _ChecklistItem({
    required this.id,
    required this.section,
    required this.title,
  });

  final String id;
  final String section;
  final String title;
}

class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  static const String _prefsKey = 'salarybase_checklist_done_ids';

  static const List<_ChecklistItem> _items = [
    _ChecklistItem(
      id: 'prep_1',
      section: 'Salary Preparation',
      title: 'Define minimum acceptable salary',
    ),
    _ChecklistItem(
      id: 'prep_2',
      section: 'Salary Preparation',
      title: 'Set expected and ideal salary targets',
    ),
    _ChecklistItem(
      id: 'ach_1',
      section: 'Achievement Collection',
      title: 'List academic milestones & certifications',
    ),
    _ChecklistItem(
      id: 'ach_2',
      section: 'Achievement Collection',
      title: 'Summarize key projects and internships (SAR)',
    ),
    _ChecklistItem(
      id: 'res_1',
      section: 'Salary Research',
      title: 'Benchmark market salary for your job role',
    ),
    _ChecklistItem(
      id: 'res_2',
      section: 'Salary Research',
      title: 'Compare offer against market range',
    ),
    _ChecklistItem(
      id: 'prac_1',
      section: 'Negotiation Practice',
      title: 'Rehearse answers to common HR questions',
    ),
    _ChecklistItem(
      id: 'prac_2',
      section: 'Negotiation Practice',
      title: 'Generate and review your counter-offer script',
    ),
  ];

  final Set<String> _completedIds = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_prefsKey) ?? const [];
    if (!mounted) return;
    setState(() {
      _completedIds
        ..clear()
        ..addAll(saved);
      _loading = false;
    });
  }

  Future<void> _toggleItem(String id, bool checked) async {
    setState(() {
      if (checked) {
        _completedIds.add(id);
      } else {
        _completedIds.remove(id);
      }
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefsKey, _completedIds.toList());
  }

  Future<void> _resetAll() async {
    setState(() => _completedIds.clear());
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKey);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final progress = _items.isEmpty ? 0.0 : _completedIds.length / _items.length;
    final sections = _items.map((e) => e.section).toSet().toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Preparation Checklist'),
        actions: [
          IconButton(
            tooltip: 'Reset checklist',
            onPressed: _completedIds.isEmpty ? null : _resetAll,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  color: colors.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Overall Progress',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                            Text(
                              '${_completedIds.length} / ${_items.length}',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            backgroundColor: colors.onPrimaryContainer
                                .withValues(alpha: 0.16),
                            color: colors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ...sections.map((section) {
                  final sectionItems =
                      _items.where((i) => i.section == section).toList();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            section,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Card(
                          child: Column(
                            children: sectionItems.map((item) {
                              final checked = _completedIds.contains(item.id);
                              return CheckboxListTile(
                                value: checked,
                                onChanged: (value) =>
                                    _toggleItem(item.id, value ?? false),
                                title: Text(
                                  item.title,
                                  style: TextStyle(
                                    decoration: checked
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class HrResponseTemplate {
  const HrResponseTemplate({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
  });

  final String id;
  final String category;
  final String title;
  final String body;
}

class HrResponsesScreen extends StatefulWidget {
  const HrResponsesScreen({super.key});

  @override
  State<HrResponsesScreen> createState() => _HrResponsesScreenState();
}

class _HrResponsesScreenState extends State<HrResponsesScreen> {
  static const List<HrResponseTemplate> _templates = [
    HrResponseTemplate(
      id: 'low_1',
      category: 'Low Offers',
      title: 'Polite Pushback on Low Offer',
      body:
          'Thank you for extending the offer. I am very excited about the role, '
          'but based on the scope of responsibilities and market rates, the '
          'compensation is lower than I anticipated. Is there flexibility to '
          'bring the base salary closer to my target range?',
    ),
    HrResponseTemplate(
      id: 'low_2',
      category: 'Low Offers',
      title: 'Explore Total Compensation',
      body:
          'I appreciate the offer and would love to make this work. If the base '
          'salary is fixed right now, could we discuss a signing bonus, earlier '
          'performance review, or additional equity/benefits to bridge the gap?',
    ),
    HrResponseTemplate(
      id: 'exp_1',
      category: 'Expected Salary',
      title: 'Deflect Early Salary Question',
      body:
          'I am focusing on finding the right role and team fit first. Once I '
          'have a fuller understanding of the responsibilities and total '
          'compensation package, I would be happy to discuss numbers. What is '
          'the budgeted range for this position?',
    ),
    HrResponseTemplate(
      id: 'exp_2',
      category: 'Expected Salary',
      title: 'Share a Researched Range',
      body:
          'Based on my research for similar roles in this market and the value '
          'I bring, I am targeting a range between \$X and \$Y. That said, I am '
          'open to considering the overall compensation package as a whole.',
    ),
    HrResponseTemplate(
      id: 'neg_1',
      category: 'Negotiations',
      title: 'Anchor with Achievements',
      body:
          'Given my recent track record of delivering measurable impact and the '
          'strengths I will bring from day one, I would like to propose a base '
          'salary of \$X. I am confident this reflects the value I can create.',
    ),
    HrResponseTemplate(
      id: 'neg_2',
      category: 'Negotiations',
      title: 'Request Time to Review',
      body:
          'Thank you for sharing the details of the offer. I am genuinely '
          'enthusiastic about joining the team. May I take 48 hours to review '
          'everything carefully and follow up with you?',
    ),
  ];

  String _selectedCategory = 'All';
  final Set<String> _bookmarkedIds = {};

  static const List<String> _filters = [
    'All',
    'Bookmarked',
    'Low Offers',
    'Expected Salary',
    'Negotiations',
  ];

  List<HrResponseTemplate> get _filteredTemplates {
    if (_selectedCategory == 'All') return _templates;
    if (_selectedCategory == 'Bookmarked') {
      return _templates.where((t) => _bookmarkedIds.contains(t.id)).toList();
    }
    return _templates.where((t) => t.category == _selectedCategory).toList();
  }

  Future<void> _copy(HrResponseTemplate item) async {
    await Clipboard.setData(ClipboardData(text: item.body));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied "${item.title}" to clipboard.')),
    );
  }

  void _toggleBookmark(String id) {
    setState(() {
      if (!_bookmarkedIds.add(id)) {
        _bookmarkedIds.remove(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final items = _filteredTemplates;

    return Scaffold(
      appBar: AppBar(title: const Text('HR Response Library')),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: _filters.map((filter) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(filter),
                    selected: _selectedCategory == filter,
                    onSelected: (_) =>
                        setState(() => _selectedCategory = filter),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text(
                      'No bookmarked responses yet.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final isBookmarked = _bookmarkedIds.contains(item.id);
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: isBookmarked
                                        ? 'Remove bookmark'
                                        : 'Bookmark',
                                    icon: Icon(
                                      isBookmarked
                                          ? Icons.bookmark_rounded
                                          : Icons.bookmark_outline_rounded,
                                      color: isBookmarked
                                          ? colors.primary
                                          : colors.onSurfaceVariant,
                                    ),
                                    onPressed: () => _toggleBookmark(item.id),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Chip(
                                label: Text(item.category),
                                visualDensity: VisualDensity.compact,
                                side: BorderSide(color: colors.outlineVariant),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                item.body,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  height: 1.45,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () => _copy(item),
                                  icon: const Icon(Icons.copy_rounded, size: 18),
                                  label: const Text('Copy'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

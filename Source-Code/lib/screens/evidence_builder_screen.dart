import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/section_header.dart';

class EvidenceBuilderScreen extends StatefulWidget {
  const EvidenceBuilderScreen({
    super.key,
    this.initialTitle = '',
  });

  final String initialTitle;

  @override
  State<EvidenceBuilderScreen> createState() => _EvidenceBuilderScreenState();
}

class _EvidenceBuilderScreenState extends State<EvidenceBuilderScreen> {
  late final TextEditingController _titleController;
  final _situationController = TextEditingController();
  final _actionController = TextEditingController();
  final _resultController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _situationController.dispose();
    _actionController.dispose();
    _resultController.dispose();
    super.dispose();
  }

  String _clean(String text) => text.trim().replaceAll(RegExp(r'\s+'), ' ');

  String get _generatedSummary {
    final title = _clean(_titleController.text);
    final situation = _clean(_situationController.text);
    final action = _clean(_actionController.text);
    final result = _clean(_resultController.text);

    if (situation.isEmpty && action.isEmpty && result.isEmpty) {
      return '';
    }

    final buffer = StringBuffer();
    if (title.isNotEmpty) {
      buffer.writeln('$title:');
    }
    final parts = <String>[];
    if (situation.isNotEmpty) {
      parts.add('In a situation where $situation');
    }
    if (action.isNotEmpty) {
      parts.add('I took action to $action');
    }
    if (result.isNotEmpty) {
      parts.add('resulting in $result');
    }
    buffer.write('${parts.join(', ')}.');
    return buffer.toString();
  }

  Future<void> _copySummary() async {
    final summary = _generatedSummary;
    if (summary.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: summary));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Professional summary copied to clipboard.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final summary = _generatedSummary;

    return Scaffold(
      appBar: AppBar(title: const Text('Evidence Builder')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Turn your achievements into compelling negotiation talking points using the Situation–Action–Result (SAR) framework.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Achievement Title (optional)',
              hintText: 'e.g. Reduced API latency across checkout',
              prefixIcon: Icon(Icons.emoji_events_outlined),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _situationController,
            maxLines: 2,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Situation',
              hintText: 'e.g. checkout response times spiked during peak sales',
              alignLabelWithHint: true,
              prefixIcon: Icon(Icons.info_outline),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _actionController,
            maxLines: 2,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Action',
              hintText: 'e.g. optimize database queries and add Redis caching',
              alignLabelWithHint: true,
              prefixIcon: Icon(Icons.build_outlined),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _resultController,
            maxLines: 2,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Result',
              hintText: 'e.g. a 42% faster checkout and 15% higher conversion',
              alignLabelWithHint: true,
              prefixIcon: Icon(Icons.trending_up_rounded),
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Generated Professional Summary'),
          const SizedBox(height: 10),
          Card(
            color: colors.primaryContainer.withValues(alpha: 0.6),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                summary.isEmpty
                    ? 'Start filling out Situation, Action, and Result above to preview your summary.'
                    : summary,
                style: theme.textTheme.bodyLarge?.copyWith(
                  height: 1.5,
                  color: summary.isEmpty
                      ? colors.onSurfaceVariant
                      : colors.onPrimaryContainer,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: summary.isEmpty ? null : _copySummary,
            icon: const Icon(Icons.copy_rounded),
            label: const Text('Copy Summary'),
          ),
        ],
      ),
    );
  }
}

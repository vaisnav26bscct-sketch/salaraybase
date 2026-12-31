import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/section_header.dart';

enum ScriptTone {
  collaborative('Collaborative'),
  confident('Confident'),
  email('Email Counter');

  const ScriptTone(this.label);
  final String label;
}

class NegotiationScriptScreen extends StatefulWidget {
  const NegotiationScriptScreen({super.key});

  @override
  State<NegotiationScriptScreen> createState() =>
      _NegotiationScriptScreenState();
}

class _NegotiationScriptScreenState extends State<NegotiationScriptScreen> {
  final _expectedController = TextEditingController(text: '95000');
  final _offeredController = TextEditingController(text: '86000');
  final _achievementsController = TextEditingController();

  ScriptTone _tone = ScriptTone.collaborative;

  @override
  void dispose() {
    _expectedController.dispose();
    _offeredController.dispose();
    _achievementsController.dispose();
    super.dispose();
  }

  String _formatAmount(String raw) {
    final cleaned = raw.trim().replaceAll(',', '');
    final value = double.tryParse(cleaned);
    if (value == null || value <= 0) return raw.trim();
    return '\$${value.toStringAsFixed(0)}';
  }

  String get _generatedScript {
    final expected = _formatAmount(_expectedController.text);
    final offered = _formatAmount(_offeredController.text);
    final achievements = _achievementsController.text.trim();

    final proofPoint = achievements.isNotEmpty
        ? 'Given my track record — including $achievements — '
        : 'Based on my experience and market benchmarks for this role, ';

    switch (_tone) {
      case ScriptTone.collaborative:
        return 'Thank you so much for the offer of $offered. I am really excited about the opportunity to join the team and contribute. '
            '${proofPoint}I was hoping we could explore getting closer to $expected. '
            'Is there flexibility to bridge that gap or adjust the total compensation package?';
      case ScriptTone.confident:
        return 'I appreciate the offer of $offered and look forward to delivering strong results here. '
            '${proofPoint}my target compensation for this role is $expected. '
            'If we can align on $expected, I would be delighted to accept and get started right away.';
      case ScriptTone.email:
        return 'Subject: Follow-up on Offer\n\n'
            'Hi [Hiring Manager Name],\n\n'
            'Thank you for extending the offer of $offered. I truly enjoyed meeting the team and am enthusiastic about the role.\n\n'
            '${proofPoint}I would like to respectfully request a base salary of $expected. '
            'I am confident in the value I will bring and would love to discuss how we can make this work.\n\n'
            'Best regards,\n[Your Name]';
    }
  }

  Future<void> _copyScript() async {
    await Clipboard.setData(ClipboardData(text: _generatedScript));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Negotiation script copied to clipboard.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Negotiation Script Generator')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionHeader(title: 'Your Details'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _offeredController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Offered Salary',
                    prefixIcon: Icon(Icons.payments_outlined),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _expectedController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Expected Salary',
                    prefixIcon: Icon(Icons.flag_outlined),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _achievementsController,
            maxLines: 3,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Key Achievements',
              hintText:
                  'e.g. led mobile migration cutting load times by 40%, AWS certified',
              alignLabelWithHint: true,
              prefixIcon: Icon(Icons.emoji_events_outlined),
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeader(title: 'Tone'),
          const SizedBox(height: 8),
          SegmentedButton<ScriptTone>(
            segments: ScriptTone.values
                .map(
                  (tone) => ButtonSegment(
                    value: tone,
                    label: Text(tone.label),
                  ),
                )
                .toList(),
            selected: {_tone},
            onSelectionChanged: (selection) =>
                setState(() => _tone = selection.first),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Generated Script'),
          const SizedBox(height: 10),
          Card(
            color: colors.primaryContainer.withValues(alpha: 0.6),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SelectableText(
                _generatedScript,
                style: theme.textTheme.bodyLarge?.copyWith(
                  height: 1.5,
                  color: colors.onPrimaryContainer,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _copyScript,
            icon: const Icon(Icons.copy_rounded),
            label: const Text('Copy Script'),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../widgets/section_header.dart';

class PracticeQuestion {
  const PracticeQuestion({
    required this.question,
    required this.sampleResponse,
  });

  final String question;
  final String sampleResponse;
}

class NegotiationPracticeScreen extends StatefulWidget {
  const NegotiationPracticeScreen({super.key});

  @override
  State<NegotiationPracticeScreen> createState() =>
      _NegotiationPracticeScreenState();
}

class _NegotiationPracticeScreenState extends State<NegotiationPracticeScreen> {
  static const List<PracticeQuestion> _questions = [
    PracticeQuestion(
      question: 'What are your salary expectations for this role?',
      sampleResponse:
          'Based on my research for similar roles and the value I bring, I am '
          'targeting a range of \$X to \$Y. I am open to discussing the full '
          'compensation package including bonuses and benefits.',
    ),
    PracticeQuestion(
      question: 'This offer is at the top of our budget. Why should we go higher?',
      sampleResponse:
          'I appreciate you sharing that. Given my recent track record of '
          'delivering measurable results and the immediate impact I can have '
          'here, I believe \$X reflects the value I will bring to the team.',
    ),
    PracticeQuestion(
      question: 'What is your current salary?',
      sampleResponse:
          'I prefer to focus on the value I can bring to this position rather '
          'than my current compensation. Based on the scope of this role, I am '
          'looking for a base salary in the range of \$X to \$Y.',
    ),
  ];

  int _index = 0;
  bool _showSample = false;
  List<String> _feedback = const [];
  final _answerController = TextEditingController();

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  void _changeQuestion(int delta) {
    final next = (_index + delta).clamp(0, _questions.length - 1);
    if (next == _index) return;
    setState(() {
      _index = next;
      _showSample = false;
      _feedback = const [];
      _answerController.clear();
    });
  }

  void _evaluateAnswer() {
    final text = _answerController.text.trim();
    final lower = text.toLowerCase();
    final tips = <String>[];

    if (text.length < 40) {
      tips.add(
        'Try adding more detail so your answer feels thoughtful and confident.',
      );
    }
    if (lower.contains('sorry') || lower.contains('just wondering')) {
      tips.add(
        'Avoid apologetic phrasing like "sorry" — state your value calmly and directly.',
      );
    }
    if (!lower.contains('value') &&
        !lower.contains('impact') &&
        !lower.contains('experience') &&
        !lower.contains('results')) {
      tips.add(
        'Anchor your request to your experience, measurable impact, or market value.',
      );
    }
    if (!lower.contains('range') &&
        !lower.contains('\$') &&
        !lower.contains('package') &&
        !lower.contains('flexibility')) {
      tips.add(
        'Consider referencing a researched range or total compensation package.',
      );
    }

    if (tips.isEmpty) {
      tips.add(
        'Great job! Your response is clear, confident, and focused on mutual value.',
      );
    }

    setState(() => _feedback = tips);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final current = _questions[_index];

    return Scaffold(
      appBar: AppBar(title: const Text('Negotiation Practice')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Question ${_index + 1} of ${_questions.length}',
            style: theme.textTheme.labelLarge?.copyWith(
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            color: colors.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                current.question,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.onPrimaryContainer,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _answerController,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Your Answer',
              hintText: 'Type how you would respond to HR...',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _evaluateAnswer,
                  icon: const Icon(Icons.rate_review_outlined),
                  label: const Text('Get Feedback'),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: () => setState(() => _showSample = !_showSample),
                icon: Icon(
                  _showSample
                      ? Icons.visibility_off_outlined
                      : Icons.lightbulb_outline,
                ),
                label: Text(_showSample ? 'Hide' : 'Sample'),
              ),
            ],
          ),
          if (_feedback.isNotEmpty) ...[
            const SizedBox(height: 20),
            const SectionHeader(title: 'Communication Feedback'),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _feedback
                      .map(
                        (tip) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.check_circle_outline,
                                size: 18,
                                color: colors.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(child: Text(tip)),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ],
          if (_showSample) ...[
            const SizedBox(height: 20),
            const SectionHeader(title: 'Sample Response'),
            const SizedBox(height: 8),
            Card(
              color: colors.secondaryContainer.withValues(alpha: 0.6),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  current.sampleResponse,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                onPressed: _index > 0 ? () => _changeQuestion(-1) : null,
                icon: const Icon(Icons.chevron_left),
                label: const Text('Previous'),
              ),
              TextButton.icon(
                onPressed: _index < _questions.length - 1
                    ? () => _changeQuestion(1)
                    : null,
                label: const Text('Next'),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../data/models/learning_evaluation.dart';
import '../../data/repositories/learning_progress_demo_repository.dart';

class EvaluationHistoryList extends StatefulWidget {
  const EvaluationHistoryList({super.key});

  @override
  State<EvaluationHistoryList> createState() => _EvaluationHistoryListState();
}

class _EvaluationHistoryListState extends State<EvaluationHistoryList> {
  EvaluationType? _selectedType;

  List<LearningEvaluation> get _filteredEvaluations {
    final evaluations = LearningProgressDemoRepository.evaluations;

    if (_selectedType == null) return evaluations;

    return evaluations.where((item) => item.type == _selectedType).toList();
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final evaluations = _filteredEvaluations;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildFilterChip('Semua', null),
            _buildFilterChip('Kuis', EvaluationType.quiz),
            _buildFilterChip('Latihan', EvaluationType.exercise),
            _buildFilterChip('Tugas', EvaluationType.assignment),
          ],
        ),
        const SizedBox(height: 14),
        if (evaluations.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: const Text('Belum ada riwayat evaluasi.'),
          )
        else
          ...evaluations.map(
            (evaluation) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _EvaluationHistoryCard(
                evaluation: evaluation,
                formattedDate: _formatDate(evaluation.completedAt),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildFilterChip(String label, EvaluationType? type) {
    return FilterChip(
      label: Text(label),
      selected: _selectedType == type,
      onSelected: (_) {
        setState(() {
          _selectedType = type;
        });
      },
    );
  }
}

class _EvaluationHistoryCard extends StatelessWidget {
  const _EvaluationHistoryCard({
    required this.evaluation,
    required this.formattedDate,
  });

  final LearningEvaluation evaluation;
  final String formattedDate;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final passed = evaluation.isPassed;
    final statusColor = passed ? Colors.green : Colors.orange;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _iconForType(evaluation.type),
              color: colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  evaluation.title,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  '${evaluation.subject} • ${evaluation.typeLabel}',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 4),
                Text(
                  formattedDate,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${evaluation.percentage.toStringAsFixed(0)}%',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold, color: statusColor),
              ),
              const SizedBox(height: 4),
              Text(
                passed ? 'Tuntas' : 'Perlu ditingkatkan',
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: statusColor),
              ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _iconForType(EvaluationType type) {
    switch (type) {
      case EvaluationType.quiz:
        return Icons.quiz_outlined;
      case EvaluationType.exercise:
        return Icons.edit_note_outlined;
      case EvaluationType.assignment:
        return Icons.assignment_outlined;
    }
  }
}

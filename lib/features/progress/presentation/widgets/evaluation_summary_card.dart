import 'package:flutter/material.dart';

import '../../data/repositories/learning_progress_demo_repository.dart';

class EvaluationSummaryCard extends StatelessWidget {
  const EvaluationSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final evaluations = LearningProgressDemoRepository.evaluations;
    final colorScheme = Theme.of(context).colorScheme;

    final completedCount = evaluations.length;
    final passedCount = evaluations.where((item) => item.isPassed).length;
    final averageScore = completedCount == 0
        ? 0.0
        : evaluations.map((item) => item.percentage).reduce((a, b) => a + b) /
              completedCount;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ringkasan Hasil Evaluasi',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Gambaran pencapaian dari evaluasi pembelajaranmu.',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = constraints.maxWidth >= 600
                  ? (constraints.maxWidth - 24) / 3
                  : (constraints.maxWidth - 12) / 2;

              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: itemWidth,
                    child: _EvaluationMetric(
                      icon: Icons.grade_outlined,
                      label: 'Rata-rata nilai',
                      value: '${averageScore.toStringAsFixed(1)}%',
                      color: colorScheme.primary,
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _EvaluationMetric(
                      icon: Icons.assignment_turned_in_outlined,
                      label: 'Evaluasi selesai',
                      value: '$completedCount',
                      color: colorScheme.tertiary,
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: _EvaluationMetric(
                      icon: Icons.check_circle_outline,
                      label: 'Evaluasi tuntas',
                      value: '$passedCount dari $completedCount',
                      color: Colors.green,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Text(
            'Evaluasi tuntas menggunakan nilai minimal 75%.',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _EvaluationMetric extends StatelessWidget {
  const _EvaluationMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      constraints: const BoxConstraints(minHeight: 112),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 10),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

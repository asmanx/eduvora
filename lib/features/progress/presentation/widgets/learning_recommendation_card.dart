import 'package:flutter/material.dart';

import '../../data/repositories/learning_progress_demo_repository.dart';

class LearningRecommendationCard extends StatelessWidget {
  const LearningRecommendationCard({super.key});

  @override
  Widget build(BuildContext context) {
    final evaluations = LearningProgressDemoRepository.evaluations;
    final colorScheme = Theme.of(context).colorScheme;

    final subjects = evaluations.map((item) => item.subject).toSet();

    final recommendations = subjects.map((subject) {
      final subjectEvaluations = evaluations
          .where((item) => item.subject == subject)
          .toList();

      final average =
          subjectEvaluations
              .map((item) => item.percentage)
              .reduce((a, b) => a + b) /
          subjectEvaluations.length;

      return _SubjectRecommendation(subject: subject, average: average);
    }).toList()..sort((a, b) => a.average.compareTo(b.average));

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
            'Saran untuk Belajar Berikutnya',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Prioritas belajar berdasarkan rata-rata hasil evaluasimu.',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          ...recommendations.map(
            (recommendation) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _RecommendationItem(recommendation: recommendation),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubjectRecommendation {
  const _SubjectRecommendation({required this.subject, required this.average});

  final String subject;
  final double average;

  String get message {
    if (average < 75) {
      return 'Prioritaskan mengulang materi dan kerjakan latihan tambahan.';
    }

    if (average < 85) {
      return 'Perbanyak latihan agar pemahaman semakin kuat.';
    }

    return 'Pertahankan pencapaian dan coba materi yang lebih menantang.';
  }

  String get priority {
    if (average < 75) return 'Prioritas';
    if (average < 85) return 'Pengembangan';
    return 'Pertahankan';
  }

  Color get priorityColor {
    if (average < 75) return Colors.orange;
    if (average < 85) return Colors.blue;
    return Colors.green;
  }

  IconData get priorityIcon {
    if (average < 75) return Icons.priority_high_rounded;
    if (average < 85) return Icons.trending_up;
    return Icons.check_circle_outline;
  }
}

class _RecommendationItem extends StatelessWidget {
  const _RecommendationItem({required this.recommendation});

  final _SubjectRecommendation recommendation;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final priorityColor = recommendation.priorityColor;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(recommendation.priorityIcon, color: priorityColor, size: 23),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recommendation.subject,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                Text(
                  recommendation.message,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                Text(
                  '${recommendation.average.toStringAsFixed(1)}% • ${recommendation.priority}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: priorityColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import '../models/learning_evaluation.dart';

class LearningProgressDemoRepository {
  static List<LearningEvaluation> get evaluations {
    final now = DateTime.now();

    return [
      LearningEvaluation(
        title: 'Kuis Dasar HTML',
        subject: 'Pemrograman Web',
        score: 88,
        totalScore: 100,
        type: EvaluationType.quiz,
        completedAt: now.subtract(const Duration(days: 2)),
      ),
      LearningEvaluation(
        title: 'Latihan Struktur Database',
        subject: 'Basis Data',
        score: 76,
        totalScore: 100,
        type: EvaluationType.exercise,
        completedAt: now.subtract(const Duration(days: 5)),
      ),
      LearningEvaluation(
        title: 'Tugas Analisis Sistem',
        subject: 'Analisis Sistem',
        score: 92,
        totalScore: 100,
        type: EvaluationType.assignment,
        completedAt: now.subtract(const Duration(days: 9)),
      ),
      LearningEvaluation(
        title: 'Kuis CSS Dasar',
        subject: 'Pemrograman Web',
        score: 68,
        totalScore: 100,
        type: EvaluationType.quiz,
        completedAt: now.subtract(const Duration(days: 13)),
      ),
      LearningEvaluation(
        title: 'Latihan Normalisasi',
        subject: 'Basis Data',
        score: 85,
        totalScore: 100,
        type: EvaluationType.exercise,
        completedAt: now.subtract(const Duration(days: 18)),
      ),
      LearningEvaluation(
        title: 'Tugas Perancangan Sistem',
        subject: 'Analisis Sistem',
        score: 74,
        totalScore: 100,
        type: EvaluationType.assignment,
        completedAt: now.subtract(const Duration(days: 23)),
      ),
      LearningEvaluation(
        title: 'Kuis JavaScript',
        subject: 'Pemrograman Web',
        score: 90,
        totalScore: 100,
        type: EvaluationType.quiz,
        completedAt: now.subtract(const Duration(days: 28)),
      ),
      LearningEvaluation(
        title: 'Latihan SQL',
        subject: 'Basis Data',
        score: 82,
        totalScore: 100,
        type: EvaluationType.exercise,
        completedAt: now.subtract(const Duration(days: 35)),
      ),
    ];
  }
}

enum EvaluationType { quiz, exercise, assignment }

class LearningEvaluation {
  const LearningEvaluation({
    required this.title,
    required this.subject,
    required this.score,
    required this.totalScore,
    required this.type,
    required this.completedAt,
  });

  final String title;
  final String subject;
  final double score;
  final double totalScore;
  final EvaluationType type;
  final DateTime completedAt;

  double get percentage {
    if (totalScore <= 0) return 0;
    return (score / totalScore * 100).clamp(0, 100);
  }

  bool get isPassed => percentage >= 75;

  String get typeLabel {
    switch (type) {
      case EvaluationType.quiz:
        return 'Kuis';
      case EvaluationType.exercise:
        return 'Latihan';
      case EvaluationType.assignment:
        return 'Tugas';
    }
  }
}

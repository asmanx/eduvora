import 'assessment_item.dart';

class StudentAssessmentSubmission {
  const StudentAssessmentSubmission({
    required this.id,
    required this.assessmentId,
    required this.studentUsername,
    required this.studentName,
    required this.submittedAt,
    required this.selectedOptions,
    required this.essayAnswers,
    required this.correctAnswerCount,
    required this.gradedQuestionCount,
    required this.earnedPoints,
    required this.maximumPoints,
    required this.essayPendingCount,
    required this.answeredQuestionCount,
    this.essayScores = const {},
    this.essayFeedback = const {},
    this.assignmentResponseText = '',
    this.assignmentAttachments = const [],
    this.assignmentScore,
    this.assignmentFeedback = '',
    this.assignmentGraded = false,
  });

  final String id;
  final String assessmentId;

  // Identitas siswa yang mengumpulkan Assessment.
  final String studentUsername;
  final String studentName;

  final DateTime submittedAt;

  // Jawaban untuk Assessment bertipe kuis.
  final Map<String, int> selectedOptions;
  final Map<String, String> essayAnswers;

  final int correctAnswerCount;
  final int gradedQuestionCount;
  final int earnedPoints;
  final int maximumPoints;
  final int essayPendingCount;
  final int answeredQuestionCount;

  // Nilai dan komentar guru berdasarkan ID soal esai.
  final Map<String, int> essayScores;
  final Map<String, String> essayFeedback;

  // Respons untuk Assessment bertipe tugas pengumpulan.
  final String assignmentResponseText;
  final List<AssessmentAttachment> assignmentAttachments;
  final int? assignmentScore;
  final String assignmentFeedback;
  final bool assignmentGraded;

  int get gradedEssayCount => essayScores.length;

  int get essayEarnedPoints {
    return essayScores.values.fold(0, (total, score) => total + score);
  }

  bool get needsManualGrading => essayPendingCount > 0;

  bool get isAssignmentGraded => assignmentGraded;

  double get multipleChoiceScore {
    if (maximumPoints == 0) return 0;
    return earnedPoints / maximumPoints * 100;
  }

  StudentAssessmentSubmission copyWith({
    int? essayPendingCount,
    Map<String, int>? essayScores,
    Map<String, String>? essayFeedback,
    String? assignmentResponseText,
    List<AssessmentAttachment>? assignmentAttachments,
    int? assignmentScore,
    bool clearAssignmentScore = false,
    String? assignmentFeedback,
    bool? assignmentGraded,
  }) {
    return StudentAssessmentSubmission(
      id: id,
      assessmentId: assessmentId,
      studentUsername: studentUsername,
      studentName: studentName,
      submittedAt: submittedAt,
      selectedOptions: selectedOptions,
      essayAnswers: essayAnswers,
      correctAnswerCount: correctAnswerCount,
      gradedQuestionCount: gradedQuestionCount,
      earnedPoints: earnedPoints,
      maximumPoints: maximumPoints,
      essayPendingCount: essayPendingCount ?? this.essayPendingCount,
      answeredQuestionCount: answeredQuestionCount,
      essayScores: Map.unmodifiable(essayScores ?? this.essayScores),
      essayFeedback: Map.unmodifiable(essayFeedback ?? this.essayFeedback),
      assignmentResponseText:
          assignmentResponseText ?? this.assignmentResponseText,
      assignmentAttachments:
          assignmentAttachments ?? this.assignmentAttachments,
      assignmentScore: clearAssignmentScore
          ? null
          : assignmentScore ?? this.assignmentScore,
      assignmentFeedback: assignmentFeedback ?? this.assignmentFeedback,
      assignmentGraded: assignmentGraded ?? this.assignmentGraded,
    );
  }
}

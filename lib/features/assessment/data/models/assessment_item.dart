enum AssessmentType { quiz, assignment }

enum AssessmentStatus { published, draft, closed }

enum AssessmentQuestionType { multipleChoice, essay }

class AssessmentOption {
  const AssessmentOption({required this.id, required this.text});

  final String id;
  final String text;
}

class AssessmentQuestion {
  const AssessmentQuestion({
    required this.id,
    required this.prompt,
    required this.type,
    this.options = const [],
    this.correctOptionIndex,
    this.points = 1,
  });

  final String id;
  final String prompt;
  final AssessmentQuestionType type;
  final List<AssessmentOption> options;
  final int? correctOptionIndex;
  final int points;
}

class AssessmentAttachment {
  const AssessmentAttachment({
    required this.name,
    required this.extension,
    required this.sizeBytes,
  });

  final String name;
  final String extension;
  final int sizeBytes;
}

class AssessmentItem {
  const AssessmentItem({
    required this.id,
    required this.title,
    required this.description,
    required this.questionCount,
    required this.durationMinutes,
    required this.participantCount,
    required this.submissionCount,
    required this.status,
    required this.createdAt,
    required this.dueDate,
    this.type = AssessmentType.quiz,
    this.classId,
    this.instruction = '',
    this.attemptLimit = 1,
    this.assignmentPoints = 100,
    this.questions = const [],
    this.attachments = const [],
  });

  final String id;
  final String title;
  final String description;
  final int questionCount;
  final int durationMinutes;
  final int participantCount;
  final int submissionCount;
  final AssessmentStatus status;
  final DateTime createdAt;
  final DateTime? dueDate;

  final AssessmentType type;
  final String? classId;
  final String instruction;
  final int attemptLimit;
  final int assignmentPoints;
  final List<AssessmentQuestion> questions;
  final List<AssessmentAttachment> attachments;

  bool get isQuiz => type == AssessmentType.quiz;

  bool get isAssignment => type == AssessmentType.assignment;

  double get completionRate {
    if (participantCount == 0) return 0;
    return submissionCount / participantCount;
  }

  AssessmentItem copyWith({
    AssessmentStatus? status,
    AssessmentType? type,
    String? instruction,
    int? assignmentPoints,
  }) {
    return AssessmentItem(
      id: id,
      title: title,
      description: description,
      questionCount: questionCount,
      durationMinutes: durationMinutes,
      participantCount: participantCount,
      submissionCount: submissionCount,
      status: status ?? this.status,
      createdAt: createdAt,
      dueDate: dueDate,
      type: type ?? this.type,
      classId: classId,
      instruction: instruction ?? this.instruction,
      attemptLimit: attemptLimit,
      assignmentPoints: assignmentPoints ?? this.assignmentPoints,
      questions: questions,
      attachments: attachments,
    );
  }
}

import '../models/assessment_item.dart';
import '../models/student_assessment_submission.dart';

class StudentAssessmentSubmissionRepository {
  StudentAssessmentSubmissionRepository._();

  // Penyimpanan sementara selama frontend masih menggunakan data dummy.
  // Data akan hilang ketika aplikasi dimulai ulang.
  // Setiap siswa memiliki submission sendiri untuk setiap Assessment.
  static final Map<String, StudentAssessmentSubmission> _submissions = {};

  static String _submissionKey(String assessmentId, String studentUsername) {
    return '$assessmentId::$studentUsername';
  }

  static StudentAssessmentSubmission? getSubmission(
    String assessmentId,
    String studentUsername,
  ) {
    return _submissions[_submissionKey(assessmentId, studentUsername)];
  }

  static bool hasSubmission(String assessmentId, String studentUsername) {
    return _submissions.containsKey(
      _submissionKey(assessmentId, studentUsername),
    );
  }

  static List<StudentAssessmentSubmission> getSubmissions(String assessmentId) {
    return _submissions.values
        .where((submission) => submission.assessmentId == assessmentId)
        .toList()
      ..sort((a, b) => a.submittedAt.compareTo(b.submittedAt));
  }

  static StudentAssessmentSubmission gradeEssay({
    required AssessmentItem assessment,
    required String studentUsername,
    required String questionId,
    required int score,
    required String feedback,
  }) {
    final submission = getSubmission(assessment.id, studentUsername);

    if (submission == null) {
      throw StateError('Submission siswa tidak ditemukan.');
    }

    AssessmentQuestion? targetQuestion;

    for (final question in assessment.questions) {
      if (question.id == questionId) {
        targetQuestion = question;
        break;
      }
    }

    if (targetQuestion == null) {
      throw ArgumentError('Soal tidak ditemukan.');
    }

    if (targetQuestion.type != AssessmentQuestionType.essay) {
      throw ArgumentError('Penilaian manual hanya berlaku untuk soal esai.');
    }

    final answer = submission.essayAnswers[questionId] ?? '';

    if (answer.trim().isEmpty) {
      throw StateError('Soal ini tidak memiliki jawaban esai.');
    }

    if (score < 0 || score > targetQuestion.points) {
      throw ArgumentError(
        'Nilai harus berada antara 0 sampai ${targetQuestion.points}.',
      );
    }

    final alreadyGraded = submission.essayScores.containsKey(questionId);

    final updatedScores = Map<String, int>.from(submission.essayScores);

    final updatedFeedback = Map<String, String>.from(submission.essayFeedback);

    updatedScores[questionId] = score;
    updatedFeedback[questionId] = feedback.trim();

    final updatedSubmission = submission.copyWith(
      essayPendingCount: alreadyGraded
          ? submission.essayPendingCount
          : (submission.essayPendingCount - 1).clamp(0, 999),
      essayScores: updatedScores,
      essayFeedback: updatedFeedback,
    );

    _submissions[_submissionKey(assessment.id, studentUsername)] =
        updatedSubmission;

    return updatedSubmission;
  }

  static StudentAssessmentSubmission gradeAssignment({
    required AssessmentItem assessment,
    required String studentUsername,
    required int score,
    required String feedback,
  }) {
    if (!assessment.isAssignment) {
      throw ArgumentError(
        'Penilaian ini hanya berlaku untuk tugas pengumpulan.',
      );
    }

    final submission = getSubmission(assessment.id, studentUsername);

    if (submission == null) {
      throw StateError('Submission siswa tidak ditemukan.');
    }

    if (score < 0 || score > assessment.assignmentPoints) {
      throw ArgumentError(
        'Nilai harus berada antara 0 sampai ${assessment.assignmentPoints}.',
      );
    }

    final updatedSubmission = submission.copyWith(
      assignmentScore: score,
      assignmentFeedback: feedback.trim(),
      assignmentGraded: true,
    );

    _submissions[_submissionKey(assessment.id, studentUsername)] =
        updatedSubmission;

    return updatedSubmission;
  }
  static StudentAssessmentSubmission submitAssignment({
    required AssessmentItem assessment,
    required String studentUsername,
    required String studentName,
    required String responseText,
    required List<AssessmentAttachment> attachments,
  }) {
    if (!assessment.isAssignment) {
      throw ArgumentError(
        'Pengumpulan ini hanya berlaku untuk tugas pengumpulan.',
      );
    }

    final normalizedUsername = studentUsername.trim();

    if (normalizedUsername.isEmpty) {
      throw ArgumentError('Identitas siswa tidak boleh kosong.');
    }

    final normalizedResponse = responseText.trim();

    if (normalizedResponse.isEmpty && attachments.isEmpty) {
      throw ArgumentError(
        'Isi jawaban atau tambahkan minimal satu lampiran.',
      );
    }

    final key = _submissionKey(assessment.id, normalizedUsername);

    if (_submissions.containsKey(key)) {
      throw StateError('Tugas ini sudah pernah kamu kumpulkan.');
    }

    final submission = StudentAssessmentSubmission(
      id: 'submission-${assessment.id}-${DateTime.now().microsecondsSinceEpoch}',
      assessmentId: assessment.id,
      studentUsername: normalizedUsername,
      studentName: studentName.trim().isEmpty
          ? normalizedUsername
          : studentName.trim(),
      submittedAt: DateTime.now(),
      selectedOptions: const {},
      essayAnswers: const {},
      correctAnswerCount: 0,
      gradedQuestionCount: 0,
      earnedPoints: 0,
      maximumPoints: assessment.assignmentPoints,
      essayPendingCount: 0,
      answeredQuestionCount: 0,
      assignmentResponseText: normalizedResponse,
      assignmentAttachments: List.unmodifiable(attachments),
    );

    _submissions[key] = submission;

    return submission;
  }
  static StudentAssessmentSubmission submit({
    required AssessmentItem assessment,
    required String studentUsername,
    required String studentName,
    required Map<String, int> selectedOptions,
    required Map<String, String> essayAnswers,
  }) {
    final normalizedUsername = studentUsername.trim();

    if (normalizedUsername.isEmpty) {
      throw ArgumentError('Identitas siswa tidak boleh kosong.');
    }

    final key = _submissionKey(assessment.id, normalizedUsername);

    if (_submissions.containsKey(key)) {
      throw StateError('Assessment ini sudah pernah kamu kumpulkan.');
    }

    final questionsById = {
      for (final question in assessment.questions) question.id: question,
    };

    // Validasi jawaban pilihan ganda.
    final validatedSelectedOptions = <String, int>{};

    for (final entry in selectedOptions.entries) {
      final question = questionsById[entry.key];

      if (question == null) {
        throw ArgumentError(
          'Soal pilihan ganda dengan ID ${entry.key} tidak ditemukan.',
        );
      }

      if (question.type != AssessmentQuestionType.multipleChoice) {
        throw ArgumentError(
          'Jawaban pilihan ganda tidak sesuai dengan jenis soal.',
        );
      }

      if (entry.value < 0 || entry.value >= question.options.length) {
        throw ArgumentError(
          'Pilihan jawaban untuk soal ${entry.key} tidak valid.',
        );
      }

      validatedSelectedOptions[entry.key] = entry.value;
    }

    // Validasi dan normalisasi jawaban esai.
    final validatedEssayAnswers = <String, String>{};

    for (final entry in essayAnswers.entries) {
      final question = questionsById[entry.key];

      if (question == null) {
        throw ArgumentError(
          'Soal esai dengan ID ${entry.key} tidak ditemukan.',
        );
      }

      if (question.type != AssessmentQuestionType.essay) {
        throw ArgumentError('Jawaban esai tidak sesuai dengan jenis soal.');
      }

      validatedEssayAnswers[entry.key] = entry.value.trim();
    }

    // Hanya soal pilihan ganda dengan kunci jawaban valid
    // yang dapat dinilai secara otomatis.
    final multipleChoiceQuestions = assessment.questions
        .where(
          (question) =>
              question.type == AssessmentQuestionType.multipleChoice &&
              question.correctOptionIndex != null &&
              question.correctOptionIndex! >= 0 &&
              question.correctOptionIndex! < question.options.length,
        )
        .toList();

    var correctAnswerCount = 0;
    var earnedPoints = 0;
    var maximumPoints = 0;

    for (final question in multipleChoiceQuestions) {
      maximumPoints += question.points;

      if (validatedSelectedOptions[question.id] ==
          question.correctOptionIndex) {
        correctAnswerCount++;
        earnedPoints += question.points;
      }
    }

    final essayQuestions = assessment.questions
        .where((question) => question.type == AssessmentQuestionType.essay)
        .toList();

    final essayPendingCount = essayQuestions
        .where(
          (question) => (validatedEssayAnswers[question.id] ?? '').isNotEmpty,
        )
        .length;

    final answeredQuestionCount = assessment.questions.where((question) {
      if (question.type == AssessmentQuestionType.multipleChoice) {
        return validatedSelectedOptions.containsKey(question.id);
      }

      return (validatedEssayAnswers[question.id] ?? '').isNotEmpty;
    }).length;

    final submission = StudentAssessmentSubmission(
      id: 'submission-${assessment.id}-${DateTime.now().microsecondsSinceEpoch}',
      assessmentId: assessment.id,
      studentUsername: normalizedUsername,
      studentName: studentName.trim().isEmpty
          ? normalizedUsername
          : studentName.trim(),
      submittedAt: DateTime.now(),
      selectedOptions: Map.unmodifiable(validatedSelectedOptions),
      essayAnswers: Map.unmodifiable(validatedEssayAnswers),
      correctAnswerCount: correctAnswerCount,
      gradedQuestionCount: multipleChoiceQuestions.length,
      earnedPoints: earnedPoints,
      maximumPoints: maximumPoints,
      essayPendingCount: essayPendingCount,
      answeredQuestionCount: answeredQuestionCount,
    );

    _submissions[key] = submission;

    return submission;
  }
}



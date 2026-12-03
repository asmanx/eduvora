import 'package:eduvora/features/assessment/data/models/assessment_item.dart';
import 'package:eduvora/features/assessment/data/repositories/student_assessment_submission_repository.dart';
import 'package:flutter_test/flutter_test.dart';

AssessmentItem _buildAssessment(String id) {
  return AssessmentItem(
    id: id,
    title: 'Assessment Pengujian',
    description: 'Assessment untuk unit test submission',
    questionCount: 2,
    durationMinutes: 45,
    participantCount: 1,
    submissionCount: 0,
    status: AssessmentStatus.published,
    createdAt: DateTime(2026, 11, 9),
    dueDate: DateTime(2026, 11, 15),
    questions: const [
      AssessmentQuestion(
        id: 'question-mcq',
        prompt: 'Pertanyaan pilihan ganda',
        type: AssessmentQuestionType.multipleChoice,
        options: [
          AssessmentOption(id: 'option-a', text: 'Pilihan A'),
          AssessmentOption(id: 'option-b', text: 'Pilihan B'),
          AssessmentOption(id: 'option-c', text: 'Pilihan C'),
        ],
        correctOptionIndex: 1,
        points: 5,
      ),
      AssessmentQuestion(
        id: 'question-essay',
        prompt: 'Pertanyaan esai',
        type: AssessmentQuestionType.essay,
        points: 10,
      ),
    ],
  );
}

void main() {
  group('StudentAssessmentSubmissionRepository.submit', () {
    late AssessmentItem assessment;

    setUp(() {
      final uniqueId = DateTime.now().microsecondsSinceEpoch;
      assessment = _buildAssessment('assessment-test-$uniqueId');
    });

    test('menolak ID soal pilihan ganda yang tidak ditemukan', () {
      expect(
        () => StudentAssessmentSubmissionRepository.submit(
          assessment: assessment,
          studentUsername: 'student-unknown-mcq',
          studentName: 'Siswa Pengujian',
          selectedOptions: {'question-unknown': 0},
          essayAnswers: const {},
        ),
        throwsArgumentError,
      );
    });

    test('menolak ID soal esai yang tidak ditemukan', () {
      expect(
        () => StudentAssessmentSubmissionRepository.submit(
          assessment: assessment,
          studentUsername: 'student-unknown-essay',
          studentName: 'Siswa Pengujian',
          selectedOptions: const {},
          essayAnswers: {'question-unknown': 'Jawaban pengujian'},
        ),
        throwsArgumentError,
      );
    });

    test('menolak jawaban pilihan ganda untuk soal esai', () {
      expect(
        () => StudentAssessmentSubmissionRepository.submit(
          assessment: assessment,
          studentUsername: 'student-wrong-mcq-type',
          studentName: 'Siswa Pengujian',
          selectedOptions: {'question-essay': 0},
          essayAnswers: const {},
        ),
        throwsArgumentError,
      );
    });

    test('menolak jawaban esai untuk soal pilihan ganda', () {
      expect(
        () => StudentAssessmentSubmissionRepository.submit(
          assessment: assessment,
          studentUsername: 'student-wrong-essay-type',
          studentName: 'Siswa Pengujian',
          selectedOptions: const {},
          essayAnswers: {'question-mcq': 'Jawaban pengujian'},
        ),
        throwsArgumentError,
      );
    });

    test('menolak indeks pilihan yang negatif', () {
      expect(
        () => StudentAssessmentSubmissionRepository.submit(
          assessment: assessment,
          studentUsername: 'student-negative-index',
          studentName: 'Siswa Pengujian',
          selectedOptions: {'question-mcq': -1},
          essayAnswers: const {},
        ),
        throwsArgumentError,
      );
    });

    test('menolak indeks pilihan di luar jumlah opsi', () {
      expect(
        () => StudentAssessmentSubmissionRepository.submit(
          assessment: assessment,
          studentUsername: 'student-out-of-range',
          studentName: 'Siswa Pengujian',
          selectedOptions: {'question-mcq': 3},
          essayAnswers: const {},
        ),
        throwsArgumentError,
      );
    });

    test('menyimpan jawaban valid dan menormalisasi data siswa', () {
      final submission = StudentAssessmentSubmissionRepository.submit(
        assessment: assessment,
        studentUsername: ' student-valid ',
        studentName: ' Nama Siswa ',
        selectedOptions: const {'question-mcq': 1},
        essayAnswers: const {'question-essay': '  Jawaban esai pengujian  '},
      );

      expect(submission.studentUsername, 'student-valid');
      expect(submission.studentName, 'Nama Siswa');

      expect(submission.selectedOptions, {'question-mcq': 1});
      expect(submission.essayAnswers, {
        'question-essay': 'Jawaban esai pengujian',
      });

      expect(submission.correctAnswerCount, 1);
      expect(submission.gradedQuestionCount, 1);
      expect(submission.earnedPoints, 5);
      expect(submission.maximumPoints, 5);
      expect(submission.essayPendingCount, 1);
      expect(submission.answeredQuestionCount, 2);

      expect(
        StudentAssessmentSubmissionRepository.getSubmission(
          assessment.id,
          'student-valid',
        ),
        isNotNull,
      );
    });

    test('mengizinkan submission tanpa jawaban', () {
      final submission = StudentAssessmentSubmissionRepository.submit(
        assessment: assessment,
        studentUsername: 'student-empty',
        studentName: 'Siswa Kosong',
        selectedOptions: const {},
        essayAnswers: const {},
      );

      expect(submission.selectedOptions, isEmpty);
      expect(submission.essayAnswers, isEmpty);
      expect(submission.correctAnswerCount, 0);
      expect(submission.earnedPoints, 0);
      expect(submission.essayPendingCount, 0);
      expect(submission.answeredQuestionCount, 0);
    });

    test('tidak menghitung jawaban esai yang hanya berisi spasi', () {
      final submission = StudentAssessmentSubmissionRepository.submit(
        assessment: assessment,
        studentUsername: 'student-whitespace',
        studentName: 'Siswa Spasi',
        selectedOptions: const {},
        essayAnswers: const {'question-essay': '     '},
      );

      expect(submission.essayAnswers['question-essay'], '');
      expect(submission.essayPendingCount, 0);
      expect(submission.answeredQuestionCount, 0);
    });
  });
}

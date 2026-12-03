import 'package:eduvora/features/assessment/data/models/assessment_item.dart';
import 'package:eduvora/features/assessment/data/repositories/student_assessment_submission_repository.dart';
import 'package:flutter_test/flutter_test.dart';

AssessmentItem _buildAssessment(String id) {
  return AssessmentItem(
    id: id,
    title: 'Assessment Penilaian Esai',
    description: 'Pengujian penilaian esai',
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
  group('StudentAssessmentSubmissionRepository.gradeEssay', () {
    late AssessmentItem assessment;
    const studentUsername = 'student-grading';

    setUp(() {
      final uniqueId = DateTime.now().microsecondsSinceEpoch;
      assessment = _buildAssessment('assessment-grading-$uniqueId');
    });

    void submitEssay({String answer = 'Jawaban esai siswa'}) {
      StudentAssessmentSubmissionRepository.submit(
        assessment: assessment,
        studentUsername: studentUsername,
        studentName: 'Siswa Pengujian',
        selectedOptions: const {},
        essayAnswers: {'question-essay': answer},
      );
    }

    test('menolak penilaian jika submission siswa tidak ditemukan', () {
      expect(
        () => StudentAssessmentSubmissionRepository.gradeEssay(
          assessment: assessment,
          studentUsername: studentUsername,
          questionId: 'question-essay',
          score: 8,
          feedback: 'Jawaban baik',
        ),
        throwsStateError,
      );
    });

    test('menolak ID soal yang tidak ditemukan', () {
      submitEssay();

      expect(
        () => StudentAssessmentSubmissionRepository.gradeEssay(
          assessment: assessment,
          studentUsername: studentUsername,
          questionId: 'question-unknown',
          score: 8,
          feedback: 'Jawaban baik',
        ),
        throwsArgumentError,
      );
    });

    test('menolak penilaian untuk soal pilihan ganda', () {
      submitEssay();

      expect(
        () => StudentAssessmentSubmissionRepository.gradeEssay(
          assessment: assessment,
          studentUsername: studentUsername,
          questionId: 'question-mcq',
          score: 4,
          feedback: 'Jawaban baik',
        ),
        throwsArgumentError,
      );
    });

    test('menolak penilaian jika jawaban esai kosong', () {
      submitEssay(answer: '   ');

      expect(
        () => StudentAssessmentSubmissionRepository.gradeEssay(
          assessment: assessment,
          studentUsername: studentUsername,
          questionId: 'question-essay',
          score: 8,
          feedback: 'Jawaban baik',
        ),
        throwsStateError,
      );
    });

    test('menolak nilai negatif', () {
      submitEssay();

      expect(
        () => StudentAssessmentSubmissionRepository.gradeEssay(
          assessment: assessment,
          studentUsername: studentUsername,
          questionId: 'question-essay',
          score: -1,
          feedback: 'Umpan balik',
        ),
        throwsArgumentError,
      );
    });

    test('menolak nilai melebihi poin maksimal soal', () {
      submitEssay();

      expect(
        () => StudentAssessmentSubmissionRepository.gradeEssay(
          assessment: assessment,
          studentUsername: studentUsername,
          questionId: 'question-essay',
          score: 11,
          feedback: 'Umpan balik',
        ),
        throwsArgumentError,
      );
    });

    test(
      'menyimpan nilai dan umpan balik serta mengurangi antrean penilaian',
      () {
        submitEssay();

        final gradedSubmission =
            StudentAssessmentSubmissionRepository.gradeEssay(
              assessment: assessment,
              studentUsername: studentUsername,
              questionId: 'question-essay',
              score: 8,
              feedback: '  Jawaban sudah baik.  ',
            );

        expect(gradedSubmission.essayScores['question-essay'], 8);
        expect(
          gradedSubmission.essayFeedback['question-essay'],
          'Jawaban sudah baik.',
        );
        expect(gradedSubmission.essayPendingCount, 0);
        expect(gradedSubmission.gradedEssayCount, 1);
        expect(gradedSubmission.essayEarnedPoints, 8);

        final savedSubmission =
            StudentAssessmentSubmissionRepository.getSubmission(
              assessment.id,
              studentUsername,
            );

        expect(savedSubmission, isNotNull);
        expect(savedSubmission!.essayScores['question-essay'], 8);
      },
    );

    test('mengubah nilai tanpa mengurangi antrean penilaian dua kali', () {
      submitEssay();

      StudentAssessmentSubmissionRepository.gradeEssay(
        assessment: assessment,
        studentUsername: studentUsername,
        questionId: 'question-essay',
        score: 8,
        feedback: 'Penilaian pertama',
      );

      final updatedSubmission =
          StudentAssessmentSubmissionRepository.gradeEssay(
            assessment: assessment,
            studentUsername: studentUsername,
            questionId: 'question-essay',
            score: 9,
            feedback: 'Penilaian diperbarui',
          );

      expect(updatedSubmission.essayScores['question-essay'], 9);
      expect(
        updatedSubmission.essayFeedback['question-essay'],
        'Penilaian diperbarui',
      );
      expect(updatedSubmission.essayPendingCount, 0);
      expect(updatedSubmission.gradedEssayCount, 1);
      expect(updatedSubmission.essayEarnedPoints, 9);
    });
  });
}

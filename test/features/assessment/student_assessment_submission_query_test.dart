import 'package:eduvora/features/assessment/data/models/assessment_item.dart';
import 'package:eduvora/features/assessment/data/repositories/student_assessment_submission_repository.dart';
import 'package:flutter_test/flutter_test.dart';

AssessmentItem _buildAssessment(String id) {
  return AssessmentItem(
    id: id,
    title: 'Assessment Query Test',
    description: 'Pengujian pengambilan submission',
    questionCount: 0,
    durationMinutes: 45,
    participantCount: 0,
    submissionCount: 0,
    status: AssessmentStatus.published,
    createdAt: DateTime(2026, 11, 9),
    dueDate: DateTime(2026, 11, 15),
    questions: const [],
  );
}

void _submit({required AssessmentItem assessment, required String username}) {
  StudentAssessmentSubmissionRepository.submit(
    assessment: assessment,
    studentUsername: username,
    studentName: 'Nama $username',
    selectedOptions: const {},
    essayAnswers: const {},
  );
}

void main() {
  group('StudentAssessmentSubmissionRepository query methods', () {
    late AssessmentItem assessment;
    late AssessmentItem anotherAssessment;

    setUp(() {
      final uniqueId = DateTime.now().microsecondsSinceEpoch;

      assessment = _buildAssessment('query-assessment-$uniqueId');
      anotherAssessment = _buildAssessment('other-assessment-$uniqueId');
    });

    test('getSubmission mengembalikan null sebelum pengumpulan', () {
      expect(
        StudentAssessmentSubmissionRepository.getSubmission(
          assessment.id,
          'student-query-a',
        ),
        isNull,
      );

      _submit(assessment: assessment, username: 'student-query-a');

      final submission = StudentAssessmentSubmissionRepository.getSubmission(
        assessment.id,
        'student-query-a',
      );

      expect(submission, isNotNull);
      expect(submission!.assessmentId, assessment.id);
      expect(submission.studentUsername, 'student-query-a');
    });

    test(
      'hasSubmission hanya mendeteksi pasangan Assessment dan siswa yang tepat',
      () {
        expect(
          StudentAssessmentSubmissionRepository.hasSubmission(
            assessment.id,
            'student-query-a',
          ),
          isFalse,
        );

        _submit(assessment: assessment, username: 'student-query-a');

        expect(
          StudentAssessmentSubmissionRepository.hasSubmission(
            assessment.id,
            'student-query-a',
          ),
          isTrue,
        );

        expect(
          StudentAssessmentSubmissionRepository.hasSubmission(
            assessment.id,
            'student-query-b',
          ),
          isFalse,
        );

        expect(
          StudentAssessmentSubmissionRepository.hasSubmission(
            anotherAssessment.id,
            'student-query-a',
          ),
          isFalse,
        );
      },
    );

    test(
      'getSubmissions hanya mengembalikan submission Assessment terkait',
      () {
        _submit(assessment: assessment, username: 'student-query-a');

        _submit(assessment: assessment, username: 'student-query-b');

        _submit(assessment: anotherAssessment, username: 'student-query-a');

        final submissions =
            StudentAssessmentSubmissionRepository.getSubmissions(assessment.id);

        expect(submissions, hasLength(2));
        expect(
          submissions.map((submission) => submission.studentUsername).toSet(),
          {'student-query-a', 'student-query-b'},
        );

        expect(
          submissions.every(
            (submission) => submission.assessmentId == assessment.id,
          ),
          isTrue,
        );
      },
    );

    test(
      'getSubmissions mengurutkan berdasarkan waktu pengumpulan paling awal',
      () async {
        _submit(assessment: assessment, username: 'student-first');

        await Future<void>.delayed(const Duration(milliseconds: 10));

        _submit(assessment: assessment, username: 'student-second');

        await Future<void>.delayed(const Duration(milliseconds: 10));

        _submit(assessment: assessment, username: 'student-third');

        final submissions =
            StudentAssessmentSubmissionRepository.getSubmissions(assessment.id);

        expect(
          submissions.map((submission) => submission.studentUsername).toList(),
          ['student-first', 'student-second', 'student-third'],
        );

        for (var i = 1; i < submissions.length; i++) {
          expect(
            submissions[i].submittedAt.isAfter(submissions[i - 1].submittedAt),
            isTrue,
          );
        }
      },
    );
  });
}

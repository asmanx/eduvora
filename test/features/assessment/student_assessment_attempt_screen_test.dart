import 'package:eduvora/features/assessment/data/models/assessment_item.dart';
import 'package:eduvora/features/assessment/data/repositories/assessment_demo_repository.dart';
import 'package:eduvora/features/assessment/data/repositories/student_assessment_submission_repository.dart';
import 'package:eduvora/features/assessment/presentation/screens/student_assessment_attempt_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

int _testCounter = 0;

AssessmentItem _createAssessment({
  required String id,
  required String classId,
  AssessmentStatus status = AssessmentStatus.published,
}) {
  return AssessmentItem(
    id: id,
    title: 'Evaluasi Widget Test',
    description: 'Assessment untuk pengujian layar pengerjaan.',
    questionCount: 2,
    durationMinutes: 30,
    participantCount: 1,
    submissionCount: 0,
    status: status,
    createdAt: DateTime(2026, 11, 9),
    dueDate: null,
    classId: classId,
    instruction: 'Jawablah seluruh pertanyaan dengan teliti.',
    attemptLimit: 1,
    questions: const [
      AssessmentQuestion(
        id: 'question-mcq',
        prompt: 'Apa kepanjangan dari HTML?',
        type: AssessmentQuestionType.multipleChoice,
        options: [
          AssessmentOption(id: 'option-1', text: 'HyperText Markup Language'),
          AssessmentOption(id: 'option-2', text: 'HighText Machine Language'),
        ],
        correctOptionIndex: 0,
        points: 5,
      ),
      AssessmentQuestion(
        id: 'question-essay',
        prompt: 'Jelaskan fungsi HTML!',
        type: AssessmentQuestionType.essay,
        points: 5,
      ),
    ],
    attachments: const [
      AssessmentAttachment(
        name: 'Materi Pendukung.pdf',
        extension: 'pdf',
        sizeBytes: 1024,
      ),
    ],
  );
}

void main() {
  late String classId;
  late String studentUsername;
  late AssessmentItem assessment;

  setUp(() {
    _testCounter++;

    final prefix = 'attempt-widget-$_testCounter';

    classId = 'class-$prefix';
    studentUsername = 'student-$prefix';

    assessment = _createAssessment(
      id: 'assessment-$prefix',
      classId: classId,
    );

    AssessmentDemoRepository.addAssessment(assessment);
  });

  Future<void> pumpScreen(WidgetTester tester, {
    String? assessmentId,
    String? screenClassId,
  }) async {

    await tester.pumpWidget(
      MaterialApp(
        home: StudentAssessmentAttemptScreen(
          classId: screenClassId ?? classId,
          assessmentId: assessmentId ?? assessment.id,
          studentUsername: studentUsername,
          studentName: 'Siswa Widget Test',
        ),
      ),
    );

    await tester.pump();
  }

  Future<void> reveal(
    WidgetTester tester,
    Finder finder,
  ) async {
    await tester.ensureVisible(finder);
    await tester.pump();
  }

  group('StudentAssessmentAttemptScreen', () {
    testWidgets('menampilkan informasi, instruksi, lampiran, dan soal', (
      tester,
    ) async {
      await pumpScreen(tester);

      expect(find.text(assessment.title), findsOneWidget);
      expect(find.text('Sisa waktu pengerjaan'), findsOneWidget);
      expect(find.text('Daftar Soal'), findsOneWidget);
      expect(find.text(assessment.instruction), findsOneWidget);
      expect(find.text('Materi Pendukung.pdf'), findsOneWidget);
      expect(find.text('Apa kepanjangan dari HTML?'), findsOneWidget);
      expect(find.text('Jelaskan fungsi HTML!'), findsOneWidget);
      expect(find.text('HyperText Markup Language'), findsOneWidget);
      expect(find.text('Tuliskan jawabanmu di sini...'), findsOneWidget);
      expect(find.text('Kumpulkan Jawaban'), findsOneWidget);
    });

    testWidgets('menolak menampilkan Assessment yang tidak tersedia', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        assessmentId: 'assessment-tidak-ditemukan-$_testCounter',
      );

      expect(
        find.text('Assessment tidak ditemukan atau belum diterbitkan.'),
        findsOneWidget,
      );

      expect(find.text('Kumpulkan Jawaban'), findsNothing);
    });

    testWidgets('menolak membuka Assessment dari kelas yang berbeda', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        screenClassId: 'kelas-lain-$_testCounter',
      );

      expect(
        find.text('Assessment tidak ditemukan atau belum diterbitkan.'),
        findsOneWidget,
      );

      expect(find.text('Kumpulkan Jawaban'), findsNothing);
    });

    testWidgets('konfirmasi menampilkan jumlah soal yang belum dijawab', (
      tester,
    ) async {
      await pumpScreen(tester);

      final submitButton = find.text('Kumpulkan Jawaban');
      await reveal(tester, submitButton);
      await tester.tap(submitButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Kumpulkan Assessment?'), findsOneWidget);
      expect(
        find.text(
          'Masih ada 2 soal yang belum dijawab. '
          'Apakah kamu tetap ingin mengumpulkan jawaban?',
        ),
        findsOneWidget,
      );

      expect(
        StudentAssessmentSubmissionRepository.getSubmission(
          assessment.id,
          studentUsername,
        ),
        isNull,
      );

      await tester.tap(find.text('Periksa Kembali'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Kumpulkan Assessment?'), findsNothing);
      expect(
        StudentAssessmentSubmissionRepository.hasSubmission(
          assessment.id,
          studentUsername,
        ),
        isFalse,
      );
    });

    testWidgets('menyimpan jawaban pilihan ganda dan esai setelah konfirmasi', (
      tester,
    ) async {
      await pumpScreen(tester);

      final mcqOption = find.text('HyperText Markup Language');
      await reveal(tester, mcqOption);
      await tester.tap(mcqOption);
      await tester.pump();

      final essayField = find.byType(TextField);
      await reveal(tester, essayField);
      await tester.enterText(
        essayField,
        'HTML digunakan untuk menyusun struktur halaman web.',
      );
      await tester.pump();

      final submitButton = find.text('Kumpulkan Jawaban');
      await reveal(tester, submitButton);
      await tester.tap(submitButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.text(
          'Semua soal sudah dijawab. Kumpulkan jawaban sekarang?',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Ya, Kumpulkan'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final submission =
          StudentAssessmentSubmissionRepository.getSubmission(
            assessment.id,
            studentUsername,
          );

      expect(submission, isNotNull);
      expect(submission!.studentName, 'Siswa Widget Test');
      expect(submission.selectedOptions['question-mcq'], 0);
      expect(
        submission.essayAnswers['question-essay'],
        'HTML digunakan untuk menyusun struktur halaman web.',
      );
      expect(submission.answeredQuestionCount, 2);
      expect(submission.correctAnswerCount, 1);
      expect(submission.earnedPoints, 5);
      expect(submission.maximumPoints, 5);
      expect(submission.essayPendingCount, 1);
    });
  });
}


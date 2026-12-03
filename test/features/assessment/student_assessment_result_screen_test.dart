import 'package:eduvora/features/assessment/data/models/assessment_item.dart';
import 'package:eduvora/features/assessment/data/repositories/assessment_demo_repository.dart';
import 'package:eduvora/features/assessment/data/repositories/student_assessment_submission_repository.dart';
import 'package:eduvora/features/assessment/presentation/screens/student_assessment_result_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

int _testCounter = 0;

AssessmentItem _createAssessment({
  required String id,
  required String classId,
}) {
  return AssessmentItem(
    id: id,
    title: 'Evaluasi Hasil Widget Test',
    description: 'Assessment untuk pengujian hasil siswa.',
    questionCount: 2,
    durationMinutes: 30,
    participantCount: 1,
    submissionCount: 1,
    status: AssessmentStatus.published,
    createdAt: DateTime(2026, 11, 9),
    dueDate: null,
    classId: classId,
    questions: const [
      AssessmentQuestion(
        id: 'question-mcq',
        prompt: 'Apa kepanjangan dari HTML?',
        type: AssessmentQuestionType.multipleChoice,
        options: [
          AssessmentOption(
            id: 'option-1',
            text: 'HyperText Markup Language',
          ),
          AssessmentOption(
            id: 'option-2',
            text: 'HighText Machine Language',
          ),
        ],
        correctOptionIndex: 0,
        points: 5,
      ),
      AssessmentQuestion(
        id: 'question-essay',
        prompt: 'Jelaskan fungsi HTML!',
        type: AssessmentQuestionType.essay,
        points: 10,
      ),
    ],
  );
}

void main() {
  late String classId;
  late String studentUsername;
  late AssessmentItem assessment;

  const studentName = 'Siswa Hasil Widget Test';
  const essayAnswer = 'HTML digunakan untuk menyusun struktur halaman web.';

  setUp(() {
    _testCounter++;

    final prefix = 'result-widget-$_testCounter';

    classId = 'class-$prefix';
    studentUsername = 'student-$prefix';

    assessment = _createAssessment(
      id: 'assessment-$prefix',
      classId: classId,
    );

    AssessmentDemoRepository.addAssessment(assessment);
  });

  void submitAnswers() {
    StudentAssessmentSubmissionRepository.submit(
      assessment: assessment,
      studentUsername: studentUsername,
      studentName: studentName,
      selectedOptions: const {
        'question-mcq': 0,
      },
      essayAnswers: const {
        'question-essay': essayAnswer,
      },
    );
  }

  Future<void> pumpScreen(
    WidgetTester tester, {
    String? assessmentId,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: StudentAssessmentResultScreen(
          classId: classId,
          assessmentId: assessmentId ?? assessment.id,
          studentUsername: studentUsername,
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  group('StudentAssessmentResultScreen', () {
    testWidgets('menampilkan fallback jika hasil belum tersedia', (
      tester,
    ) async {
      await pumpScreen(tester);

      expect(find.text('Hasil Assessment'), findsOneWidget);
      expect(
        find.text('Hasil Assessment belum tersedia.'),
        findsOneWidget,
      );

      expect(find.text(assessment.title), findsNothing);
      expect(find.text('Nilai pilihan ganda'), findsNothing);
    });

    testWidgets('menampilkan nilai pilihan ganda dan status esai pending', (
      tester,
    ) async {
      submitAnswers();

      await pumpScreen(tester);

      expect(find.text('Assessment dikumpulkan'), findsOneWidget);
      expect(find.text(assessment.title), findsOneWidget);

      expect(find.text('Nilai pilihan ganda'), findsOneWidget);
      expect(find.text('100'), findsOneWidget);

      expect(
        find.text(
          '1 jawaban benar dari 1 soal pilihan ganda yang dinilai.',
        ),
        findsOneWidget,
      );

      expect(find.text('Nilai akhir'), findsNothing);

      expect(find.text('Ringkasan pengerjaan'), findsOneWidget);
      expect(find.text('Total soal'), findsOneWidget);
      expect(find.text('Soal dijawab'), findsOneWidget);
      expect(find.text('Esai menunggu penilaian'), findsOneWidget);

      expect(find.text('Menunggu penilaian guru'), findsOneWidget);
      expect(
        find.text(
          '1 jawaban esai menunggu diperiksa oleh guru. '
          'Nilai akhir belum tersedia.',
        ),
        findsOneWidget,
      );

      expect(find.text(essayAnswer), findsNothing);
    });

    testWidgets('menampilkan nilai akhir dan ulasan setelah esai dinilai', (
      tester,
    ) async {
      submitAnswers();

      final gradedSubmission =
          StudentAssessmentSubmissionRepository.gradeEssay(
        assessment: assessment,
        studentUsername: studentUsername,
        questionId: 'question-essay',
        score: 8,
        feedback: 'Jawaban sudah baik.',
      );

      expect(gradedSubmission.essayPendingCount, 0);
      expect(gradedSubmission.gradedEssayCount, 1);
      expect(gradedSubmission.essayEarnedPoints, 8);

      await pumpScreen(tester);

      expect(find.text('Nilai akhir'), findsOneWidget);
      expect(find.text('87'), findsOneWidget);
      expect(find.text('13 dari 15 poin'), findsOneWidget);

      expect(find.text('Menunggu penilaian guru'), findsNothing);

      expect(find.text('Hasil penilaian esai'), findsOneWidget);
      expect(find.text('Jelaskan fungsi HTML!'), findsOneWidget);
      expect(find.text(essayAnswer), findsOneWidget);
      expect(find.text('Nilai: 8 / 10'), findsOneWidget);

      expect(find.text('Umpan balik guru'), findsOneWidget);
      expect(find.text('Jawaban sudah baik.'), findsOneWidget);
    });

    testWidgets('menampilkan fallback jika Assessment tidak ditemukan', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        assessmentId: 'assessment-tidak-ditemukan-$_testCounter',
      );

      expect(find.text('Hasil Assessment'), findsOneWidget);
      expect(
        find.text('Hasil Assessment belum tersedia.'),
        findsOneWidget,
      );

      expect(find.text('Nilai pilihan ganda'), findsNothing);
      expect(find.text('Hasil penilaian esai'), findsNothing);
    });
  });
}

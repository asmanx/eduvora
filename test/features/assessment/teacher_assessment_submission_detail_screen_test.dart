import 'package:eduvora/features/assessment/data/models/assessment_item.dart';
import 'package:eduvora/features/assessment/data/repositories/assessment_demo_repository.dart';
import 'package:eduvora/features/assessment/data/repositories/student_assessment_submission_repository.dart';
import 'package:eduvora/features/assessment/presentation/screens/teacher_assessment_submission_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AssessmentItem assessment;
  late String studentUsername;

  setUp(() {
    final uniqueId = DateTime.now().microsecondsSinceEpoch;
    studentUsername = 'student-$uniqueId';

    assessment = AssessmentItem(
      id: 'assessment-$uniqueId',
      title: 'Evaluasi Basis Data Widget Test',
      description: 'Evaluasi materi basis data.',
      questionCount: 1,
      durationMinutes: 45,
      participantCount: 20,
      submissionCount: 1,
      status: AssessmentStatus.published,
      createdAt: DateTime(2026, 11, 9),
      dueDate: DateTime(2026, 11, 15),
      classId: 'class-$uniqueId',
      instruction: 'Jawablah pertanyaan dengan jelas.',
      questions: const [
        AssessmentQuestion(
          id: 'essay-question',
          prompt: 'Jelaskan pengertian basis data relasional.',
          type: AssessmentQuestionType.essay,
          points: 10,
        ),
      ],
    );

    AssessmentDemoRepository.addAssessment(assessment);

    StudentAssessmentSubmissionRepository.submit(
      assessment: assessment,
      studentUsername: studentUsername,
      studentName: 'Siswa Pengujian',
      selectedOptions: const {},
      essayAnswers: const {
        'essay-question': 'Basis data relasional menyimpan data dalam tabel.',
      },
    );
  });

  Future<void> pumpScreen(
    WidgetTester tester, {
    String? assessmentId,
    String? username,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => TeacherAssessmentSubmissionDetailScreen(
                        assessmentId: assessmentId ?? assessment.id,
                        studentUsername: username ?? studentUsername,
                      ),
                    ),
                  );
                },
                child: const Text('Buka Penilaian'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Penilaian'));
    await tester.pumpAndSettle();
  }

  group('Teacher Assessment Submission Detail Screen', () {
    testWidgets('menampilkan pesan ketika data pengumpulan tidak ditemukan', (
      tester,
    ) async {
      await pumpScreen(tester, username: 'username-tidak-ditemukan');

      expect(find.text('Penilaian Esai'), findsOneWidget);
      expect(
        find.text('Data pengumpulan siswa tidak ditemukan.'),
        findsOneWidget,
      );
    });

    testWidgets('menampilkan identitas siswa dan jawaban esai', (tester) async {
      await pumpScreen(tester);

      expect(find.text('Siswa Pengujian'), findsOneWidget);
      expect(find.text(studentUsername), findsOneWidget);
      expect(find.text('Evaluasi Basis Data Widget Test'), findsOneWidget);
      expect(find.text('Jawaban Esai'), findsOneWidget);
      expect(
        find.text('Jelaskan pengertian basis data relasional.'),
        findsOneWidget,
      );
      expect(
        find.text('Basis data relasional menyimpan data dalam tabel.'),
        findsOneWidget,
      );
      expect(find.text('1 jawaban esai menunggu penilaian'), findsOneWidget);
      expect(find.text('Simpan Penilaian'), findsOneWidget);
    });

    testWidgets('menolak nilai yang melebihi poin maksimal', (tester) async {
      await pumpScreen(tester);

      await tester.enterText(find.byType(TextField).at(0), '11');
      await tester.ensureVisible(find.text('Simpan Penilaian'));
      await tester.tap(find.text('Simpan Penilaian'));
      await tester.pump();

      expect(
        find.text('Nilai soal harus diisi antara 0 sampai 10 poin.'),
        findsOneWidget,
      );

      final submission = StudentAssessmentSubmissionRepository.getSubmission(
        assessment.id,
        studentUsername,
      );

      expect(submission, isNotNull);
      expect(submission!.essayPendingCount, 1);
      expect(submission.essayScores.containsKey('essay-question'), isFalse);
    });

    testWidgets('menyimpan nilai dan umpan balik yang valid', (tester) async {
      await pumpScreen(tester);

      await tester.enterText(find.byType(TextField).at(0), '8');
      await tester.enterText(
        find.byType(TextField).at(1),
        'Penjelasan sudah baik dan cukup jelas.',
      );

      await tester.ensureVisible(find.text('Simpan Penilaian'));
      await tester.tap(find.text('Simpan Penilaian'));
      await tester.pumpAndSettle();

      expect(find.text('Buka Penilaian'), findsOneWidget);

      final submission = StudentAssessmentSubmissionRepository.getSubmission(
        assessment.id,
        studentUsername,
      );

      expect(submission, isNotNull);
      expect(submission!.essayScores['essay-question'], 8);
      expect(
        submission.essayFeedback['essay-question'],
        'Penjelasan sudah baik dan cukup jelas.',
      );
      expect(submission.essayPendingCount, 0);
      expect(submission.gradedEssayCount, 1);
    });
  });
}

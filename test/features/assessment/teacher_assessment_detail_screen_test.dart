import 'package:eduvora/features/assessment/data/models/assessment_item.dart';
import 'package:eduvora/features/assessment/data/repositories/assessment_demo_repository.dart';
import 'package:eduvora/features/assessment/data/repositories/student_assessment_submission_repository.dart';
import 'package:eduvora/features/assessment/presentation/screens/teacher_assessment_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

AssessmentItem _createAssessment({
  required String id,
  required String classId,
  int participantCount = 20,
}) {
  return AssessmentItem(
    id: id,
    title: 'Evaluasi Basis Data Widget Test',
    description: 'Evaluasi materi basis data untuk pengujian.',
    questionCount: 2,
    durationMinutes: 45,
    participantCount: participantCount,
    submissionCount: 0,
    status: AssessmentStatus.published,
    createdAt: DateTime(2026, 11, 9),
    dueDate: DateTime(2026, 11, 15),
    classId: classId,
    instruction: 'Kerjakan seluruh soal dengan teliti.',
    attemptLimit: 1,
    questions: const [
      AssessmentQuestion(
        id: 'question-mcq',
        prompt: 'Apa fungsi primary key?',
        type: AssessmentQuestionType.multipleChoice,
        options: [
          AssessmentOption(id: 'option-a', text: 'Identitas unik'),
          AssessmentOption(id: 'option-b', text: 'Relasi tabel'),
        ],
        correctOptionIndex: 0,
        points: 5,
      ),
      AssessmentQuestion(
        id: 'question-essay',
        prompt: 'Jelaskan fungsi foreign key.',
        type: AssessmentQuestionType.essay,
        points: 10,
      ),
    ],
  );
}

void main() {
  late String classId;
  late AssessmentItem assessment;

  setUp(() {
    final uniqueId = DateTime.now().microsecondsSinceEpoch;

    classId = 'teacher-detail-test-$uniqueId';
    assessment = _createAssessment(id: '$classId-assessment', classId: classId);

    AssessmentDemoRepository.addAssessment(assessment);
  });

  Future<void> pumpScreen(WidgetTester tester, {String? assessmentId}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: TeacherAssessmentDetailScreen(
          classId: classId,
          assessmentId: assessmentId ?? assessment.id,
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  group('TeacherAssessmentDetailScreen', () {
    testWidgets('menampilkan fallback ketika Assessment tidak ditemukan', (
      tester,
    ) async {
      await pumpScreen(tester, assessmentId: '$classId-assessment-tidak-ada');

      expect(find.text('Detail Assessment'), findsOneWidget);
      expect(find.text('Assessment tidak ditemukan.'), findsOneWidget);
    });

    testWidgets('menampilkan informasi dan ringkasan Assessment', (
      tester,
    ) async {
      await pumpScreen(tester);

      expect(find.text(assessment.title), findsOneWidget);
      expect(find.text(assessment.description), findsOneWidget);

      expect(find.text('Ringkasan Pengerjaan'), findsOneWidget);
      expect(find.text('Total Peserta'), findsOneWidget);
      expect(find.text('Mengumpulkan'), findsOneWidget);
      expect(find.text('Belum Selesai'), findsOneWidget);

      expect(find.text('Progres Pengumpulan'), findsOneWidget);
      expect(
        find.text('0 dari 20 siswa telah mengumpulkan jawaban.'),
        findsOneWidget,
      );

      expect(find.text('Daftar Siswa'), findsOneWidget);
      expect(find.text('Struktur Soal'), findsOneWidget);
    });

    testWidgets('menampilkan empty state ketika belum ada pengumpulan', (
      tester,
    ) async {
      await pumpScreen(tester);

      expect(
        find.text('Belum ada siswa yang mengumpulkan jawaban.'),
        findsOneWidget,
      );

      expect(find.text('Menampilkan 0 dari 20 siswa'), findsOneWidget);
    });

    testWidgets('menampilkan progres dan siswa yang perlu dinilai', (
      tester,
    ) async {
      StudentAssessmentSubmissionRepository.submit(
        assessment: assessment,
        studentUsername: '$classId-student',
        studentName: 'Siswa Pengujian Detail',
        selectedOptions: const {'question-mcq': 0},
        essayAnswers: const {
          'question-essay': 'Foreign key menghubungkan tabel.',
        },
      );

      await pumpScreen(tester);

      expect(
        find.text('1 dari 20 siswa telah mengumpulkan jawaban.'),
        findsOneWidget,
      );

      expect(find.text('Siswa Pengujian Detail'), findsOneWidget);
      expect(find.text('Menunggu penilaian esai'), findsOneWidget);
      expect(find.text('Menampilkan 1 dari 20 siswa'), findsOneWidget);
    });
  });
}

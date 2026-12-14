import 'package:eduvora/features/assessment/data/models/assessment_item.dart';
import 'package:eduvora/features/assessment/data/repositories/assessment_demo_repository.dart';
import 'package:eduvora/features/assessment/presentation/screens/teacher_assessment_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

AssessmentItem _createAssessment({
  required String id,
  required String classId,
  required String title,
  required String description,
  required AssessmentStatus status,
}) {
  return AssessmentItem(
    id: id,
    title: title,
    description: description,
    questionCount: 5,
    durationMinutes: 30,
    participantCount: 20,
    submissionCount: 10,
    status: status,
    createdAt: DateTime(2026, 11, 9),
    dueDate: DateTime(2026, 11, 20),
    classId: classId,
    instruction: 'Instruksi pengujian',
    attemptLimit: 2,
    questions: const [],
    attachments: const [],
  );
}

void main() {
  late String classId;
  late AssessmentItem activeAssessment;
  late AssessmentItem draftAssessment;
  late AssessmentItem closedAssessment;
  late AssessmentItem otherClassAssessment;

  setUp(() {
    classId = 'teacher-list-test-${DateTime.now().microsecondsSinceEpoch}';

    activeAssessment = _createAssessment(
      id: '$classId-active',
      classId: classId,
      title: 'Kuis Aktif Widget Test',
      description: 'Materi basis data untuk pengujian',
      status: AssessmentStatus.published,
    );

    draftAssessment = _createAssessment(
      id: '$classId-draft',
      classId: classId,
      title: 'Kuis Draf Widget Test',
      description: 'Materi pemrograman untuk pengujian',
      status: AssessmentStatus.draft,
    );

    closedAssessment = _createAssessment(
      id: '$classId-closed',
      classId: classId,
      title: 'Kuis Ditutup Widget Test',
      description: 'Materi jaringan untuk pengujian',
      status: AssessmentStatus.closed,
    );

    otherClassAssessment = _createAssessment(
      id: '$classId-other',
      classId: '$classId-other-class',
      title: 'Kuis Kelas Lain Widget Test',
      description: 'Assessment dari kelas berbeda',
      status: AssessmentStatus.published,
    );

    AssessmentDemoRepository.addAssessment(activeAssessment);
    AssessmentDemoRepository.addAssessment(draftAssessment);
    AssessmentDemoRepository.addAssessment(closedAssessment);
    AssessmentDemoRepository.addAssessment(otherClassAssessment);
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(home: TeacherAssessmentListScreen(classId: classId)),
    );

    await tester.pumpAndSettle();
  }

  Future<void> selectFilter(WidgetTester tester, String label) async {
    final filter = find.widgetWithText(ChoiceChip, label);

    await tester.ensureVisible(filter);
    await tester.pumpAndSettle();

    await tester.tap(filter);
    await tester.pumpAndSettle();
  }

  group('TeacherAssessmentListScreen', () {
    testWidgets(
      'menampilkan Assessment sesuai kelas dan menyembunyikan kelas lain',
      (tester) async {
        await pumpScreen(tester);

        expect(find.text('Kelola Assessment'), findsOneWidget);
        expect(find.text(activeAssessment.title), findsOneWidget);
        expect(find.text(draftAssessment.title), findsOneWidget);
        expect(find.text(closedAssessment.title), findsOneWidget);

        expect(find.text(otherClassAssessment.title), findsNothing);
      },
    );

    testWidgets('filter Draf hanya menampilkan Assessment berstatus draft', (
      tester,
    ) async {
      await pumpScreen(tester);

      await selectFilter(tester, 'Draf');

      expect(find.text(draftAssessment.title), findsOneWidget);
      expect(find.text(activeAssessment.title), findsNothing);
      expect(find.text(closedAssessment.title), findsNothing);
    });

    testWidgets(
      'filter Ditutup hanya menampilkan Assessment berstatus closed',
      (tester) async {
        await pumpScreen(tester);

        await selectFilter(tester, 'Ditutup');

        expect(find.text(closedAssessment.title), findsOneWidget);
        expect(find.text(activeAssessment.title), findsNothing);
        expect(find.text(draftAssessment.title), findsNothing);
      },
    );

    testWidgets(
      'pencarian dapat menemukan Assessment berdasarkan judul dan deskripsi',
      (tester) async {
        await pumpScreen(tester);

        final searchField = find.byType(TextField);

        await tester.enterText(searchField, 'Kuis Aktif Widget Test');
        await tester.pumpAndSettle();

        expect(find.text(activeAssessment.title).last, findsOneWidget);
        expect(find.text(draftAssessment.title), findsNothing);
        expect(find.text(closedAssessment.title), findsNothing);

        await tester.enterText(searchField, 'materi pemrograman');
        await tester.pumpAndSettle();

        expect(find.text(draftAssessment.title), findsOneWidget);
        expect(find.text(activeAssessment.title), findsNothing);
        expect(find.text(closedAssessment.title), findsNothing);
      },
    );

    testWidgets(
      'menampilkan empty state ketika pencarian tidak menemukan hasil',
      (tester) async {
        await pumpScreen(tester);

        await tester.enterText(
          find.byType(TextField),
          'kata-kunci-yang-tidak-tersedia',
        );

        await tester.pumpAndSettle();

        expect(find.text('Assessment tidak ditemukan'), findsOneWidget);
        expect(find.text(activeAssessment.title), findsNothing);
        expect(find.text(draftAssessment.title), findsNothing);
        expect(find.text(closedAssessment.title), findsNothing);
      },
    );

    testWidgets('menampilkan statistik dan informasi kartu Assessment', (
      tester,
    ) async {
      await pumpScreen(tester);

      expect(find.text('Total Assessment'), findsOneWidget);
      expect(find.text('Aktif'), findsWidgets);
      expect(find.text('Draf'), findsWidgets);

      expect(find.text('5 soal'), findsWidgets);
      expect(find.text('30 menit'), findsWidgets);
      expect(find.text('20 siswa'), findsWidgets);
      expect(find.textContaining('10/20'), findsWidgets);

      expect(find.text('Pengumpulan'), findsWidgets);
      expect(find.text('Lihat Detail'), findsWidgets);
    });
  });
}

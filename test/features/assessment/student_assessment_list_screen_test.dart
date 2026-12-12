import 'package:eduvora/features/assessment/data/models/assessment_item.dart';
import 'package:eduvora/features/assessment/data/repositories/assessment_demo_repository.dart';
import 'package:eduvora/features/assessment/data/repositories/student_assessment_submission_repository.dart';
import 'package:eduvora/features/assessment/presentation/screens/student_assessment_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

int _testCounter = 0;

AssessmentItem _createAssessment({
  required String id,
  required String title,
  required String classId,
  required AssessmentStatus status,
}) {
  return AssessmentItem(
    id: id,
    title: title,
    description: 'Assessment untuk pengujian widget.',
    questionCount: 0,
    durationMinutes: 10,
    participantCount: 1,
    submissionCount: 0,
    status: status,
    createdAt: DateTime(2026, 11, 9),
    dueDate: null,
    classId: classId,
  );
}

void main() {
  late String classId;
  late String studentUsername;
  late AssessmentItem pendingAssessment;
  late AssessmentItem completedAssessment;
  late AssessmentItem closedAssessment;
  late AssessmentItem draftAssessment;

  setUp(() {
    _testCounter++;

    final prefix = 'student-list-widget-$_testCounter';
    classId = 'class-$prefix';
    studentUsername = 'student-$prefix';

    pendingAssessment = _createAssessment(
      id: 'pending-$prefix',
      title: 'Assessment Belum Dikerjakan Widget Test',
      classId: classId,
      status: AssessmentStatus.published,
    );

    completedAssessment = _createAssessment(
      id: 'completed-$prefix',
      title: 'Assessment Selesai Widget Test',
      classId: classId,
      status: AssessmentStatus.published,
    );

    closedAssessment = _createAssessment(
      id: 'closed-$prefix',
      title: 'Assessment Ditutup Widget Test',
      classId: classId,
      status: AssessmentStatus.closed,
    );

    draftAssessment = _createAssessment(
      id: 'draft-$prefix',
      title: 'Assessment Draft Widget Test',
      classId: classId,
      status: AssessmentStatus.draft,
    );

    AssessmentDemoRepository.addAssessment(pendingAssessment);
    AssessmentDemoRepository.addAssessment(completedAssessment);
    AssessmentDemoRepository.addAssessment(closedAssessment);
    AssessmentDemoRepository.addAssessment(draftAssessment);

    StudentAssessmentSubmissionRepository.submit(
      assessment: completedAssessment,
      studentUsername: studentUsername,
      studentName: 'Siswa Widget Test',
      selectedOptions: const {},
      essayAnswers: const {},
    );
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: StudentAssessmentListScreen(
          classId: classId,
          studentUsername: studentUsername,
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  group('StudentAssessmentListScreen', () {
    testWidgets(
      'menampilkan Assessment published dan closed, tetapi menyembunyikan draft',
      (tester) async {
        await pumpScreen(tester);

        expect(find.text(pendingAssessment.title), findsOneWidget);

        expect(find.text(completedAssessment.title), findsOneWidget);

        expect(find.text(closedAssessment.title), findsOneWidget);

        expect(find.text(draftAssessment.title), findsNothing);

        expect(find.text('Uji pemahamanmu!'), findsOneWidget);
        expect(find.text('Semua'), findsOneWidget);
      },
    );

    testWidgets(
      'filter Belum Dikerjakan hanya menampilkan Assessment pending',
      (tester) async {
        await pumpScreen(tester);

        await tester.tap(find.text('Belum Dikerjakan'));
        await tester.pumpAndSettle();

        expect(find.text(pendingAssessment.title), findsOneWidget);

        expect(find.text(completedAssessment.title), findsNothing);

        expect(find.text(closedAssessment.title), findsNothing);

        expect(find.text(draftAssessment.title), findsNothing);
      },
    );

    testWidgets(
      'filter Selesai hanya menampilkan Assessment yang sudah dikumpulkan',
      (tester) async {
        await pumpScreen(tester);

        final completedFilter = find.text('Selesai').first;

        await tester.ensureVisible(completedFilter);
        await tester.pumpAndSettle();

        await tester.tap(completedFilter);
        await tester.pumpAndSettle();

        expect(find.text(completedAssessment.title), findsOneWidget);

        expect(find.text(pendingAssessment.title), findsNothing);

        expect(find.text(closedAssessment.title), findsNothing);

        expect(find.text(draftAssessment.title), findsNothing);
      },
    );

    testWidgets('tombol Assessment berstatus ditutup tidak dapat ditekan', (
      tester,
    ) async {
      await pumpScreen(tester);

      final buttonFinder = find.widgetWithText(
        OutlinedButton,
        'Assessment Ditutup',
      );

      final buttons = tester.widgetList<OutlinedButton>(buttonFinder);

      expect(buttons.isNotEmpty, isTrue);

      for (final button in buttons) {
        expect(button.onPressed, isNull);
      }
    });
  });
}

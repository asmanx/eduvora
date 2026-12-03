import 'package:eduvora/features/assessment/data/models/assessment_item.dart';
import 'package:eduvora/features/assessment/data/repositories/assessment_demo_repository.dart';
import 'package:eduvora/features/assessment/presentation/screens/create_assessment_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late String classId;

  setUp(() {
    classId = 'create-assessment-test-${DateTime.now().microsecondsSinceEpoch}';
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(home: CreateAssessmentScreen(classId: classId)),
    );

    await tester.pumpAndSettle();
  }

  List<AssessmentItem> createdAssessments() {
    return AssessmentDemoRepository.getAssessments(classId)
        .where((item) => item.classId == classId)
        .toList();
  }

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    final viewport =
        Offset.zero & (tester.view.physicalSize / tester.view.devicePixelRatio);

    var targetRect = tester.getRect(finder);

    for (
      var attempt = 0;
      attempt < 20 && !viewport.contains(targetRect.center);
      attempt++
    ) {
      final scrollOffset = targetRect.center.dy > viewport.bottom
          ? -350.0
          : 350.0;

      await tester.drag(
        find.byType(SingleChildScrollView),
        Offset(0, scrollOffset),
      );

      await tester.pumpAndSettle();
      targetRect = tester.getRect(finder);
    }

    if (!viewport.contains(targetRect.center)) {
      throw StateError(
        'Widget tidak berhasil ditampilkan di viewport: $finder',
      );
    }
  }

  Future<void> enterTitle(WidgetTester tester, String title) async {
    final titleField = find.byType(TextFormField).first;

    await tester.ensureVisible(titleField);
    await tester.enterText(titleField, title);
  }

  Future<void> addQuestion(WidgetTester tester) async {
    final addButton = find.widgetWithText(OutlinedButton, 'Tambah Soal');

    await reveal(tester, addButton);
    await tester.pumpAndSettle();
    await tester.tap(addButton);
    await tester.pumpAndSettle();
  }

  Future<void> saveDraft(WidgetTester tester) async {
    final saveButton = find.widgetWithText(
      OutlinedButton,
      'Simpan sebagai Draf',
    );

    await reveal(tester, saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
  }

  group('CreateAssessmentScreen', () {
    testWidgets('menampilkan form awal tanpa soal', (tester) async {
      await pumpScreen(tester);

      expect(find.text('Buat Assessment Baru'), findsOneWidget);
      expect(find.text('Informasi Assessment'), findsOneWidget);
      expect(find.text('Pengaturan Assessment'), findsOneWidget);
      expect(find.text('Daftar Soal'), findsOneWidget);
      expect(find.text('Belum ada soal'), findsOneWidget);
      expect(find.text('Tambah Soal'), findsOneWidget);
      expect(find.text('Terbitkan Assessment'), findsOneWidget);
      expect(find.text('Simpan sebagai Draf'), findsOneWidget);

      expect(createdAssessments(), isEmpty);
    });

    testWidgets('menolak menyimpan draf tanpa soal', (tester) async {
      await pumpScreen(tester);

      await enterTitle(tester, 'Draf Tanpa Soal');
      await saveDraft(tester);

      expect(createdAssessments(), isEmpty);
      expect(find.text('Belum ada soal'), findsOneWidget);
    });

    testWidgets('menyimpan draf pilihan ganda dengan dua pilihan', (
      tester,
    ) async {
      await pumpScreen(tester);

      await enterTitle(tester, 'Kuis Pilihan Ganda Test');
      await addQuestion(tester);

      final fields = find.byType(TextFormField);

      expect(fields, findsNWidgets(9));

      await reveal(tester, fields.at(4));
      await tester.enterText(fields.at(4), 'Apa fungsi utama database?');

      await reveal(tester, fields.at(5));
      await tester.enterText(fields.at(5), 'Menyimpan data');

      await reveal(tester, fields.at(6));
      await tester.enterText(fields.at(6), 'Mengolah data');

      await saveDraft(tester);

      final saved = createdAssessments();

      expect(saved, hasLength(1));
      expect(saved.single.title, 'Kuis Pilihan Ganda Test');
      expect(saved.single.classId, classId);
      expect(saved.single.status, AssessmentStatus.draft);
      expect(saved.single.questionCount, 1);
      expect(saved.single.questions, hasLength(1));
      expect(
        saved.single.questions.single.type,
        AssessmentQuestionType.multipleChoice,
      );
      expect(saved.single.questions.single.options, hasLength(2));
      expect(saved.single.questions.single.correctOptionIndex, 0);
    });

    testWidgets('menyimpan draf soal esai tanpa pilihan jawaban', (
      tester,
    ) async {
      await pumpScreen(tester);

      await enterTitle(tester, 'Kuis Esai Test');
      await addQuestion(tester);

      final dropdownLabel = find.text('Pilihan Ganda').last;

      await reveal(tester, dropdownLabel);
      await tester.tap(dropdownLabel);
      await tester.pumpAndSettle();

      final essayOption = find.text('Esai').last;
      await tester.tap(essayOption);
      await tester.pumpAndSettle();

      final promptField = find.byType(TextFormField).at(4);

      await reveal(tester, promptField);
      await tester.enterText(
        promptField,
        'Jelaskan pengertian sistem informasi.',
      );

      await saveDraft(tester);

      final saved = createdAssessments();

      expect(saved, hasLength(1));
      expect(saved.single.title, 'Kuis Esai Test');
      expect(saved.single.status, AssessmentStatus.draft);
      expect(saved.single.questions, hasLength(1));
      expect(saved.single.questions.single.type, AssessmentQuestionType.essay);
      expect(saved.single.questions.single.options, isEmpty);
      expect(saved.single.questions.single.correctOptionIndex, isNull);
    });
  });
}

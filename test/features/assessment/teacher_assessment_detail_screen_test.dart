import 'package:eduvora/features/assessment/data/models/assessment_item.dart';
import 'package:eduvora/features/assessment/data/repositories/assessment_demo_repository.dart';
import 'package:eduvora/features/assessment/data/repositories/student_assessment_submission_repository.dart';
import 'package:eduvora/features/assessment/presentation/screens/teacher_assessment_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:eduvora/core/network/api_client.dart';
import 'package:eduvora/core/storage/token_storage.dart';
import 'package:eduvora/features/auth/data/repositories/auth_repository.dart';
import 'package:eduvora/features/auth/presentation/auth_controller.dart';
import 'package:eduvora/features/auth/presentation/auth_scope.dart';
import 'package:eduvora/features/classes/data/repositories/class_repository.dart';
import 'package:eduvora/features/classes/presentation/classes_controller.dart';
import 'package:eduvora/features/classes/presentation/classes_scope.dart';

class _FakeTokenStorage extends TokenStorage {
  @override
  Future<void> saveToken(String token) async {}

  @override
  Future<String?> readToken() async => null;

  @override
  Future<void> deleteToken() async {}
}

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
    final client = MockClient((request) async {
      if (request.url.path == '/api/auth/login') {
        return http.Response(
          jsonEncode({
            'token': 'teacher-test-token',
            'user': {
              'username': 'teacher_test',
              'displayName': 'Guru Pengujian',
              'role': 'guru',
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }

      if (request.url.path == '/api/classes/$classId') {
        return http.Response(
          jsonEncode({
            'class': {
              'id': classId,
              'name': 'Kelas Pengujian',
              'description': 'Kelas untuk pengujian assessment.',
              'teacherName': 'Guru Pengujian',
              'memberCount': 20,
              'joinCode': 'TEST01',
            },
            'students': [
              for (var i = 1; i <= 20; i++)
                {
                  'id': 'student-$i',
                  'username': i == 1 ? '$classId-student' : 'student-$i',
                  'displayName': i == 1 ? 'Siswa Pengujian Detail' : 'Siswa $i',
                  'joinedAt': '2026-11-01T08:00:00.000Z',
                },
            ],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }

      return http.Response(
        jsonEncode({
          'code': 'NOT_FOUND',
          'message': 'Endpoint tidak ditemukan.',
        }),
        404,
        headers: {'content-type': 'application/json'},
      );
    });

    final api = ApiClient(client: client, baseUrl: 'https://example.test');

    final auth = AuthController(
      repository: AuthRepository(api: api),
      tokenStorage: _FakeTokenStorage(),
    );

    await auth.login(username: 'teacher_test', password: 'Password123!');

    final classes = ClassesController(
      repository: ClassRepository(api: api),
      auth: auth,
    );

    addTearDown(() {
      classes.dispose();
      auth.dispose();
      client.close();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: AuthScope(
          controller: auth,
          child: ClassesScope(
            controller: classes,
            child: TeacherAssessmentDetailScreen(
              classId: classId,
              assessmentId: assessmentId ?? assessment.id,
            ),
          ),
        ),
      ),
    );

    // Jangan memakai pumpAndSettle karena CircularProgressIndicator
    // memiliki animasi berulang selama FutureBuilder memuat data.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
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

      expect(find.text('Belum Mengumpulkan'), findsNWidgets(20));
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
    });
  });
}

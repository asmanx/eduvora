import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:eduvora/core/network/api_client.dart';
import 'package:eduvora/features/auth/data/repositories/auth_repository.dart';
import 'package:eduvora/features/auth/presentation/auth_controller.dart';
import 'package:eduvora/core/storage/token_storage.dart';
import 'package:eduvora/features/auth/presentation/auth_scope.dart';
import 'package:eduvora/features/classes/data/repositories/class_repository.dart';
import 'package:eduvora/features/classes/presentation/classes_controller.dart';
import 'package:eduvora/features/classes/presentation/classes_scope.dart';
import 'package:eduvora/features/classes/presentation/screens/class_material_detail_screen.dart';

const _classId = 'class-001';
const _materialId = 'material-001';
const _token = 'test-token';

Map<String, dynamic> _progress({required String status, String? completedAt}) {
  return {
    'status': status,
    'startedAt': '2026-11-08T08:00:00.000Z',
    'completedAt': completedAt,
  };
}

Map<String, dynamic> _material({Map<String, dynamic>? progress}) {
  return {
    'id': _materialId,
    'classId': _classId,
    'authorId': 'teacher-001',
    'title': 'Pengenalan Basis Data',
    'body': 'Materi tentang relasi dan tabel.',
    'createdAt': '2026-11-07T08:00:00.000Z',
    'attachments': [],
    'progress': progress,
  };
}

class _FakeTokenStorage extends TokenStorage {
  @override
  Future<void> saveToken(String token) async {}

  @override
  Future<String?> readToken() async => null;

  @override
  Future<void> deleteToken() async {}
}

void main() {
  group('ClassMaterialDetailScreen', () {
    testWidgets(
      'siswa otomatis memulai progres dan dapat menandai materi selesai',
      (tester) async {
        final requests = <String>[];

        final client = MockClient((request) async {
          final path = request.url.path;
          requests.add('${request.method} $path');

          if (path == '/api/auth/login') {
            return http.Response(
              jsonEncode({
                'token': _token,
                'user': {
                  'username': 'student01',
                  'displayName': 'Siswa Test',
                  'role': 'siswa',
                },
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }

          if (path ==
              '/api/classes/$_classId/materials/$_materialId/progress/start') {
            expect(request.method, 'POST');
            expect(request.headers['Authorization'], 'Bearer $_token');

            return http.Response(
              jsonEncode({'progress': _progress(status: 'in_progress')}),
              200,
              headers: {'content-type': 'application/json'},
            );
          }

          if (path == '/api/classes/$_classId/materials/$_materialId') {
            expect(request.method, 'GET');

            return http.Response(
              jsonEncode({
                'material': _material(
                  progress: _progress(status: 'in_progress'),
                ),
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }

          if (path ==
              '/api/classes/$_classId/materials/$_materialId/progress/complete') {
            expect(request.method, 'PATCH');

            return http.Response(
              jsonEncode({
                'progress': _progress(
                  status: 'completed',
                  completedAt: '2026-11-08T09:00:00.000Z',
                ),
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }

          return http.Response(
            jsonEncode({'code': 'NOT_FOUND'}),
            404,
            headers: {'content-type': 'application/json'},
          );
        });

        final api = ApiClient(client: client, baseUrl: 'https://example.test');

        final auth = AuthController(
          repository: AuthRepository(api: api),
          tokenStorage: _FakeTokenStorage(),
        );

        await auth.login(username: 'student01', password: 'password-test');

        final controller = ClassesController(
          repository: ClassRepository(api: api),
          auth: auth,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: AuthScope(
              controller: auth,
              child: ClassesScope(
                controller: controller,
                child: const ClassMaterialDetailScreen(
                  classId: _classId,
                  materialId: _materialId,
                ),
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump();

        expect(find.text('Pengenalan Basis Data'), findsOneWidget);
        expect(find.text('Materi tentang relasi dan tabel.'), findsOneWidget);
        expect(find.text('Sedang Dipelajari'), findsOneWidget);
        expect(find.text('Tandai Selesai'), findsOneWidget);

        expect(
          requests,
          contains(
            'POST /api/classes/$_classId/materials/$_materialId/progress/start',
          ),
        );
        expect(
          requests,
          contains('GET /api/classes/$_classId/materials/$_materialId'),
        );

        await tester.tap(find.text('Tandai Selesai'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump();

        expect(
          requests,
          contains(
            'PATCH /api/classes/$_classId/materials/$_materialId/progress/complete',
          ),
        );
        expect(find.text('Selesai Dipelajari'), findsOneWidget);
        expect(find.text('Tandai Selesai'), findsNothing);
        expect(find.text('Materi berhasil ditandai selesai.'), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        controller.dispose();
        auth.dispose();
        client.close();
      },
      timeout: const Timeout(Duration(seconds: 30)),
    );

    testWidgets('guru dapat membuka materi tanpa membuat progres siswa', (
      tester,
    ) async {
      final requests = <String>[];

      final client = MockClient((request) async {
        final path = request.url.path;
        requests.add('${request.method} $path');

        if (path == '/api/auth/login') {
          return http.Response(
            jsonEncode({
              'token': _token,
              'user': {
                'username': 'teacher01',
                'displayName': 'Guru Test',
                'role': 'guru',
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        if (path == '/api/classes/$_classId/materials/$_materialId') {
          expect(request.method, 'GET');

          return http.Response(
            jsonEncode({'material': _material()}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        return http.Response(
          jsonEncode({'code': 'NOT_FOUND'}),
          404,
          headers: {'content-type': 'application/json'},
        );
      });

      final api = ApiClient(client: client, baseUrl: 'https://example.test');

      final auth = AuthController(
        repository: AuthRepository(api: api),
        tokenStorage: _FakeTokenStorage(),
      );

      await auth.login(username: 'teacher01', password: 'password-test');

      final controller = ClassesController(
        repository: ClassRepository(api: api),
        auth: auth,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: AuthScope(
            controller: auth,
            child: ClassesScope(
              controller: controller,
              child: const ClassMaterialDetailScreen(
                classId: _classId,
                materialId: _materialId,
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();

      expect(find.text('Pengenalan Basis Data'), findsOneWidget);
      expect(find.text('Materi tentang relasi dan tabel.'), findsOneWidget);
      expect(find.text('Tandai Selesai'), findsNothing);
      expect(find.text('Sedang Dipelajari'), findsNothing);
      expect(find.text('Selesai Dipelajari'), findsNothing);

      expect(
        requests,
        contains('GET /api/classes/$_classId/materials/$_materialId'),
      );
      expect(
        requests.where((request) => request.contains('/progress/')),
        isEmpty,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
      auth.dispose();
      client.close();
    }, timeout: const Timeout(Duration(seconds: 30)));
  });
}

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:eduvora/core/errors/api_exception.dart';
import 'package:eduvora/core/network/api_client.dart';
import 'package:eduvora/features/auth/data/repositories/auth_repository.dart';
import 'package:eduvora/features/auth/presentation/auth_controller.dart';
import 'package:eduvora/features/classes/data/models/class_material.dart';
import 'package:eduvora/features/classes/data/repositories/class_repository.dart';
import 'package:eduvora/features/classes/presentation/classes_controller.dart';

void main() {
  group('ClassesController.listMaterials', () {
    test('menolak pengambilan materi tanpa sesi login', () async {
      final client = MockClient((request) async {
        fail('Request tidak seharusnya dikirim tanpa sesi login.');
      });

      final api = ApiClient(client: client, baseUrl: 'https://example.test');

      final auth = AuthController(repository: AuthRepository(api: api));

      final controller = ClassesController(
        repository: ClassRepository(api: api),
        auth: auth,
      );

      await expectLater(
        controller.listMaterials('class-001'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.code,
            'code',
            'INVALID_TOKEN',
          ),
        ),
      );

      controller.dispose();
      auth.dispose();
      client.close();
    });

    test('mengambil materi menggunakan token sesi aktif', () async {
      var materialRequestReceived = false;

      final client = MockClient((request) async {
        if (request.url.path == '/api/auth/login') {
          return http.Response(
            jsonEncode({
              'token': 'test-token',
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

        if (request.url.path == '/api/classes') {
          return http.Response(
            jsonEncode({'classes': []}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        if (request.url.path == '/api/classes/class-001/materials') {
          materialRequestReceived = true;

          expect(request.method, 'GET');
          expect(request.headers['Authorization'], 'Bearer test-token');
          expect(request.headers['Accept'], 'application/json');

          return http.Response(
            jsonEncode({
              'materials': [
                {
                  'id': 'material-001',
                  'classId': 'class-001',
                  'authorId': 'teacher-001',
                  'title': 'Pengenalan Basis Data',
                  'body': 'Materi relasi dan tabel.',
                  'createdAt': '2026-11-07T08:00:00.000Z',
                  'attachments': [],
                },
              ],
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

      final auth = AuthController(repository: AuthRepository(api: api));

      final controller = ClassesController(
        repository: ClassRepository(api: api),
        auth: auth,
      );

      await auth.login(username: 'student01', password: 'password-test');

      final materials = await controller.listMaterials('class-001');

      expect(materialRequestReceived, isTrue);
      expect(materials, hasLength(1));
      expect(materials.first, isA<ClassMaterial>());
      expect(materials.first.id, 'material-001');
      expect(materials.first.title, 'Pengenalan Basis Data');
      expect(materials.first.classId, 'class-001');

      controller.dispose();
      auth.dispose();
      client.close();
    });

    test(
      'mengembalikan daftar kosong jika kelas belum memiliki materi',
      () async {
        final client = MockClient((request) async {
          if (request.url.path == '/api/auth/login') {
            return http.Response(
              jsonEncode({
                'token': 'test-token',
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

          if (request.url.path == '/api/classes') {
            return http.Response(
              jsonEncode({'classes': []}),
              200,
              headers: {'content-type': 'application/json'},
            );
          }

          if (request.url.path == '/api/classes/class-002/materials') {
            return http.Response(
              jsonEncode({'materials': []}),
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

        final auth = AuthController(repository: AuthRepository(api: api));

        final controller = ClassesController(
          repository: ClassRepository(api: api),
          auth: auth,
        );

        await auth.login(username: 'student01', password: 'password-test');

        final materials = await controller.listMaterials('class-002');

        expect(materials, isEmpty);
        expect(auth.isAuthenticated, isTrue);

        controller.dispose();
        auth.dispose();
        client.close();
      },
    );

    test('mengakhiri sesi jika backend menolak token', () async {
      final client = MockClient((request) async {
        if (request.url.path == '/api/auth/login') {
          return http.Response(
            jsonEncode({
              'token': 'expired-token',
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

        if (request.url.path == '/api/classes') {
          return http.Response(
            jsonEncode({'classes': []}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        if (request.url.path == '/api/classes/class-001/materials') {
          return http.Response(
            jsonEncode({
              'code': 'INVALID_TOKEN',
              'message': 'Sesi tidak valid.',
            }),
            401,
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

      final auth = AuthController(repository: AuthRepository(api: api));

      final controller = ClassesController(
        repository: ClassRepository(api: api),
        auth: auth,
      );

      await auth.login(username: 'student01', password: 'password-test');

      await expectLater(
        controller.listMaterials('class-001'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.code,
            'code',
            'INVALID_TOKEN',
          ),
        ),
      );

      expect(auth.isAuthenticated, isFalse);
      expect(auth.session, isNull);

      controller.dispose();
      auth.dispose();
      client.close();
    });
  });
}

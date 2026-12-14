import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:eduvora/core/errors/api_exception.dart';
import 'package:eduvora/core/network/api_client.dart';
import 'package:eduvora/core/storage/token_storage.dart';
import 'package:eduvora/features/auth/data/models/user_role.dart';
import 'package:eduvora/features/auth/data/repositories/auth_repository.dart';
import 'package:eduvora/features/auth/presentation/auth_controller.dart';

void main() {
  group('AuthController', () {
    test(
      'registrasi publik tidak mengirim role dan menghasilkan sesi siswa',
      () async {
        final client = MockClient((request) async {
          expect(request.url.path, '/api/auth/register');
          expect(request.method, 'POST');

          final body = jsonDecode(request.body) as Map<String, dynamic>;

          expect(body['displayName'], 'Siswa Pengujian');
          expect(body['username'], 'student_test');
          expect(body['password'], 'Password123!');
          expect(body['role'], 'siswa');

          return http.Response(
            jsonEncode({
              'token': 'student-token',
              'user': {
                'username': 'student_test',
                'displayName': 'Siswa Pengujian',
                'role': 'siswa',
              },
            }),
            201,
            headers: {'content-type': 'application/json'},
          );
        });

        final api = ApiClient(client: client, baseUrl: 'https://example.test');

        final controller = AuthController(repository: AuthRepository(api: api));

        await controller.register(
          displayName: 'Siswa Pengujian',
          username: 'student_test',
          password: 'Password123!',
          role: UserRole.student,
        );

        expect(controller.status, AuthStatus.authenticated);
        expect(controller.isAuthenticated, isTrue);
        expect(controller.session?.role, UserRole.student);
        expect(controller.session?.token, 'student-token');

        controller.dispose();
        client.close();
      },
    );

    test('login siswa menghasilkan sesi dengan role siswa', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/api/auth/login');

        final body = jsonDecode(request.body) as Map<String, dynamic>;

        expect(body['username'], 'student_test');
        expect(body['password'], 'Password123!');

        return http.Response(
          jsonEncode({
            'token': 'student-token',
            'user': {
              'username': 'student_test',
              'displayName': 'Siswa Pengujian',
              'role': 'siswa',
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final api = ApiClient(client: client, baseUrl: 'https://example.test');

      final controller = AuthController(repository: AuthRepository(api: api));

      await controller.login(
        username: 'student_test',
        password: 'Password123!',
      );

      expect(controller.isAuthenticated, isTrue);
      expect(controller.session?.role, UserRole.student);
      expect(controller.session?.username, 'student_test');

      controller.dispose();
      client.close();
    });

    test('login guru tetap berfungsi dan upload avatar ditolak', () async {
      var requestCount = 0;

      final client = MockClient((request) async {
        requestCount++;

        if (request.url.path == '/api/auth/login') {
          return http.Response(
            jsonEncode({
              'token': 'teacher-token',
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

        if (request.url.path == '/api/auth/avatar') {
          return http.Response(
            jsonEncode({
              'code': 'FORBIDDEN',
              'message': 'Guru tidak diizinkan mengunggah avatar.',
            }),
            403,
            headers: {'content-type': 'application/json'},
          );
        }

        fail('Unexpected request: ${request.url.path}');
      });

      final api = ApiClient(client: client, baseUrl: 'https://example.test');

      final controller = AuthController(repository: AuthRepository(api: api));

      await controller.login(
        username: 'teacher_test',
        password: 'Password123!',
      );

      expect(controller.isAuthenticated, isTrue);
      expect(controller.session?.role, UserRole.teacher);
      expect(controller.session?.token, 'teacher-token');

      await expectLater(
        controller.uploadAvatar(
          name: 'avatar.png',
          bytes: Uint8List.fromList([1, 2, 3]),
        ),
        throwsA(
          isA<ApiException>().having(
            (error) => error.code,
            'code',
            'FORBIDDEN',
          ),
        ),
      );

      expect(requestCount, 2);

      controller.dispose();
      client.close();
    });
    test('restore tanpa token menghasilkan unauthenticated', () async {
      var requestCount = 0;

      final client = MockClient((request) async {
        requestCount++;
        return http.Response('', 500);
      });

      final storage = _FakeTokenStorage(null);
      final controller = AuthController(
        repository: AuthRepository(
          api: ApiClient(client: client, baseUrl: 'https://example.test'),
        ),
        tokenStorage: storage,
      );

      await controller.restore();

      expect(controller.status, AuthStatus.unauthenticated);
      expect(controller.session, isNull);
      expect(storage.token, isNull);
      expect(storage.deleteCount, 0);
      expect(requestCount, 0);

      controller.dispose();
      client.close();
    });

    test('restore dengan token valid menghasilkan authenticated', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/auth/me');
        expect(request.headers['authorization'], 'Bearer saved-token');

        return http.Response(
          jsonEncode({
            'user': {
              'username': 'student_test',
              'displayName': 'Siswa Pengujian',
              'role': 'siswa',
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final storage = _FakeTokenStorage('saved-token');
      final controller = AuthController(
        repository: AuthRepository(
          api: ApiClient(client: client, baseUrl: 'https://example.test'),
        ),
        tokenStorage: storage,
      );

      await controller.restore();

      expect(controller.status, AuthStatus.authenticated);
      expect(controller.session?.token, 'saved-token');
      expect(controller.session?.role, UserRole.student);
      expect(storage.token, 'saved-token');
      expect(storage.deleteCount, 0);

      controller.dispose();
      client.close();
    });

    test('restore dengan INVALID_TOKEN menghapus token tersimpan', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/api/auth/me');

        return http.Response(
          jsonEncode({
            'code': 'INVALID_TOKEN',
            'message': 'Token tidak valid.',
          }),
          401,
          headers: {'content-type': 'application/json'},
        );
      });

      final storage = _FakeTokenStorage('expired-token');
      final controller = AuthController(
        repository: AuthRepository(
          api: ApiClient(client: client, baseUrl: 'https://example.test'),
        ),
        tokenStorage: storage,
      );

      await controller.restore();

      expect(controller.status, AuthStatus.unauthenticated);
      expect(controller.session, isNull);
      expect(storage.token, isNull);
      expect(storage.deleteCount, 1);

      controller.dispose();
      client.close();
    });

    test('restore saat jaringan gagal mempertahankan token', () async {
      final client = MockClient((request) async {
        throw http.ClientException('Tidak dapat terhubung ke server.');
      });

      final storage = _FakeTokenStorage('saved-token');
      final controller = AuthController(
        repository: AuthRepository(
          api: ApiClient(client: client, baseUrl: 'https://example.test'),
        ),
        tokenStorage: storage,
      );

      await controller.restore();

      expect(controller.status, AuthStatus.restoreFailed);
      expect(controller.session, isNull);
      expect(storage.token, 'saved-token');
      expect(storage.deleteCount, 0);

      controller.dispose();
      client.close();
    });
  });
}

class _FakeTokenStorage extends TokenStorage {
  _FakeTokenStorage(this.token);

  String? token;
  int deleteCount = 0;

  @override
  Future<void> saveToken(String value) async {
    token = value;
  }

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> deleteToken() async {
    deleteCount++;
    token = null;
  }
}

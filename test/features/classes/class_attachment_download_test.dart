import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:eduvora/core/errors/api_exception.dart';
import 'package:eduvora/core/network/api_client.dart';
import 'package:eduvora/features/auth/data/repositories/auth_repository.dart';
import 'package:eduvora/features/auth/presentation/auth_controller.dart';
import 'package:eduvora/features/classes/data/repositories/class_repository.dart';
import 'package:eduvora/features/classes/presentation/classes_controller.dart';

void main() {
  group('ApiClient.getBytes', () {
    test('mengambil data biner dengan token autentikasi', () async {
      final expectedBytes = Uint8List.fromList([0, 1, 2, 3, 255]);

      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/test/download');
        expect(request.headers['Authorization'], 'Bearer test-token');
        expect(request.headers['Accept'], '*/*');

        return http.Response.bytes(
          expectedBytes,
          200,
          headers: {'content-type': 'application/octet-stream'},
        );
      });

      final api = ApiClient(client: client, baseUrl: 'https://example.test');

      final result = await api.getBytes(
        '/api/test/download',
        token: 'test-token',
      );

      expect(result, expectedBytes);

      client.close();
    });

    test('mengubah respons error menjadi ApiException', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({'code': 'INVALID_TOKEN', 'message': 'Sesi tidak valid.'}),
          401,
          headers: {'content-type': 'application/json'},
        );
      });

      final api = ApiClient(client: client, baseUrl: 'https://example.test');

      await expectLater(
        api.getBytes('/api/test/download', token: 'expired-token'),
        throwsA(
          isA<ApiException>()
              .having((error) => error.code, 'code', 'INVALID_TOKEN')
              .having((error) => error.statusCode, 'statusCode', 401)
              .having((error) => error.message, 'message', 'Sesi tidak valid.'),
        ),
      );

      client.close();
    });
  });

  group('ClassRepository.downloadAttachment', () {
    test('menggunakan endpoint unduh dan mengembalikan data biner', () async {
      final expectedBytes = Uint8List.fromList([10, 20, 30, 40]);

      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(
          request.url.path,
          '/api/classes/class-001/materials/material-001/attachments/attachment-001/download',
        );
        expect(request.headers['Authorization'], 'Bearer test-token');
        expect(request.headers['Accept'], '*/*');

        return http.Response.bytes(expectedBytes, 200);
      });

      final repository = ClassRepository(
        api: ApiClient(client: client, baseUrl: 'https://example.test'),
      );

      final result = await repository.downloadAttachment(
        'test-token',
        'class-001',
        'material-001',
        'attachment-001',
      );

      expect(result, expectedBytes);

      client.close();
    });
  });

  group('ClassesController.downloadAttachment', () {
    test('mengunduh lampiran menggunakan token sesi aktif', () async {
      final expectedBytes = Uint8List.fromList([5, 10, 15, 20]);
      var downloadRequestReceived = false;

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

        if (request.url.path ==
            '/api/classes/class-001/materials/material-001/attachments/attachment-001/download') {
          downloadRequestReceived = true;

          expect(request.method, 'GET');
          expect(request.headers['Authorization'], 'Bearer test-token');

          return http.Response.bytes(expectedBytes, 200);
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

      final result = await controller.downloadAttachment(
        classId: 'class-001',
        materialId: 'material-001',
        attachmentId: 'attachment-001',
      );

      expect(downloadRequestReceived, isTrue);
      expect(result, expectedBytes);
      expect(auth.isAuthenticated, isTrue);

      controller.dispose();
      auth.dispose();
      client.close();
    });

    test('mengakhiri sesi jika unduhan ditolak karena token tidak valid', () async {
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

        if (request.url.path ==
            '/api/classes/class-001/materials/material-001/attachments/attachment-001/download') {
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
        controller.downloadAttachment(
          classId: 'class-001',
          materialId: 'material-001',
          attachmentId: 'attachment-001',
        ),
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

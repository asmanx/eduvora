import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:eduvora/core/errors/api_exception.dart';
import 'package:eduvora/core/network/api_client.dart';
import 'package:eduvora/features/classes/data/models/class_material.dart';
import 'package:eduvora/features/classes/data/repositories/class_repository.dart';

void main() {
  group('ClassRepository.listMaterials', () {
    test('memanggil endpoint dengan token autentikasi', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/classes/class-001/materials');
        expect(request.headers['Authorization'], 'Bearer test-token');
        expect(request.headers['Accept'], 'application/json');

        return http.Response(
          jsonEncode({
            'materials': [
              {
                'id': 'material-001',
                'classId': 'class-001',
                'authorId': 'teacher-001',
                'title': 'Materi Pertama',
                'body': 'Isi materi.',
                'createdAt': '2026-11-07T08:00:00.000Z',
                'attachments': [],
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = ClassRepository(
        api: ApiClient(client: client, baseUrl: 'https://example.test'),
      );

      final materials = await repository.listMaterials(
        'test-token',
        'class-001',
      );

      expect(materials, hasLength(1));
      expect(materials.first, isA<ClassMaterial>());
      expect(materials.first.id, 'material-001');
      expect(materials.first.title, 'Materi Pertama');

      client.close();
    });

    test('mengembalikan daftar kosong jika tidak ada materi', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({'materials': []}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = ClassRepository(
        api: ApiClient(client: client, baseUrl: 'https://example.test'),
      );

      final materials = await repository.listMaterials(
        'test-token',
        'class-001',
      );

      expect(materials, isEmpty);

      client.close();
    });

    test(
      'mengubah respons JSON yang tidak sesuai menjadi ApiException',
      () async {
        final client = MockClient((request) async {
          return http.Response(
            jsonEncode({
              'materials': [
                {'id': 'material-001'},
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        });

        final repository = ClassRepository(
          api: ApiClient(client: client, baseUrl: 'https://example.test'),
        );

        expect(
          () => repository.listMaterials('test-token', 'class-001'),
          throwsA(
            isA<ApiException>().having(
              (error) => error.code,
              'code',
              'INVALID_RESPONSE',
            ),
          ),
        );

        client.close();
      },
    );

    test('meneruskan kesalahan autentikasi dari backend', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({'code': 'INVALID_TOKEN', 'message': 'Sesi tidak valid.'}),
          401,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = ClassRepository(
        api: ApiClient(client: client, baseUrl: 'https://example.test'),
      );

      expect(
        () => repository.listMaterials('expired-token', 'class-001'),
        throwsA(
          isA<ApiException>()
              .having((error) => error.code, 'code', 'INVALID_TOKEN')
              .having((error) => error.statusCode, 'statusCode', 401),
        ),
      );

      client.close();
    });
  });
}

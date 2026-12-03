import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:eduvora/core/errors/api_exception.dart';
import 'package:eduvora/core/network/api_client.dart';

void main() {
  group('ApiClient.patch', () {
    test('mengirim PATCH dengan JSON dan token autentikasi', () async {
      final client = MockClient((request) async {
        expect(request.method, 'PATCH');
        expect(request.url.path, '/api/notes/note-001');
        expect(request.headers['Authorization'], 'Bearer test-token');
        expect(request.headers['Accept'], 'application/json');
        expect(request.headers['Content-Type'], 'application/json');

        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body, {'title': 'Judul Baru', 'isPinned': true});

        return http.Response(
          jsonEncode({'id': 'note-001', 'title': 'Judul Baru'}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final api = ApiClient(client: client, baseUrl: 'https://example.test');

      final result = await api.patch(
        '/api/notes/note-001',
        token: 'test-token',
        body: {'title': 'Judul Baru', 'isPinned': true},
      );

      expect(result['id'], 'note-001');
      expect(result['title'], 'Judul Baru');

      client.close();
    });

    test('meneruskan kesalahan validasi dari backend', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'code': 'VALIDATION_ERROR',
            'message': 'Data tidak valid.',
            'fields': {'title': 'Judul terlalu pendek.'},
          }),
          422,
          headers: {'content-type': 'application/json'},
        );
      });

      final api = ApiClient(client: client, baseUrl: 'https://example.test');

      expect(
        () => api.patch(
          '/api/notes/note-001',
          token: 'test-token',
          body: {'title': 'A'},
        ),
        throwsA(
          isA<ApiException>()
              .having((error) => error.code, 'code', 'VALIDATION_ERROR')
              .having((error) => error.statusCode, 'statusCode', 422)
              .having(
                (error) => error.fields['title'],
                'title error',
                'Judul terlalu pendek.',
              ),
        ),
      );

      client.close();
    });
  });

  group('ApiClient.delete', () {
    test('mengirim DELETE dengan token dan menerima 204', () async {
      final client = MockClient((request) async {
        expect(request.method, 'DELETE');
        expect(request.url.path, '/api/notes/note-001');
        expect(request.headers['Authorization'], 'Bearer test-token');
        expect(request.headers['Accept'], 'application/json');

        return http.Response('', 204);
      });

      final api = ApiClient(client: client, baseUrl: 'https://example.test');

      final result = await api.delete(
        '/api/notes/note-001',
        token: 'test-token',
      );

      expect(result, isEmpty);

      client.close();
    });

    test('meneruskan kesalahan ketika catatan tidak ditemukan', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'code': 'NOT_FOUND',
            'message': 'Catatan tidak ditemukan.',
          }),
          404,
          headers: {'content-type': 'application/json'},
        );
      });

      final api = ApiClient(client: client, baseUrl: 'https://example.test');

      expect(
        () => api.delete('/api/notes/note-001', token: 'test-token'),
        throwsA(
          isA<ApiException>()
              .having((error) => error.code, 'code', 'NOT_FOUND')
              .having((error) => error.statusCode, 'statusCode', 404),
        ),
      );

      client.close();
    });
  });
}

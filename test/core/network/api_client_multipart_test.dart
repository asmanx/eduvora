import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:eduvora/core/errors/api_exception.dart';
import 'package:eduvora/core/network/api_client.dart';

void main() {
  group('ApiClient.postFiles', () {
    test('mengirim multipart dengan token dan field files', () async {
      final client = MockClient((request) async {
        expect(request, isA<http.Request>());

        final sentRequest = request;

        expect(sentRequest.method, 'POST');
        expect(
          sentRequest.url.path,
          '/api/classes/class-001/materials/material-001/attachments',
        );
        expect(sentRequest.headers['Authorization'], 'Bearer test-token');
        expect(sentRequest.headers['Accept'], 'application/json');
        expect(
          sentRequest.headers['content-type'],
          startsWith('multipart/form-data;'),
        );

        final body = latin1.decode(sentRequest.bodyBytes);

        expect(body, contains('name="files"'));
        expect(body, contains('filename="materi.pdf"'));
        expect(body, contains('filename="gambar.png"'));

        return http.Response(
          jsonEncode({'attachments': []}),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final api = ApiClient(client: client, baseUrl: 'https://example.test');

      final response = await api.postFiles(
        '/api/classes/class-001/materials/material-001/attachments',
        token: 'test-token',
        files: [
          (name: 'materi.pdf', bytes: Uint8List.fromList([37, 80, 68, 70])),
          (name: 'gambar.png', bytes: Uint8List.fromList([137, 80, 78, 71])),
        ],
      );

      expect(response['attachments'], isEmpty);

      client.close();
    });

    test('meneruskan kesalahan validasi dari backend', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'code': 'VALIDATION_ERROR',
            'message': 'Jenis file tidak didukung.',
          }),
          422,
          headers: {'content-type': 'application/json'},
        );
      });

      final api = ApiClient(client: client, baseUrl: 'https://example.test');

      expect(
        () => api.postFiles(
          '/api/classes/class-001/materials/material-001/attachments',
          token: 'test-token',
          files: [
            (name: 'materi.pdf', bytes: Uint8List.fromList([37, 80, 68, 70])),
          ],
        ),
        throwsA(
          isA<ApiException>()
              .having((error) => error.code, 'code', 'VALIDATION_ERROR')
              .having((error) => error.statusCode, 'statusCode', 422),
        ),
      );

      client.close();
    });
  });
}

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:eduvora/core/errors/api_exception.dart';
import 'package:eduvora/core/network/api_client.dart';
import 'package:eduvora/features/classes/data/repositories/class_repository.dart';

Map<String, dynamic> materialJson({
  List<Map<String, dynamic>> attachments = const [],
  String? body = 'Isi materi.',
}) {
  return {
    'id': 'material-001',
    'classId': 'class-001',
    'authorId': 'teacher-001',
    'title': 'Materi Pengujian',
    'body': body,
    'createdAt': '2026-11-07T08:00:00.000Z',
    'attachments': attachments,
  };
}

void main() {
  group('ClassRepository.createMaterial', () {
    test('mengirim data materi dan tautan dengan autentikasi', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/classes/class-001/materials');
        expect(request.headers['Authorization'], 'Bearer test-token');
        expect(request.headers['Accept'], 'application/json');
        expect(request.headers['content-type'], contains('application/json'));

        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['title'], 'Materi Pengujian');
        expect(body['body'], 'Isi materi.');
        expect(body['links'], [
          {'name': 'Dokumentasi', 'url': 'https://example.com/dokumentasi'},
        ]);

        return http.Response(
          jsonEncode({
            'material': materialJson(
              attachments: [
                {
                  'id': 'attachment-link-001',
                  'kind': 'link',
                  'name': 'Dokumentasi',
                  'url': 'https://example.com/dokumentasi',
                  'createdAt': '2026-11-07T08:01:00.000Z',
                },
              ],
            ),
          }),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = ClassRepository(
        api: ApiClient(client: client, baseUrl: 'https://example.test'),
      );

      final material = await repository.createMaterial(
        'test-token',
        'class-001',
        title: 'Materi Pengujian',
        body: 'Isi materi.',
        links: [
          {'name': 'Dokumentasi', 'url': 'https://example.com/dokumentasi'},
        ],
      );

      expect(material.id, 'material-001');
      expect(material.classId, 'class-001');
      expect(material.title, 'Materi Pengujian');
      expect(material.attachments, hasLength(1));
      expect(material.attachments.first.isLink, isTrue);
      expect(material.attachments.first.url, 'https://example.com/dokumentasi');

      client.close();
    });

    test('tidak mengirim body kosong sebagai deskripsi', () async {
      final client = MockClient((request) async {
        final body = jsonDecode(request.body) as Map<String, dynamic>;

        expect(body['title'], 'Materi Tanpa Deskripsi');
        expect(body.containsKey('body'), isFalse);
        expect(body['links'], isEmpty);

        return http.Response(
          jsonEncode({'material': materialJson(body: null)}),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = ClassRepository(
        api: ApiClient(client: client, baseUrl: 'https://example.test'),
      );

      final material = await repository.createMaterial(
        'test-token',
        'class-001',
        title: 'Materi Tanpa Deskripsi',
        body: '   ',
        links: const [],
      );

      expect(material.body, isNull);
      expect(material.attachments, isEmpty);

      client.close();
    });

    test('mengubah respons materi tidak valid menjadi ApiException', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({'unexpected': true}),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = ClassRepository(
        api: ApiClient(client: client, baseUrl: 'https://example.test'),
      );

      await expectLater(
        repository.createMaterial(
          'test-token',
          'class-001',
          title: 'Materi Pengujian',
          links: const [],
        ),
        throwsA(
          isA<ApiException>().having(
            (error) => error.code,
            'code',
            'INVALID_RESPONSE',
          ),
        ),
      );

      client.close();
    });
  });

  group('ClassRepository.uploadAttachments', () {
    test('mengunggah beberapa file melalui multipart field files', () async {
      final firstBytes = Uint8List.fromList([80, 68, 70, 45, 49]);
      final secondBytes = Uint8List.fromList([72, 69, 76, 76, 79]);

      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(
          request.url.path,
          '/api/classes/class-001/materials/material-001/attachments',
        );
        expect(request.headers['Authorization'], 'Bearer test-token');
        expect(request.headers['Accept'], 'application/json');
        expect(
          request.headers['content-type'],
          startsWith('multipart/form-data; boundary='),
        );

        final multipartBody = latin1.decode(request.bodyBytes);

        expect(multipartBody, contains('name="files"'));
        expect(multipartBody, contains('filename="materi.pdf"'));
        expect(multipartBody, contains('filename="catatan.txt"'));
        expect(multipartBody, contains(latin1.decode(firstBytes)));
        expect(multipartBody, contains(latin1.decode(secondBytes)));

        return http.Response(
          jsonEncode({
            'attachments': [
              {
                'id': 'attachment-file-001',
                'kind': 'file',
                'name': 'materi.pdf',
                'mimeType': 'application/pdf',
                'sizeBytes': 5,
                'createdAt': '2026-11-07T08:05:00.000Z',
              },
              {
                'id': 'attachment-file-002',
                'kind': 'file',
                'name': 'catatan.txt',
                'mimeType': 'text/plain',
                'sizeBytes': 5,
                'createdAt': '2026-11-07T08:06:00.000Z',
              },
            ],
          }),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = ClassRepository(
        api: ApiClient(client: client, baseUrl: 'https://example.test'),
      );

      final attachments = await repository.uploadAttachments(
        'test-token',
        'class-001',
        'material-001',
        files: [
          (name: 'materi.pdf', bytes: firstBytes),
          (name: 'catatan.txt', bytes: secondBytes),
        ],
      );

      expect(attachments, hasLength(2));
      expect(attachments.first.isFile, isTrue);
      expect(attachments.first.name, 'materi.pdf');
      expect(attachments.first.mimeType, 'application/pdf');
      expect(attachments.first.sizeBytes, 5);
      expect(attachments.last.name, 'catatan.txt');

      client.close();
    });

    test('meneruskan error validasi unggahan dari backend', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'code': 'VALIDATION_ERROR',
            'message': 'Maksimal 10 lampiran per materi.',
            'fields': {'files': 'Jumlah lampiran melebihi batas.'},
          }),
          422,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = ClassRepository(
        api: ApiClient(client: client, baseUrl: 'https://example.test'),
      );

      await expectLater(
        repository.uploadAttachments(
          'test-token',
          'class-001',
          'material-001',
          files: [
            (name: 'materi.pdf', bytes: Uint8List.fromList([1, 2, 3])),
          ],
        ),
        throwsA(
          isA<ApiException>()
              .having((error) => error.code, 'code', 'VALIDATION_ERROR')
              .having((error) => error.statusCode, 'statusCode', 422)
              .having(
                (error) => error.fields['files'],
                'files error',
                'Jumlah lampiran melebihi batas.',
              ),
        ),
      );

      client.close();
    });
  });
}

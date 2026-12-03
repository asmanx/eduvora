import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:eduvora/core/errors/api_exception.dart';
import 'package:eduvora/core/network/api_client.dart';
import 'package:eduvora/features/materials/data/models/flashcard.dart';
import 'package:eduvora/features/materials/data/repositories/flashcard_repository.dart';

Map<String, dynamic> flashcardJson({
  String id = 'flashcard-001',
  String question = 'Apa itu database?',
  String answer = 'Kumpulan data terstruktur.',
  String subject = 'Basis Data',
}) {
  return {
    'id': id,
    'question': question,
    'answer': answer,
    'subject': subject,
    'createdAt': '2026-11-08T08:00:00.000Z',
    'updatedAt': '2026-11-08T08:05:00.000Z',
  };
}

void main() {
  group('FlashcardRepository.list', () {
    test('mengambil daftar flashcard dengan autentikasi', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/flashcards');
        expect(request.headers['Authorization'], 'Bearer test-token');
        expect(request.headers['Accept'], 'application/json');

        return http.Response(
          jsonEncode({
            'flashcards': [flashcardJson()],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = FlashcardRepository(api: _api(client));

      final cards = await repository.list('test-token');

      expect(cards, hasLength(1));
      expect(cards.first, isA<Flashcard>());
      expect(cards.first.id, 'flashcard-001');
      expect(cards.first.question, 'Apa itu database?');
      expect(cards.first.subject, 'Basis Data');

      client.close();
    });

    test('mengembalikan daftar kosong jika belum ada flashcard', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({'flashcards': []}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = FlashcardRepository(api: _api(client));

      expect(await repository.list('test-token'), isEmpty);

      client.close();
    });

    test('respons JSON tidak valid menghasilkan ApiException', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({'unexpected': true}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = FlashcardRepository(api: _api(client));

      await expectLater(
        repository.list('test-token'),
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

  group('FlashcardRepository.create', () {
    test('mengirim pertanyaan, jawaban, dan subject', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/flashcards');
        expect(request.headers['Authorization'], 'Bearer test-token');

        final body = jsonDecode(request.body) as Map<String, dynamic>;

        expect(body['question'], 'Apa itu database?');
        expect(body['answer'], 'Kumpulan data terstruktur.');
        expect(body['subject'], 'Basis Data');

        return http.Response(
          jsonEncode({'flashcard': flashcardJson()}),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = FlashcardRepository(api: _api(client));

      final card = await repository.create(
        'test-token',
        question: 'Apa itu database?',
        answer: 'Kumpulan data terstruktur.',
        subject: 'Basis Data',
      );

      expect(card.id, 'flashcard-001');
      expect(card.question, 'Apa itu database?');

      client.close();
    });

    test('respons create tidak valid menghasilkan ApiException', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({'unexpected': true}),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = FlashcardRepository(api: _api(client));

      await expectLater(
        repository.create(
          'test-token',
          question: 'Pertanyaan',
          answer: 'Jawaban',
          subject: 'Basis Data',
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

  group('FlashcardRepository.update', () {
    test('mengirim perubahan melalui PATCH', () async {
      final client = MockClient((request) async {
        expect(request.method, 'PATCH');
        expect(request.url.path, '/api/flashcards/flashcard-001');

        final body = jsonDecode(request.body) as Map<String, dynamic>;

        expect(body, {'question': 'Apa fungsi database?'});

        return http.Response(
          jsonEncode({
            'flashcard': flashcardJson(question: 'Apa fungsi database?'),
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = FlashcardRepository(api: _api(client));

      final card = await repository.update(
        'test-token',
        'flashcard-001',
        question: 'Apa fungsi database?',
      );

      expect(card.question, 'Apa fungsi database?');

      client.close();
    });
  });

  group('FlashcardRepository.delete', () {
    test('menghapus flashcard melalui DELETE', () async {
      final client = MockClient((request) async {
        expect(request.method, 'DELETE');
        expect(request.url.path, '/api/flashcards/flashcard-001');
        expect(request.headers['Authorization'], 'Bearer test-token');

        return http.Response('', 204);
      });

      final repository = FlashcardRepository(api: _api(client));

      await expectLater(
        repository.delete('test-token', 'flashcard-001'),
        completes,
      );

      client.close();
    });
  });
}

ApiClient _api(http.Client client) {
  return ApiClient(client: client, baseUrl: 'https://example.test');
}

import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/api_client.dart';
import '../models/flashcard.dart';

class FlashcardRepository {
  FlashcardRepository({required this.api});

  final ApiClient api;

  Future<List<Flashcard>> list(String token) async {
    final json = await api.get('/api/flashcards', token: token);

    return _parse(
      () => (json['flashcards'] as List<dynamic>)
          .map((item) => Flashcard.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<Flashcard> create(
    String token, {
    required String question,
    required String answer,
    required String subject,
  }) async {
    final json = await api.post(
      '/api/flashcards',
      token: token,
      body: {'question': question, 'answer': answer, 'subject': subject},
    );

    return _parse(
      () => Flashcard.fromJson(json['flashcard'] as Map<String, dynamic>),
    );
  }

  Future<Flashcard> update(
    String token,
    String id, {
    String? question,
    String? answer,
    String? subject,
  }) async {
    final body = <String, dynamic>{
      'question': ?question,
      'answer': ?answer,
      'subject': ?subject,
    };

    final json = await api.patch(
      '/api/flashcards/$id',
      token: token,
      body: body,
    );

    return _parse(
      () => Flashcard.fromJson(json['flashcard'] as Map<String, dynamic>),
    );
  }

  Future<void> delete(String token, String id) async {
    await api.delete('/api/flashcards/$id', token: token);
  }

  T _parse<T>(T Function() build) {
    try {
      return build();
    } on TypeError {
      throw const ApiException(
        code: 'INVALID_RESPONSE',
        message: 'Respons server tidak dikenali.',
      );
    } on FormatException {
      throw const ApiException(
        code: 'INVALID_RESPONSE',
        message: 'Respons server tidak dikenali.',
      );
    }
  }
}

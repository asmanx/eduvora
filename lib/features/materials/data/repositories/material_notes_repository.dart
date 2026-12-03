import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/api_client.dart';
import '../models/material_note.dart';

class MaterialNotesRepository {
  MaterialNotesRepository({required this._api});

  final ApiClient _api;

  Future<List<MaterialNote>> list(String token) async {
    final json = await _api.get('/api/notes', token: token);

    return _parse(
      () => (json['notes'] as List<dynamic>)
          .map((item) => MaterialNote.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<MaterialNote> create(
    String token, {
    required String title,
    required String subject,
    required String content,
  }) async {
    final json = await _api.post(
      '/api/notes',
      token: token,
      body: {'title': title, 'subject': subject, 'content': content},
    );

    return _parse(
      () => MaterialNote.fromJson(json['note'] as Map<String, dynamic>),
    );
  }

  Future<MaterialNote> update(
    String token,
    String id, {
    String? title,
    String? subject,
    String? content,
    bool? isPinned,
  }) async {
    final body = <String, dynamic>{
      'title': ?title,
      'subject': ?subject,
      'content': ?content,
      'isPinned': ?isPinned,
    };

    final json = await _api.patch('/api/notes/$id', token: token, body: body);

    return _parse(
      () => MaterialNote.fromJson(json['note'] as Map<String, dynamic>),
    );
  }

  Future<void> delete(String token, String id) async {
    await _api.delete('/api/notes/$id', token: token);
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

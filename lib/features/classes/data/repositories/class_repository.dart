import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/api_client.dart';
import '../models/class_room.dart';

/// Satu-satunya pintu komunikasi fitur kelas dengan backend.
class ClassRepository {
  ClassRepository({required ApiClient api}) : _api = api;

  final ApiClient _api;

  Future<List<ClassRoom>> list(String token) async {
    final json = await _api.get('/api/classes', token: token);
    return _parse(
      () => (json['classes'] as List<dynamic>)
          .map((e) => ClassRoom.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<ClassRoom> create(
    String token, {
    required String name,
    String? description,
  }) async {
    final json = await _api.post(
      '/api/classes',
      token: token,
      body: {
        'name': name,
        if (description != null && description.isNotEmpty)
          'description': description,
      },
    );
    return _parse(
      () => ClassRoom.fromJson(json['class'] as Map<String, dynamic>),
    );
  }

  Future<ClassRoom> join(String token, String joinCode) async {
    final json = await _api.post(
      '/api/classes/join',
      token: token,
      body: {'joinCode': joinCode},
    );
    return _parse(
      () => ClassRoom.fromJson(json['class'] as Map<String, dynamic>),
    );
  }

  Future<ClassDetail> detail(String token, String id) async {
    final json = await _api.get('/api/classes/$id', token: token);
    return _parse(() => ClassDetail.fromJson(json));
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

import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/api_client.dart';
import '../models/auth_session.dart';
import '../models/user_role.dart';

/// Satu-satunya pintu komunikasi fitur auth dengan backend.
class AuthRepository {
  // Parameter publik untuk dependency injection.
  // ignore: prefer_initializing_formals
  AuthRepository({required ApiClient api}) : _api = api;

  final ApiClient _api;

  Future<AuthSession> register({
    required String displayName,
    required String username,
    required String password,
    required UserRole role,
  }) async {
    final json = await _api.post(
      '/api/auth/register',
      body: {
        'displayName': displayName,
        'username': username,
        'password': password,
        'role': role.apiValue,
      },
    );
    return _parse(() => AuthSession.fromJson(json));
  }

  Future<AuthSession> login({
    required String username,
    required String password,
  }) async {
    final json = await _api.post(
      '/api/auth/login',
      body: {'username': username, 'password': password},
    );
    return _parse(() => AuthSession.fromJson(json));
  }

  /// Memvalidasi token ke server dan mengambil data pengguna terbaru.
  Future<AuthSession> me(String token) async {
    final json = await _api.get('/api/auth/me', token: token);
    return _parse(
      () => AuthSession.fromUser(
        json['user'] as Map<String, dynamic>,
        token: token,
      ),
    );
  }

  AuthSession _parse(AuthSession Function() build) {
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

import 'dart:typed_data';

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

  /// Memperbarui nama tampilan dan username akun siswa.
  Future<AuthSession> updateProfile({
    required String token,
    required String displayName,
    required String username,
  }) async {
    final json = await _api.patch(
      '/api/auth/profile',
      token: token,
      body: {'displayName': displayName, 'username': username},
    );

    return _parse(
      () => AuthSession.fromUser(
        json['user'] as Map<String, dynamic>,
        token: token,
      ),
    );
  }

  /// Mengunggah foto profil siswa.
  Future<AuthSession> uploadAvatar({
    required String token,
    required String name,
    required Uint8List bytes,
  }) async {
    final json = await _api.postFiles(
      '/api/auth/avatar',
      token: token,
      fieldName: 'avatar',
      files: [(name: name, bytes: bytes)],
    );

    return _parse(
      () => AuthSession.fromUser(
        json['user'] as Map<String, dynamic>,
        token: token,
      ),
    );
  }

  /// Mengambil foto profil pengguna yang sedang login.
  Future<Uint8List> getAvatar(String token) {
    return _api.getBytes('/api/auth/avatar', token: token);
  }

  /// Mengganti password setelah diverifikasi oleh backend.
  Future<void> changePassword({
    required String token,
    required String currentPassword,
    required String newPassword,
  }) async {
    await _api.patch(
      '/api/auth/password',
      token: token,
      body: {'currentPassword': currentPassword, 'newPassword': newPassword},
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

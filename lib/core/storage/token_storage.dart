import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Penyimpanan token akses di perangkat.
///
/// Mobile: memakai penyimpanan aman bawaan platform.
/// Web: memakai penyimpanan browser, tingkat keamanannya lebih rendah.
class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _tokenKey = 'eduvora_access_token';

  final FlutterSecureStorage _storage;

  Future<void> saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  /// Mengembalikan null jika belum ada token tersimpan.
  Future<String?> readToken() async {
    final token = await _storage.read(key: _tokenKey);
    if (token == null || token.isEmpty) return null;
    return token;
  }

  Future<void> deleteToken() => _storage.delete(key: _tokenKey);
}
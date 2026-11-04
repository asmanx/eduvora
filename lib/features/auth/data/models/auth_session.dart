import 'user_role.dart';

/// Sesi pengguna yang sedang login (disimpan di memori).
///
/// Token disimpan terpisah lewat `TokenStorage`.
class AuthSession {
  const AuthSession({
    required this.token,
    required this.username,
    required this.displayName,
    required this.role,
  });

  /// Dari respons register/login: {token, user: {...}}.
  factory AuthSession.fromJson(Map<String, dynamic> json) =>
      AuthSession.fromUser(
        json['user'] as Map<String, dynamic>,
        token: json['token'] as String,
      );

  /// Dari objek user (respons /me tidak membawa token, jadi diberikan terpisah).
  factory AuthSession.fromUser(
    Map<String, dynamic> user, {
    required String token,
  }) =>
      AuthSession(
        token: token,
        username: user['username'] as String,
        displayName: user['displayName'] as String,
        role: UserRole.fromApi(user['role'] as String),
      );

  final String token;

  /// Unik antar pengguna, dipakai untuk login.
  final String username;

  /// Nama yang tampil di aplikasi, bebas dan tidak harus unik.
  final String displayName;

  final UserRole role;
}
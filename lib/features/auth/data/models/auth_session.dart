import 'user_role.dart';

/// Sesi pengguna yang sedang login (disimpan di memori).
///
/// Token disimpan terpisah lewat TokenStorage.
class AuthSession {
  const AuthSession({
    required this.token,
    required this.username,
    required this.displayName,
    required this.role,
    this.hasAvatar = false,
  });

  factory AuthSession.fromJson(Map<String, dynamic> json) =>
      AuthSession.fromUser(
        json['user'] as Map<String, dynamic>,
        token: json['token'] as String,
      );

  factory AuthSession.fromUser(
    Map<String, dynamic> user, {
    required String token,
  }) => AuthSession(
    token: token,
    username: user['username'] as String,
    displayName: user['displayName'] as String,
    role: UserRole.fromApi(user['role'] as String),
    hasAvatar: user['hasAvatar'] == true,
  );

  final String token;
  final String username;
  final String displayName;
  final UserRole role;
  final bool hasAvatar;
}

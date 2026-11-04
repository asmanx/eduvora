import 'user_role.dart';

/// Sesi pengguna yang sedang login (disimpan di memori).
///
/// Token disimpan terpisah lewat `TokenStorage`. Pembuatan dari respons
/// backend (fromJson) sengaja belum ada sampai kontrak API dikonfirmasi.
class AuthSession {
  const AuthSession({
    required this.token,
    required this.username,
    required this.displayName,
    required this.role,
  });

  final String token;

  /// Unik antar pengguna, dipakai untuk login.
  final String username;

  /// Nama yang tampil di aplikasi, bebas dan tidak harus unik.
  final String displayName;

  final UserRole role;
}
import 'package:flutter/foundation.dart';

import '../../../core/storage/token_storage.dart';
import '../data/models/auth_session.dart';

enum AuthStatus { checking, authenticated, unauthenticated }

/// Status login aplikasi. Didengarkan oleh router untuk mengatur halaman.
class AuthController extends ChangeNotifier {
  AuthController({TokenStorage? tokenStorage})
      : _tokenStorage = tokenStorage ?? TokenStorage();

  final TokenStorage _tokenStorage;

  AuthStatus _status = AuthStatus.checking;
  AuthSession? _session;

  AuthStatus get status => _status;
  AuthSession? get session => _session;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  /// Dipanggil sekali saat aplikasi dibuka.
  Future<void> restore() async {
    try {
      final token = await _tokenStorage.readToken();
      if (token != null) {
        // TODO(backend): validasi token ke endpoint "saya" (misalnya
        // GET /auth/me) lalu bangun AuthSession dari responsnya. Sebelum
        // backend ada, sesi tidak bisa dipulihkan, jadi token dibuang.
        await _tokenStorage.deleteToken();
      }
    } catch (_) {
      // Penyimpanan tidak bisa dibaca: anggap belum login.
    }
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  /// Menandai pengguna sudah login.
  ///
  /// [persistToken] false = sesi hanya di memori (dipakai placeholder
  /// sebelum backend ada).
  Future<void> signIn(AuthSession session, {bool persistToken = true}) async {
    if (persistToken) {
      await _tokenStorage.saveToken(session.token);
    }
    _session = session;
    _status = AuthStatus.authenticated;
    notifyListeners();
  }

  Future<void> signOut() async {
    try {
      await _tokenStorage.deleteToken();
    } catch (_) {
      // Tetap keluar walau penyimpanan gagal dibersihkan.
    }
    _session = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}
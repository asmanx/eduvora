// ignore_for_file: prefer_initializing_formals

import 'package:flutter/foundation.dart';

import '../../../core/errors/api_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../data/models/auth_session.dart';
import '../data/models/user_role.dart';
import '../data/repositories/auth_repository.dart';

enum AuthStatus { checking, authenticated, unauthenticated }

/// Status login aplikasi. Didengarkan oleh router untuk mengatur halaman.
class AuthController extends ChangeNotifier {
  AuthController({
    required AuthRepository repository,
    TokenStorage? tokenStorage,
  }) : _repository = repository,
       _tokenStorage = tokenStorage ?? TokenStorage();

  final AuthRepository _repository;
  final TokenStorage _tokenStorage;

  AuthStatus _status = AuthStatus.checking;
  AuthSession? _session;

  AuthStatus get status => _status;
  AuthSession? get session => _session;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  /// Dipanggil sekali saat aplikasi dibuka: memulihkan sesi lewat /api/auth/me.
  Future<void> restore() async {
    try {
      final token = await _tokenStorage.readToken();
      if (token != null) {
        final session = await _repository.me(token);
        _session = session;
        _status = AuthStatus.authenticated;
        notifyListeners();
        return;
      }
    } on ApiException catch (e) {
      // Token ditolak server: buang. Masalah jaringan: token dipertahankan
      // agar sesi bisa dipulihkan pada pembukaan berikutnya.
      if (e.isInvalidToken) await _safeDeleteToken();
    } catch (_) {
      // Penyimpanan tidak bisa dibaca: anggap belum login.
    }
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    final session = await _repository.login(
      username: username,
      password: password,
    );
    await _start(session);
  }

  Future<void> register({
    required String displayName,
    required String username,
    required String password,
    required UserRole role,
  }) async {
    final session = await _repository.register(
      displayName: displayName,
      username: username,
      password: password,
      role: role,
    );
    await _start(session);
  }

  Future<void> signOut() async {
    await _safeDeleteToken();
    _session = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<void> _start(AuthSession session) async {
    try {
      await _tokenStorage.saveToken(session.token);
    } catch (_) {
      // Sesi tetap berjalan di memori walau token gagal disimpan.
    }
    _session = session;
    _status = AuthStatus.authenticated;
    notifyListeners();
  }

  Future<void> _safeDeleteToken() async {
    try {
      await _tokenStorage.deleteToken();
    } catch (_) {
      // Tetap lanjut walau penyimpanan gagal dibersihkan.
    }
  }
}

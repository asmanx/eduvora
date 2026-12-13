// ignore_for_file: prefer_initializing_formals

import 'package:flutter/foundation.dart';

import '../../../core/errors/api_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../data/models/auth_session.dart';
import '../data/models/user_role.dart';
import '../data/repositories/auth_repository.dart';

enum AuthStatus { checking, authenticated, unauthenticated, restoreFailed }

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

  Uint8List? _avatarBytes;
  bool _avatarLoading = false;
  bool _avatarLoaded = false;

  AuthStatus get status => _status;
  AuthSession? get session => _session;
  Uint8List? get avatarBytes => _avatarBytes;
  bool get isAvatarLoading => _avatarLoading;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  bool _isRestoring = false;

  Future<void> restore() async {
    if (_isRestoring) return;

    _isRestoring = true;
    _status = AuthStatus.checking;
    notifyListeners();

    try {
      final token = await _tokenStorage.readToken();

      if (token == null) {
        _session = null;
        _status = AuthStatus.unauthenticated;
        return;
      }

      final session = await _repository.me(token);
      _session = session;
      _avatarBytes = null;
      _avatarLoaded = false;
      _status = AuthStatus.authenticated;
    } on ApiException catch (e) {
      if (e.isInvalidToken) {
        await _safeDeleteToken();
        _session = null;
        _status = AuthStatus.unauthenticated;
      } else {
        // Token dipertahankan jika server atau jaringan bermasalah.
        _status = AuthStatus.restoreFailed;
      }
    } catch (_) {
      // Termasuk kegagalan membaca penyimpanan.
      // Jangan menghapus token karena penyebabnya belum diketahui.
      _status = AuthStatus.restoreFailed;
    } finally {
      _isRestoring = false;
      notifyListeners();
    }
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

  Future<void> updateProfile({
    required String displayName,
    required String username,
  }) async {
    final currentSession = _session;

    if (currentSession == null) {
      throw const ApiException(
        code: 'UNAUTHENTICATED',
        message: 'Sesi login tidak ditemukan. Silakan login kembali.',
      );
    }

    final updatedSession = await _repository.updateProfile(
      token: currentSession.token,
      displayName: displayName,
      username: username,
    );

    _session = updatedSession;
    notifyListeners();
  }

  /// Mengambil foto profil jika tersedia dan belum di-cache.
  Future<void> loadAvatar() async {
    final currentSession = _session;

    if (currentSession == null ||
        currentSession.role != UserRole.student ||
        !currentSession.hasAvatar ||
        _avatarLoaded ||
        _avatarLoading) {
      return;
    }

    _avatarLoading = true;
    notifyListeners();

    try {
      _avatarBytes = await _repository.getAvatar(currentSession.token);
    } catch (_) {
      // Kegagalan memuat foto tidak mengganggu halaman profil.
    } finally {
      _avatarLoading = false;
      _avatarLoaded = true;
      notifyListeners();
    }
  }

  /// Mengunggah foto profil siswa dan memperbarui cache.
  Future<void> uploadAvatar({
    required String name,
    required Uint8List bytes,
  }) async {
    final currentSession = _session;

    if (currentSession == null) {
      throw const ApiException(
        code: 'UNAUTHENTICATED',
        message: 'Sesi login tidak ditemukan. Silakan login kembali.',
      );
    }

    if (currentSession.role != UserRole.student) {
      throw const ApiException(
        code: 'FORBIDDEN',
        message: 'Fitur foto profil hanya tersedia untuk siswa.',
      );
    }

    final updatedSession = await _repository.uploadAvatar(
      token: currentSession.token,
      name: name,
      bytes: bytes,
    );

    _session = updatedSession;
    _avatarBytes = bytes;
    _avatarLoaded = true;
    notifyListeners();
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final currentSession = _session;

    if (currentSession == null) {
      throw const ApiException(
        code: 'UNAUTHENTICATED',
        message: 'Sesi login tidak ditemukan. Silakan login kembali.',
      );
    }

    await _repository.changePassword(
      token: currentSession.token,
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  Future<void> signOut() async {
    await _safeDeleteToken();
    _session = null;
    _avatarBytes = null;
    _avatarLoaded = false;
    _avatarLoading = false;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<void> _start(AuthSession session) async {
    try {
      await _tokenStorage.saveToken(session.token);
    } catch (_) {
      // Sesi tetap berjalan di memori.
    }

    _session = session;
    _avatarBytes = null;
    _avatarLoaded = false;
    _avatarLoading = false;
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

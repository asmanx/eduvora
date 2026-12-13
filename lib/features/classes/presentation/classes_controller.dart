// ignore_for_file: prefer_initializing_formals

import 'package:flutter/foundation.dart';

import '../../../core/errors/api_exception.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/models/class_announcement.dart';
import '../data/models/class_room.dart';
import '../data/models/class_material.dart';
import '../data/models/class_progress.dart';
import '../data/repositories/class_repository.dart';

enum LoadStatus { idle, loading, loaded, error }

/// Daftar kelas milik pengguna yang sedang login.
/// Dimuat otomatis setelah login dan dibersihkan saat keluar.
class ClassesController extends ChangeNotifier {
  ClassesController({
    required ClassRepository repository,
    required AuthController auth,
  }) : _repository = repository,
       _auth = auth {
    _auth.addListener(_onAuthChanged);
  }

  final ClassRepository _repository;
  final AuthController _auth;

  List<ClassRoom> _classes = const [];
  LoadStatus _status = LoadStatus.idle;
  String? _error;

  List<ClassRoom> get classes => _classes;
  LoadStatus get status => _status;
  String? get error => _error;

  void _onAuthChanged() {
    if (_auth.isAuthenticated) {
      if (_status == LoadStatus.idle) load();
    } else if (_status != LoadStatus.idle || _classes.isNotEmpty) {
      _classes = const [];
      _status = LoadStatus.idle;
      _error = null;
      notifyListeners();
    }
  }

  Future<void> load() async {
    final token = _auth.session?.token;
    if (token == null || _status == LoadStatus.loading) return;

    _status = LoadStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final result = await _repository.list(token);
      if (_auth.session?.token != token) return;
      _classes = result;
      _status = LoadStatus.loaded;
    } on ApiException catch (e) {
      if (_auth.session?.token != token) return;
      if (e.isInvalidToken) {
        await _auth.signOut();
        return;
      }
      _error = e.message;
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  Future<ClassRoom> create({required String name, String? description}) async {
    final created = await _guard(
      (token) =>
          _repository.create(token, name: name, description: description),
    );
    _classes = [created, ..._classes];
    _status = LoadStatus.loaded;
    notifyListeners();
    return created;
  }

  Future<ClassRoom> join(String joinCode) async {
    final joined = await _guard((token) => _repository.join(token, joinCode));
    _classes = [joined, ..._classes.where((c) => c.id != joined.id)];
    _status = LoadStatus.loaded;
    notifyListeners();
    return joined;
  }

  Future<List<ClassMaterial>> listMaterials(String classId) =>
      _guard((token) => _repository.listMaterials(token, classId));

  /// Membuka detail materi dan memulai progres jika pengguna adalah siswa.
  Future<ClassMaterial> openMaterial({
    required String classId,
    required String materialId,
    required bool trackProgress,
  }) {
    return _guard((token) async {
      if (trackProgress) {
        await _repository.startMaterialProgress(token, classId, materialId);
      }

      return _repository.detailMaterial(token, classId, materialId);
    });
  }

  /// Menandai materi sebagai selesai dipelajari oleh siswa.
  Future<MaterialProgress> completeMaterial({
    required String classId,
    required String materialId,
  }) {
    return _guard(
      (token) =>
          _repository.completeMaterialProgress(token, classId, materialId),
    );
  }

  Future<ClassMaterial> createMaterial({
    required String classId,
    required String title,
    String? body,
    required List<Map<String, String>> links,
  }) {
    return _guard(
      (token) => _repository.createMaterial(
        token,
        classId,
        title: title,
        body: body,
        links: links,
      ),
    );
  }

  Future<List<MaterialAttachment>> uploadAttachments({
    required String classId,
    required String materialId,
    required List<({String name, Uint8List bytes})> files,
  }) {
    return _guard(
      (token) => _repository.uploadAttachments(
        token,
        classId,
        materialId,
        files: files,
      ),
    );
  }

  /// Mengambil statistik progres siswa pada kelas tertentu.
  Future<ClassProgress> getClassProgress(String classId) {
    return _guard((token) => _repository.getClassProgress(token, classId));
  }

  /// Mengambil pengumuman kelas.
  Future<List<ClassAnnouncement>> listAnnouncements(String classId) {
    return _guard((token) => _repository.listAnnouncements(token, classId));
  }

  /// Menerbitkan pengumuman kelas.
  Future<ClassAnnouncement> createAnnouncement({
    required String classId,
    required String title,
    required String body,
  }) {
    return _guard(
      (token) => _repository.createAnnouncement(
        token,
        classId,
        title: title,
        body: body,
      ),
    );
  }

  /// Memperbarui pengumuman milik guru.
  Future<ClassAnnouncement> updateAnnouncement({
    required String classId,
    required String announcementId,
    required String title,
    required String body,
  }) {
    return _guard(
      (token) => _repository.updateAnnouncement(
        token,
        classId,
        announcementId,
        title: title,
        body: body,
      ),
    );
  }

  /// Menghapus pengumuman milik guru.
  Future<void> deleteAnnouncement({
    required String classId,
    required String announcementId,
  }) {
    return _guard(
      (token) => _repository.deleteAnnouncement(token, classId, announcementId),
    );
  }

  Future<ClassDetail> detail(String id) =>
      _guard((token) => _repository.detail(token, id));

  Future<Uint8List> downloadAttachment({
    required String classId,
    required String materialId,
    required String attachmentId,
  }) {
    return _guard(
      (token) => _repository.downloadAttachment(
        token,
        classId,
        materialId,
        attachmentId,
      ),
    );
  }

  Future<T> _guard<T>(Future<T> Function(String token) run) async {
    final token = _auth.session?.token;
    if (token == null) {
      throw const ApiException(
        code: 'INVALID_TOKEN',
        message: 'Sesi berakhir. Silakan masuk lagi.',
      );
    }
    try {
      return await run(token);
    } on ApiException catch (e) {
      if (e.isInvalidToken) await _auth.signOut();
      rethrow;
    }
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }
}

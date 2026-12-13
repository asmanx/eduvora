import 'dart:typed_data';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/api_client.dart';
import '../models/class_announcement.dart';
import '../models/class_room.dart';
import '../models/class_material.dart';
import '../models/class_progress.dart';

/// Satu-satunya pintu komunikasi fitur kelas dengan backend.
class ClassRepository {
  // Nama parameter publik berbeda dari field privat repository.
  // ignore: prefer_initializing_formals
  ClassRepository({required ApiClient api}) : _api = api;

  final ApiClient _api;

  Future<List<ClassRoom>> list(String token) async {
    final json = await _api.get('/api/classes', token: token);
    return _parse(
      () => (json['classes'] as List<dynamic>)
          .map((e) => ClassRoom.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<ClassRoom> create(
    String token, {
    required String name,
    String? description,
  }) async {
    final json = await _api.post(
      '/api/classes',
      token: token,
      body: {
        'name': name,
        if (description != null && description.isNotEmpty)
          'description': description,
      },
    );
    return _parse(
      () => ClassRoom.fromJson(json['class'] as Map<String, dynamic>),
    );
  }

  Future<ClassRoom> join(String token, String joinCode) async {
    final json = await _api.post(
      '/api/classes/join',
      token: token,
      body: {'joinCode': joinCode},
    );
    return _parse(
      () => ClassRoom.fromJson(json['class'] as Map<String, dynamic>),
    );
  }

  Future<List<ClassMaterial>> listMaterials(
    String token,
    String classId,
  ) async {
    final json = await _api.get(
      '/api/classes/$classId/materials',
      token: token,
    );

    return _parse(
      () => (json['materials'] as List<dynamic>)
          .map((item) => ClassMaterial.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Mengambil detail materi beserta lampiran dan progres siswa.
  Future<ClassMaterial> detailMaterial(
    String token,
    String classId,
    String materialId,
  ) async {
    final json = await _api.get(
      '/api/classes/$classId/materials/$materialId',
      token: token,
    );

    return _parse(
      () => ClassMaterial.fromJson(json['material'] as Map<String, dynamic>),
    );
  }

  /// Membuat progres saat siswa pertama kali membuka materi.
  Future<MaterialProgress> startMaterialProgress(
    String token,
    String classId,
    String materialId,
  ) async {
    final json = await _api.post(
      '/api/classes/$classId/materials/$materialId/progress/start',
      token: token,
    );

    return _parse(
      () => MaterialProgress.fromJson(json['progress'] as Map<String, dynamic>),
    );
  }

  /// Menandai materi sebagai selesai dipelajari.
  Future<MaterialProgress> completeMaterialProgress(
    String token,
    String classId,
    String materialId,
  ) async {
    final json = await _api.patch(
      '/api/classes/$classId/materials/$materialId/progress/complete',
      token: token,
      body: const {},
    );

    return _parse(
      () => MaterialProgress.fromJson(json['progress'] as Map<String, dynamic>),
    );
  }

  /// Membuat materi pembelajaran baru pada kelas.
  Future<ClassMaterial> createMaterial(
    String token,
    String classId, {
    required String title,
    String? body,
    required List<Map<String, String>> links,
  }) async {
    final json = await _api.post(
      '/api/classes/$classId/materials',
      token: token,
      body: {
        'title': title,
        if (body != null && body.trim().isNotEmpty) 'body': body,
        'links': links,
      },
    );

    return _parse(
      () => ClassMaterial.fromJson(json['material'] as Map<String, dynamic>),
    );
  }

  /// Mengunggah lampiran file untuk materi yang sudah dibuat.
  Future<List<MaterialAttachment>> uploadAttachments(
    String token,
    String classId,
    String materialId, {
    required List<({String name, Uint8List bytes})> files,
  }) async {
    final json = await _api.postFiles(
      '/api/classes/$classId/materials/$materialId/attachments',
      token: token,
      files: files,
    );

    return _parse(
      () => (json['attachments'] as List<dynamic>)
          .map(
            (item) => MaterialAttachment.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  Future<Uint8List> downloadAttachment(
    String token,
    String classId,
    String materialId,
    String attachmentId,
  ) {
    return _api.getBytes(
      '/api/classes/$classId/materials/$materialId/attachments/$attachmentId/download',
      token: token,
    );
  }

  /// Mengambil ringkasan progres seluruh siswa pada kelas yang diampu guru.
  Future<ClassProgress> getClassProgress(String token, String classId) async {
    final json = await _api.get('/api/classes/$classId/progress', token: token);

    return _parse(() => ClassProgress.fromJson(json));
  }

  /// Mengambil daftar pengumuman pada kelas.
  Future<List<ClassAnnouncement>> listAnnouncements(
    String token,
    String classId,
  ) async {
    final json = await _api.get(
      '/api/classes/$classId/announcements',
      token: token,
    );

    return _parse(
      () => (json['announcements'] as List<dynamic>)
          .map(
            (item) => ClassAnnouncement.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  /// Menerbitkan pengumuman baru pada kelas.
  Future<ClassAnnouncement> createAnnouncement(
    String token,
    String classId, {
    required String title,
    required String body,
  }) async {
    final json = await _api.post(
      '/api/classes/$classId/announcements',
      token: token,
      body: {'title': title, 'body': body},
    );

    return _parse(
      () => ClassAnnouncement.fromJson(
        json['announcement'] as Map<String, dynamic>,
      ),
    );
  }

  /// Memperbarui pengumuman milik guru yang sedang login.
  Future<ClassAnnouncement> updateAnnouncement(
    String token,
    String classId,
    String announcementId, {
    required String title,
    required String body,
  }) async {
    final json = await _api.patch(
      '/api/classes/$classId/announcements/$announcementId',
      token: token,
      body: {'title': title, 'body': body},
    );

    return _parse(
      () => ClassAnnouncement.fromJson(
        json['announcement'] as Map<String, dynamic>,
      ),
    );
  }

  /// Menghapus pengumuman milik guru yang sedang login.
  Future<void> deleteAnnouncement(
    String token,
    String classId,
    String announcementId,
  ) async {
    await _api.delete(
      '/api/classes/$classId/announcements/$announcementId',
      token: token,
    );
  }

  Future<ClassDetail> detail(String token, String id) async {
    final json = await _api.get('/api/classes/$id', token: token);
    return _parse(() => ClassDetail.fromJson(json));
  }

  T _parse<T>(T Function() build) {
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

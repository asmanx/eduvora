import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/api_client.dart';
import '../models/class_schedule.dart';

/// Satu-satunya pintu komunikasi fitur jadwal dengan backend.
class ScheduleRepository {
  // ignore: prefer_initializing_formals
  ScheduleRepository({required ApiClient api}) : _api = api;

  final ApiClient _api;

  /// Mengambil jadwal aktif yang dapat diakses pengguna.
  Future<List<ClassSchedule>> list(String token) async {
    final json = await _api.get('/api/schedules', token: token);

    return _parse(
      () => (json['schedules'] as List<dynamic>)
          .map((item) => ClassSchedule.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Membuat jadwal baru pada kelas yang diampu guru.
  Future<ClassSchedule> create(
    String token,
    String classId, {
    required int dayOfWeek,
    required String startTime,
    required String endTime,
    String? room,
  }) async {
    final json = await _api.post(
      '/api/classes/$classId/schedules',
      token: token,
      body: {
        'dayOfWeek': dayOfWeek,
        'startTime': startTime,
        'endTime': endTime,
        'room': room,
      },
    );

    return _parse(
      () => ClassSchedule.fromJson(json['schedule'] as Map<String, dynamic>),
    );
  }

  /// Memperbarui jadwal yang sudah ada.
  Future<ClassSchedule> update(
    String token,
    String classId,
    String scheduleId, {
    required int dayOfWeek,
    required String startTime,
    required String endTime,
    String? room,
  }) async {
    final json = await _api.patch(
      '/api/classes/$classId/schedules/$scheduleId',
      token: token,
      body: {
        'dayOfWeek': dayOfWeek,
        'startTime': startTime,
        'endTime': endTime,
        'room': room,
      },
    );

    return _parse(
      () => ClassSchedule.fromJson(json['schedule'] as Map<String, dynamic>),
    );
  }

  /// Mengaktifkan atau menonaktifkan jadwal.
  Future<ClassSchedule> updateStatus(
    String token,
    String classId,
    String scheduleId, {
    required bool isActive,
  }) async {
    final json = await _api.patch(
      '/api/classes/$classId/schedules/$scheduleId/status',
      token: token,
      body: {'isActive': isActive},
    );

    return _parse(
      () => ClassSchedule.fromJson(json['schedule'] as Map<String, dynamic>),
    );
  }

  /// Menghapus jadwal secara permanen.
  Future<void> delete(String token, String classId, String scheduleId) async {
    await _api.delete(
      '/api/classes/$classId/schedules/$scheduleId',
      token: token,
    );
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

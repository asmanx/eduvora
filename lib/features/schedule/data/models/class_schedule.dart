class ClassSchedule {
  const ClassSchedule({
    required this.id,
    required this.classId,
    required this.subjectName,
    required this.teacherName,
    required this.dayOfWeek,
    required this.startHour,
    required this.startMinute,
    required this.endHour,
    required this.endMinute,
    this.room,
    required this.isActive,
  });

  factory ClassSchedule.fromJson(Map<String, dynamic> json) {
    final start = _parseTime(json['startTime'] as String);
    final end = _parseTime(json['endTime'] as String);

    return ClassSchedule(
      id: json['id'] as String,
      classId: json['classId'] as String,
      subjectName: json['className'] as String,
      teacherName: json['teacherName'] as String,
      dayOfWeek: json['dayOfWeek'] as int,
      startHour: start.$1,
      startMinute: start.$2,
      endHour: end.$1,
      endMinute: end.$2,
      room: json['room'] as String?,
      isActive: json['isActive'] as bool,
    );
  }

  final String id;
  final String classId;
  final String subjectName;
  final String teacherName;
  final int dayOfWeek;
  final int startHour;
  final int startMinute;
  final int endHour;
  final int endMinute;
  final String? room;
  final bool isActive;

  String get startTime => _formatTime(startHour, startMinute);
  String get endTime => _formatTime(endHour, endMinute);

  static (int, int) _parseTime(String value) {
    final parts = value.split(':');

    if (parts.length < 2) {
      throw FormatException('Format waktu tidak valid: $value');
    }

    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);

    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      throw FormatException('Waktu tidak valid: $value');
    }

    return (hour, minute);
  }

  static String _formatTime(int hour, int minute) {
    return '${hour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')}';
  }
}

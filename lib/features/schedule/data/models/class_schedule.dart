class ClassSchedule {
  const ClassSchedule({
    required this.id,
    required this.subjectName,
    required this.teacherName,
    required this.dayOfWeek,
    required this.startHour,
    required this.startMinute,
    required this.endHour,
    required this.endMinute,
    required this.room,
  });

  final String id;
  final String subjectName;
  final String teacherName;
  final int dayOfWeek;
  final int startHour;
  final int startMinute;
  final int endHour;
  final int endMinute;
  final String room;

  String get startTime => _formatTime(startHour, startMinute);
  String get endTime => _formatTime(endHour, endMinute);

  static String _formatTime(int hour, int minute) {
    return '${hour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')}';
  }
}

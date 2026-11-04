class ClassRoom {
  const ClassRoom({
    required this.id,
    required this.name,
    required this.description,
    required this.teacherName,
    required this.memberCount,
    required this.joinCode,
  });

  factory ClassRoom.fromJson(Map<String, dynamic> json) => ClassRoom(
    id: json['id'] as String,
    name: json['name'] as String,
    description: json['description'] as String?,
    teacherName: json['teacherName'] as String,
    memberCount: json['memberCount'] as int,
    joinCode: json['joinCode'] as String?,
  );

  final String id;
  final String name;
  final String? description;
  final String teacherName;
  final int memberCount;

  /// Hanya ada untuk guru pengampu. Siswa tidak menerimanya dari server.
  final String? joinCode;
}

class ClassStudent {
  const ClassStudent({
    required this.id,
    required this.username,
    required this.displayName,
  });

  factory ClassStudent.fromJson(Map<String, dynamic> json) => ClassStudent(
    id: json['id'] as String,
    username: json['username'] as String,
    displayName: json['displayName'] as String,
  );

  final String id;
  final String username;
  final String displayName;
}

class ClassDetail {
  const ClassDetail({required this.classRoom, required this.students});

  factory ClassDetail.fromJson(Map<String, dynamic> json) {
    final raw = json['students'] as List<dynamic>?;
    return ClassDetail(
      classRoom: ClassRoom.fromJson(json['class'] as Map<String, dynamic>),
      students: raw
          ?.map((e) => ClassStudent.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final ClassRoom classRoom;

  /// Null untuk siswa (daftar siswa hanya untuk guru).
  final List<ClassStudent>? students;
}

class ClassAnnouncement {
  const ClassAnnouncement({
    required this.id,
    required this.classId,
    required this.authorId,
    required this.authorName,
    required this.isMine,
    required this.title,
    required this.body,
    required this.createdAt,
  });

  factory ClassAnnouncement.fromJson(Map<String, dynamic> json) {
    return ClassAnnouncement(
      id: json['id'] as String,
      classId: json['classId'] as String,
      authorId: json['authorId'] as String,
      authorName: json['authorName'] as String,
      isMine: json['isMine'] as bool,
      title: json['title'] as String,
      body: json['body'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  final String id;
  final String classId;
  final String authorId;
  final String authorName;
  final bool isMine;
  final String title;
  final String body;
  final DateTime createdAt;
}

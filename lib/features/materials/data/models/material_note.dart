class MaterialNote {
  const MaterialNote({
    required this.id,
    required this.title,
    required this.subject,
    required this.content,
    required this.isPinned,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String subject;
  final String content;
  final bool isPinned;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory MaterialNote.fromJson(Map<String, dynamic> json) {
    return MaterialNote(
      id: json['id'] as String,
      title: json['title'] as String,
      subject: json['subject'] as String,
      content: json['content'] as String,
      isPinned: json['isPinned'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
      updatedAt: DateTime.parse(json['updatedAt'] as String).toLocal(),
    );
  }
}

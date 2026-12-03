class ClassMaterial {
  const ClassMaterial({
    required this.id,
    required this.classId,
    required this.authorId,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.attachments,
    this.progress,
  });

  factory ClassMaterial.fromJson(Map<String, dynamic> json) {
    final rawAttachments = json['attachments'] as List<dynamic>? ?? [];
    final rawProgress = json['progress'];

    return ClassMaterial(
      id: json['id'] as String,
      classId: json['classId'] as String,
      authorId: json['authorId'] as String,
      title: json['title'] as String,
      body: json['body'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      attachments: rawAttachments
          .map(
            (item) => MaterialAttachment.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      progress: rawProgress is Map<String, dynamic>
          ? MaterialProgress.fromJson(rawProgress)
          : null,
    );
  }

  final String id;
  final String classId;
  final String authorId;
  final String title;
  final String? body;
  final DateTime createdAt;
  final List<MaterialAttachment> attachments;
  final MaterialProgress? progress;

  String get progressStatus => progress?.status ?? 'not_started';
}

class MaterialProgress {
  const MaterialProgress({
    required this.status,
    required this.startedAt,
    required this.completedAt,
  });

  factory MaterialProgress.fromJson(Map<String, dynamic> json) {
    return MaterialProgress(
      status: json['status'] as String,
      startedAt: DateTime.parse(json['startedAt'] as String),
      completedAt: json['completedAt'] == null
          ? null
          : DateTime.parse(json['completedAt'] as String),
    );
  }

  final String status;
  final DateTime startedAt;
  final DateTime? completedAt;

  bool get isNotStarted => status == 'not_started';
  bool get isInProgress => status == 'in_progress';
  bool get isCompleted => status == 'completed';
}

class MaterialAttachment {
  const MaterialAttachment({
    required this.id,
    required this.kind,
    required this.name,
    required this.url,
    required this.mimeType,
    required this.sizeBytes,
    required this.createdAt,
  });

  factory MaterialAttachment.fromJson(Map<String, dynamic> json) {
    final rawSize = json['sizeBytes'];

    return MaterialAttachment(
      id: json['id'] as String,
      kind: json['kind'] as String,
      name: json['name'] as String,
      url: json['url'] as String?,
      mimeType: json['mimeType'] as String?,
      sizeBytes: rawSize is num ? rawSize.toInt() : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  final String id;

  /// Nilai: file atau link.
  final String kind;

  final String name;
  final String? url;
  final String? mimeType;
  final int? sizeBytes;
  final DateTime createdAt;

  bool get isFile => kind == 'file';
  bool get isLink => kind == 'link';
}

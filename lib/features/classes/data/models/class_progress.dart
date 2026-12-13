class ClassProgressSummary {
  const ClassProgressSummary({
    required this.studentCount,
    required this.materialCount,
    required this.notStarted,
    required this.inProgress,
    required this.completed,
    required this.completionPercentage,
  });

  factory ClassProgressSummary.fromJson(Map<String, dynamic> json) {
    return ClassProgressSummary(
      studentCount: (json['studentCount'] as num?)?.toInt() ?? 0,
      materialCount: (json['materialCount'] as num?)?.toInt() ?? 0,
      notStarted: (json['notStarted'] as num?)?.toInt() ?? 0,
      inProgress: (json['inProgress'] as num?)?.toInt() ?? 0,
      completed: (json['completed'] as num?)?.toInt() ?? 0,
      completionPercentage:
          (json['completionPercentage'] as num?)?.toDouble() ?? 0,
    );
  }

  final int studentCount;
  final int materialCount;
  final int notStarted;
  final int inProgress;
  final int completed;
  final double completionPercentage;
}

class ClassStudentProgress {
  const ClassStudentProgress({
    required this.studentId,
    required this.username,
    required this.displayName,
    required this.totalMaterials,
    required this.notStarted,
    required this.inProgress,
    required this.completed,
    required this.completionPercentage,
  });

  factory ClassStudentProgress.fromJson(Map<String, dynamic> json) {
    return ClassStudentProgress(
      studentId: json['studentId'] as String,
      username: json['username'] as String,
      displayName: json['displayName'] as String,
      totalMaterials: (json['totalMaterials'] as num?)?.toInt() ?? 0,
      notStarted: (json['notStarted'] as num?)?.toInt() ?? 0,
      inProgress: (json['inProgress'] as num?)?.toInt() ?? 0,
      completed: (json['completed'] as num?)?.toInt() ?? 0,
      completionPercentage:
          (json['completionPercentage'] as num?)?.toDouble() ?? 0,
    );
  }

  final String studentId;
  final String username;
  final String displayName;
  final int totalMaterials;
  final int notStarted;
  final int inProgress;
  final int completed;
  final double completionPercentage;
}

class ClassProgress {
  const ClassProgress({required this.summary, required this.students});

  factory ClassProgress.fromJson(Map<String, dynamic> json) {
    return ClassProgress(
      summary: ClassProgressSummary.fromJson(
        json['summary'] as Map<String, dynamic>,
      ),
      students: (json['students'] as List<dynamic>? ?? [])
          .map(
            (item) =>
                ClassStudentProgress.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  final ClassProgressSummary summary;
  final List<ClassStudentProgress> students;
}

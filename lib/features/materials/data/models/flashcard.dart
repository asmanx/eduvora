class Flashcard {
  const Flashcard({
    required this.id,
    required this.question,
    required this.answer,
    required this.subject,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String question;
  final String answer;
  final String subject;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory Flashcard.fromJson(Map<String, dynamic> json) {
    return Flashcard(
      id: json['id'] as String,
      question: json['question'] as String,
      answer: json['answer'] as String,
      subject: json['subject'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
      updatedAt: DateTime.parse(json['updatedAt'] as String).toLocal(),
    );
  }
}

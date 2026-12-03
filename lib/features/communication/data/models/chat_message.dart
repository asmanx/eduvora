class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderName,
    required this.text,
    required this.time,
    required this.isMine,
  });

  final String id;
  final String senderName;
  final String text;
  final String time;
  final bool isMine;
}

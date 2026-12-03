import 'chat_message.dart';

class ChatConversation {
  ChatConversation({
    required this.id,
    required this.contactName,
    required this.contactRole,
    required this.subject,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.unreadCount,
    required this.messages,
  });

  final String id;
  final String contactName;
  final String contactRole;
  final String subject;
  String lastMessage;
  String lastMessageTime;
  int unreadCount;
  final List<ChatMessage> messages;
}

import '../../../auth/data/models/auth_session.dart';
import '../../../auth/data/models/user_role.dart';
import '../models/chat_conversation.dart';
import '../models/chat_message.dart';

/// Sumber percakapan simulasi lokal untuk pengembangan UI.
class CommunicationDemoRepository {
  const CommunicationDemoRepository();

  List<ChatConversation> getConversations(AuthSession session) {
    final isStudent = session.role == UserRole.student;

    if (isStudent) {
      return [
        ChatConversation(
          id: 'conversation-1',
          contactName: 'Bu Rina',
          contactRole: 'Guru Matematika',
          subject: 'Konsultasi Matematika',
          lastMessage: 'Silakan pelajari contoh yang Ibu kirim.',
          lastMessageTime: '09.30',
          unreadCount: 2,
          messages: [
            ChatMessage(
              id: 'message-1',
              senderName: 'Bu Rina',
              text: 'Halo! Ada bagian materi yang ingin ditanyakan?',
              time: '09.15',
              isMine: false,
            ),
            ChatMessage(
              id: 'message-2',
              senderName: session.displayName,
              text: 'Saya masih bingung dengan persamaan kuadrat.',
              time: '09.22',
              isMine: true,
            ),
            ChatMessage(
              id: 'message-3',
              senderName: 'Bu Rina',
              text: 'Silakan pelajari contoh yang Ibu kirim.',
              time: '09.30',
              isMine: false,
            ),
          ],
        ),
        ChatConversation(
          id: 'conversation-2',
          contactName: 'Pak Andi',
          contactRole: 'Guru Pemrograman Web',
          subject: 'Tugas Pemrograman Web',
          lastMessage: 'Baik, terima kasih Pak.',
          lastMessageTime: 'Kemarin',
          unreadCount: 0,
          messages: [
            ChatMessage(
              id: 'message-4',
              senderName: 'Pak Andi',
              text: 'Bagaimana perkembangan tugas websitemu?',
              time: 'Kemarin',
              isMine: false,
            ),
            ChatMessage(
              id: 'message-5',
              senderName: session.displayName,
              text: 'Baik, terima kasih Pak.',
              time: 'Kemarin',
              isMine: true,
            ),
          ],
        ),
        ChatConversation(
          id: 'conversation-3',
          contactName: 'Bu Sari',
          contactRole: 'Guru Bahasa Indonesia',
          subject: 'Konsultasi Materi',
          lastMessage: 'Jangan lupa membaca materi tambahan.',
          lastMessageTime: 'Senin',
          unreadCount: 0,
          messages: [
            ChatMessage(
              id: 'message-6',
              senderName: 'Bu Sari',
              text: 'Jangan lupa membaca materi tambahan.',
              time: 'Senin',
              isMine: false,
            ),
          ],
        ),
      ];
    }

    return [
      ChatConversation(
        id: 'conversation-1',
        contactName: 'Alya Putri',
        contactRole: 'Siswa',
        subject: 'Konsultasi Matematika',
        lastMessage: 'Baik Bu, saya akan mencoba lagi.',
        lastMessageTime: '09.30',
        unreadCount: 1,
        messages: [
          ChatMessage(
            id: 'message-1',
            senderName: 'Alya Putri',
            text: 'Bu, saya masih bingung dengan persamaan kuadrat.',
            time: '09.15',
            isMine: false,
          ),
          ChatMessage(
            id: 'message-2',
            senderName: session.displayName,
            text: 'Coba perhatikan contoh pada materi minggu ini.',
            time: '09.22',
            isMine: true,
          ),
          ChatMessage(
            id: 'message-3',
            senderName: 'Alya Putri',
            text: 'Baik Bu, saya akan mencoba lagi.',
            time: '09.30',
            isMine: false,
          ),
        ],
      ),
      ChatConversation(
        id: 'conversation-2',
        contactName: 'Rizky Pratama',
        contactRole: 'Siswa',
        subject: 'Tugas Matematika',
        lastMessage: 'Apakah tugas dikumpulkan hari Jumat?',
        lastMessageTime: 'Kemarin',
        unreadCount: 0,
        messages: [
          ChatMessage(
            id: 'message-4',
            senderName: 'Rizky Pratama',
            text: 'Apakah tugas dikumpulkan hari Jumat?',
            time: 'Kemarin',
            isMine: false,
          ),
        ],
      ),
      ChatConversation(
        id: 'conversation-3',
        contactName: 'Nadia Safitri',
        contactRole: 'Siswa',
        subject: 'Pertanyaan Materi',
        lastMessage: 'Terima kasih atas penjelasannya.',
        lastMessageTime: 'Senin',
        unreadCount: 0,
        messages: [
          ChatMessage(
            id: 'message-5',
            senderName: 'Nadia Safitri',
            text: 'Terima kasih atas penjelasannya.',
            time: 'Senin',
            isMine: false,
          ),
        ],
      ),
    ];
  }
}

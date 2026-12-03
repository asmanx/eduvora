import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../auth/data/models/auth_session.dart';
import '../../data/models/chat_conversation.dart';
import 'chat_room_screen.dart';
import '../../data/repositories/communication_demo_repository.dart';

class CommunicationScreen extends StatefulWidget {
  const CommunicationScreen({
    super.key,
    required this.session,
    this.embedded = false,
  });

  final AuthSession session;
  final bool embedded;

  @override
  State<CommunicationScreen> createState() => _CommunicationScreenState();
}

class _CommunicationScreenState extends State<CommunicationScreen> {
  final TextEditingController _searchController = TextEditingController();
  final CommunicationDemoRepository _repository =
      const CommunicationDemoRepository();

  late final List<ChatConversation> _conversations;

  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _conversations = _repository.getConversations(widget.session);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.trim().toLowerCase();
    });
  }

  List<ChatConversation> get _filteredConversations {
    if (_searchQuery.isEmpty) return _conversations;

    return _conversations.where((conversation) {
      final searchableText = [
        conversation.contactName,
        conversation.contactRole,
        conversation.subject,
        conversation.lastMessage,
      ].join(' ').toLowerCase();

      return searchableText.contains(_searchQuery);
    }).toList();
  }

  Future<void> _openConversation(ChatConversation conversation) async {
    setState(() {
      conversation.unreadCount = 0;
    });

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChatRoomScreen(
          conversation: conversation,
          currentUserName: widget.session.displayName,
        ),
      ),
    );

    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final conversations = _filteredConversations;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: widget.embedded
          ? null
          : AppBar(
              backgroundColor: AppColors.bg,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0,
              foregroundColor: AppColors.textPrimary,
              title: Text('Pesan', style: heading(20)),
            ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
              children: [
                Row(
                  children: [
                    Expanded(child: Text('Percakapan', style: heading(18))),
                    Text(
                      '${conversations.length} kontak',
                      style: body(
                        11,
                        color: AppColors.textSecondary,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Cari nama, mata pelajaran, atau pesan...',
                    hintStyle: body(12, color: AppColors.textSecondary),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.textSecondary,
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            tooltip: 'Hapus pencarian',
                            onPressed: _searchController.clear,
                            icon: const Icon(Icons.close_rounded),
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                if (conversations.isEmpty)
                  const _EmptyConversation()
                else
                  ...conversations.map(
                    (conversation) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ConversationTile(
                        conversation: conversation,
                        onTap: () => _openConversation(conversation),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                const _DemoInformation(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({required this.conversation, required this.onTap});

  final ChatConversation conversation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasUnread = conversation.unreadCount > 0;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            color: hasUnread
                ? AppColors.primary.withValues(alpha: 0.045)
                : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: hasUnread
                  ? AppColors.primary.withValues(alpha: 0.18)
                  : AppColors.border,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: AppColors.primarySoft,
                  child: Text(
                    _initials(conversation.contactName),
                    style: body(
                      13,
                      color: AppColors.primary,
                      weight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              conversation.contactName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: body(
                                13,
                                color: AppColors.textPrimary,
                                weight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            conversation.lastMessageTime,
                            style: body(10, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${conversation.contactRole} Ã¢â‚¬Â¢ ${conversation.subject}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: body(
                          10.5,
                          color: AppColors.primary,
                          weight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              conversation.lastMessage,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: body(
                                11,
                                color: AppColors.textSecondary,
                                weight: hasUnread
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                          if (hasUnread) ...[
                            const SizedBox(width: 8),
                            Container(
                              constraints: const BoxConstraints(
                                minWidth: 21,
                                minHeight: 21,
                              ),
                              alignment: Alignment.center,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                              ),
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${conversation.unreadCount}',
                                style: body(
                                  10,
                                  color: Colors.white,
                                  weight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));

    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

class _EmptyConversation extends StatelessWidget {
  const _EmptyConversation();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(
            Icons.chat_bubble_outline_rounded,
            size: 42,
            color: AppColors.textSecondary.withValues(alpha: 0.6),
          ),
          const SizedBox(height: 12),
          Text('Percakapan tidak ditemukan', style: heading(15)),
          const SizedBox(height: 5),
          Text(
            'Coba gunakan kata kunci pencarian yang berbeda.',
            textAlign: TextAlign.center,
            style: body(12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _DemoInformation extends StatelessWidget {
  const _DemoInformation();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.primary,
            size: 19,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Percakapan saat ini menggunakan data simulasi lokal. '
              'Pengiriman pesan antar pengguna akan diintegrasikan '
              'melalui backend pada tahap berikutnya.',
              style: body(11, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

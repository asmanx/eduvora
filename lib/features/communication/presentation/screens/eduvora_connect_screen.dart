import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/data/models/auth_session.dart';
import '../../../collaboration/presentation/screens/collaboration_screen.dart';
import 'communication_screen.dart';

class EduvoraConnectScreen extends StatelessWidget {
  const EduvoraConnectScreen({
    super.key,
    required this.session,
  });

  final AuthSession session;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.bg,
          foregroundColor: AppColors.textPrimary,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          title: const Text(
            'Eduvora Connect',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          bottom: const TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.primary,
            indicatorWeight: 3,
            tabs: [
              Tab(
                icon: Icon(Icons.chat_bubble_outline_rounded),
                text: 'Pesan',
              ),
              Tab(
                icon: Icon(Icons.groups_outlined),
                text: 'Grup',
              ),
              Tab(
                icon: Icon(Icons.forum_outlined),
                text: 'Diskusi',
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            CommunicationScreen(
              session: session,
              embedded: true,
            ),
            const CollaborationScreen(
              embedded: true,
            ),
            const _DiscussionPlaceholder(),
          ],
        ),
      ),
    );
  }
}

class _DiscussionPlaceholder extends StatelessWidget {
  const _DiscussionPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.forum_outlined,
                size: 64,
                color: AppColors.primary.withValues(alpha: 0.7),
              ),
              const SizedBox(height: 18),
              const Text(
                'Ruang Diskusi',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tempat bertanya, berbagi pengetahuan, '
                'dan berdiskusi bersama guru serta siswa.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              const Chip(
                label: Text('Segera dikembangkan'),
                avatar: Icon(Icons.construction_outlined, size: 17),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

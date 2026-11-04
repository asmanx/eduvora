import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/data/models/auth_session.dart';
import '../../../classes/presentation/widgets/classes_summary_card.dart';
import '../widgets/dashboard_shell.dart';
import '../widgets/summary_card.dart';

class StudentDashboard extends StatelessWidget {
  const StudentDashboard({super.key, required this.session});

  final AuthSession session;

  @override
  Widget build(BuildContext context) {
    return DashboardShell(
      session: session,
      tagline: 'Siap belajar hari ini?',
      cards: const [
        ClassesSummaryCard(isTeacher: false),
        SummaryCard(
          icon: Icons.assignment_rounded,
          title: 'Tugas Mendatang',
          description: 'Pantau tugas dan tenggat waktunya.',
          color: AppColors.accent,
        ),
        SummaryCard(
          icon: Icons.trending_up_rounded,
          title: 'Progres Belajar',
          description: 'Lihat perkembangan belajarmu.',
          color: AppColors.highlight,
        ),
      ],
    );
  }
}

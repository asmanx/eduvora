import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/data/models/auth_session.dart';
import '../../../classes/presentation/widgets/classes_summary_card.dart';
import '../widgets/dashboard_shell.dart';
import '../widgets/summary_card.dart';

class TeacherDashboard extends StatelessWidget {
  const TeacherDashboard({super.key, required this.session});

  final AuthSession session;

  @override
  Widget build(BuildContext context) {
    return DashboardShell(
      session: session,
      tagline: 'Kelola kelas dan pantau perkembangan siswamu.',
      cards: const [
        ClassesSummaryCard(isTeacher: true),
        SummaryCard(
          icon: Icons.menu_book_rounded,
          title: 'Materi',
          description: 'Susun dan bagikan materi pembelajaran.',
          color: AppColors.highlight,
        ),
        SummaryCard(
          icon: Icons.rate_review_rounded,
          title: 'Perlu Dinilai',
          description: 'Tugas siswa yang menunggu penilaianmu.',
          color: AppColors.accent,
        ),
      ],
    );
  }
}

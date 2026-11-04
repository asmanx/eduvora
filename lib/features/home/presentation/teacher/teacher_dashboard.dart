import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/data/models/auth_session.dart';
import '../widgets/dashboard_shell.dart';

class TeacherDashboard extends StatelessWidget {
  const TeacherDashboard({super.key, required this.session});

  final AuthSession session;

  @override
  Widget build(BuildContext context) {
    return DashboardShell(
      session: session,
      tagline: 'Kelola kelas dan pantau perkembangan siswamu.',
      items: const [
        DashboardItem(
          icon: Icons.class_rounded,
          title: 'Kelas Saya',
          description: 'Kelas yang kamu ampu akan tampil di sini.',
          color: AppColors.primary,
        ),
        DashboardItem(
          icon: Icons.menu_book_rounded,
          title: 'Materi',
          description: 'Susun dan bagikan materi pembelajaran.',
          color: AppColors.highlight,
        ),
        DashboardItem(
          icon: Icons.rate_review_rounded,
          title: 'Perlu Dinilai',
          description: 'Tugas siswa yang menunggu penilaianmu.',
          color: AppColors.accent,
        ),
      ],
    );
  }
}

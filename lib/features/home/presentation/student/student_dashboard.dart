import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/data/models/auth_session.dart';
import '../widgets/dashboard_shell.dart';

class StudentDashboard extends StatelessWidget {
  const StudentDashboard({super.key, required this.session});

  final AuthSession session;

  @override
  Widget build(BuildContext context) {
    return DashboardShell(
      session: session,
      tagline: 'Siap belajar hari ini?',
      items: const [
        DashboardItem(
          icon: Icons.class_rounded,
          title: 'Kelas Saya',
          description: 'Kelas yang kamu ikuti akan tampil di sini.',
          color: AppColors.primary,
        ),
        DashboardItem(
          icon: Icons.assignment_rounded,
          title: 'Tugas Mendatang',
          description: 'Pantau tugas dan tenggat waktunya.',
          color: AppColors.accent,
        ),
        DashboardItem(
          icon: Icons.trending_up_rounded,
          title: 'Progres Belajar',
          description: 'Lihat perkembangan belajarmu.',
          color: AppColors.highlight,
        ),
      ],
    );
  }
}

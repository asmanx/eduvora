import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/data/models/user_role.dart';
import '../../../auth/presentation/auth_scope.dart';
import '../student/student_dashboard.dart';
import '../teacher/teacher_dashboard.dart';

/// Memilih dashboard berdasarkan peran yang dikirim server.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = AuthScope.of(context).session;

    // Router hanya membuka Home saat login, jadi ini hanya jeda singkat
    // ketika sesi sedang dibersihkan saat keluar.
    if (session == null) {
      return const Scaffold(backgroundColor: AppColors.bg);
    }

    return switch (session.role) {
      UserRole.student => StudentDashboard(session: session),
      UserRole.teacher => TeacherDashboard(session: session),
    };
  }
}

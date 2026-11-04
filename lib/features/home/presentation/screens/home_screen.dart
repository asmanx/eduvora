import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/secondary_button.dart';
import '../../../auth/presentation/auth_scope.dart';

/// Placeholder sementara sampai dashboard siswa/guru dibuat.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = AuthScope.of(context).session;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Beranda Eduvora', style: heading(26)),
                const SizedBox(height: 6),
                Text(
                  'Dashboard segera hadir.',
                  style: body(14.5, color: AppColors.textSecondary),
                ),
                if (session != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Halo, ${session.displayName} (${session.role.label})',
                    style: body(15, weight: FontWeight.w800),
                  ),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  width: 200,
                  child: SecondaryButton(
                    label: 'Keluar',
                    onPressed: () => AuthScope.read(context).signOut(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
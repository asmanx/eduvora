import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_logo.dart';
import '../auth_controller.dart';
import '../auth_scope.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final hasFailed = auth.status == AuthStatus.restoreFailed;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppLogo(size: 32),
              const SizedBox(height: 24),
              if (!hasFailed) ...[
                const CircularProgressIndicator(color: AppColors.primary),
              ] else ...[
                const Icon(
                  Icons.cloud_off_rounded,
                  size: 42,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  'Belum dapat memeriksa sesi',
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Periksa koneksi internet kamu, lalu coba lagi. '
                  'Sesi login yang tersimpan tidak dihapus.',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: auth.restore,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Coba Lagi'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

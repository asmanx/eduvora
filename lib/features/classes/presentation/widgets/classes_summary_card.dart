import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/app_card.dart';
import '../classes_controller.dart';
import '../classes_scope.dart';

/// Kartu "Kelas Saya" di dashboard, berisi data nyata dari server.
class ClassesSummaryCard extends StatelessWidget {
  const ClassesSummaryCard({super.key, required this.isTeacher});

  final bool isTeacher;

  @override
  Widget build(BuildContext context) {
    final controller = ClassesScope.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.class_rounded,
              color: AppColors.primary,
              size: 26,
            ),
          ),
          const SizedBox(height: 14),
          Text('Kelas Saya', style: heading(18)),
          const SizedBox(height: 4),
          _content(controller),
          const SizedBox(height: 8),
          TextButton(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 36),
              alignment: Alignment.centerLeft,
            ),
            onPressed: () => context.push(RouteNames.classes),
            child: Text(
              'Lihat semua kelas',
              style: body(
                13.5,
                color: AppColors.primary,
                weight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(ClassesController controller) {
    final muted = body(13.5, color: AppColors.textSecondary);

    if (controller.status == LoadStatus.error) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(controller.error ?? 'Gagal memuat kelas.', style: muted),
          TextButton(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 32),
            ),
            onPressed: controller.load,
            child: Text(
              'Coba lagi',
              style: body(
                13.5,
                color: AppColors.primary,
                weight: FontWeight.w800,
              ),
            ),
          ),
        ],
      );
    }

    if (controller.status != LoadStatus.loaded) {
      return const Padding(
        padding: EdgeInsets.only(top: 6),
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: AppColors.primary,
          ),
        ),
      );
    }

    final classes = controller.classes;
    if (classes.isEmpty) {
      return Text(
        isTeacher
            ? 'Belum ada kelas. Buat kelas pertamamu.'
            : 'Belum ada kelas. Gabung dengan kode dari gurumu.',
        style: muted,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${classes.length} kelas ${isTeacher ? 'diampu' : 'diikuti'}',
          style: body(14, weight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        for (final item in classes.take(3))
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Text(
              '\u2022 ${item.name}',
              style: muted,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        if (classes.length > 3)
          Text('dan ${classes.length - 3} lainnya', style: muted),
      ],
    );
  }
}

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
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: const Icon(
                  Icons.class_rounded,
                  color: AppColors.primary,
                  size: 27,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'KELAS',
                  style: body(
                    10,
                    color: AppColors.primary,
                    weight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Kelas Saya', style: heading(18)),
          const SizedBox(height: 8),
          _content(controller),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              onPressed: () => context.push(RouteNames.classes),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Lihat semua kelas',
                    style: body(
                      13,
                      color: AppColors.primary,
                      weight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 7),
                  const Icon(Icons.arrow_forward_rounded, size: 16),
                ],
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
              alignment: Alignment.centerLeft,
            ),
            onPressed: controller.load,
            child: Text(
              'Coba lagi',
              style: body(
                13,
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
        padding: EdgeInsets.only(top: 8, bottom: 8),
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: AppColors.primary,
          ),
        ),
      );
    }

    final classes = controller.classes;

    if (classes.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline_rounded,
              size: 19,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                isTeacher ? 'Belum ada kelas. Buat kelas pertamamu.' : 'Belum ada kelas. Gunakan kode kelas dari guru untuk bergabung.',
                style: muted,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${classes.length} kelas ${isTeacher ? 'yang kamu ampu' : 'yang kamu ikuti'}',
          style: body(14, weight: FontWeight.w900),
        ),
        const SizedBox(height: 12),
        for (final item in classes.take(3))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item.name,
                    style: body(
                      13.5,
                      color: AppColors.textPrimary,
                      weight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        if (classes.length > 3)
          Text(
            'dan ${classes.length - 3} kelas lainnya',
            style: body(
              12,
              color: AppColors.textSecondary,
              weight: FontWeight.w700,
            ),
          ),
      ],
    );
  }
}

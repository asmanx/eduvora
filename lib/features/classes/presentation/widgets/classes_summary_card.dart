import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/app_card.dart';
import '../classes_controller.dart';
import '../classes_scope.dart';

class ClassesSummaryCard extends StatelessWidget {
  const ClassesSummaryCard({super.key, required this.isTeacher});

  final bool isTeacher;

  @override
  Widget build(BuildContext context) {
    final controller = ClassesScope.of(context);

    final count = controller.status == LoadStatus.loaded
        ? '${controller.classes.length}'
        : '—';

    return AppCard(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push(RouteNames.classes),
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'RUANG PEMBELAJARAN',
                            style: body(
                              10,
                              color: AppColors.primary,
                              weight: FontWeight.w800,
                            ).copyWith(letterSpacing: 1.1),
                          ),
                          const SizedBox(height: 6),
                          Text('Kelas Saya', style: heading(21)),
                          const SizedBox(height: 4),
                          Text(
                            isTeacher
                                ? 'Temukan semua kelas yang kamu ampu.'
                                : 'Temukan semua ruang belajarmu.',
                            style: body(12, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.09),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.menu_book_rounded,
                        color: AppColors.primary,
                        size: 27,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.055),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Text(
                        count,
                        style: heading(23).copyWith(color: AppColors.primary),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Kelas terdaftar',
                              style: body(12, weight: FontWeight.w800),
                            ),
                            Text(
                              isTeacher
                                  ? 'Kelas yang kamu kelola'
                                  : 'Ruang belajar yang kamu ikuti',
                              style: body(10, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Lihat kelas',
                            style: body(
                              11,
                              color: AppColors.primary,
                              weight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 3),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            color: AppColors.primary,
                            size: 16,
                          ),
                        ],
                      ),
                    ],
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

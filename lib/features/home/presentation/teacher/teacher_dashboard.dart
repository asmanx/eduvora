import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../auth/data/models/auth_session.dart';
import '../widgets/dashboard_shell.dart';

class TeacherDashboard extends StatelessWidget {
  const TeacherDashboard({super.key, required this.session});

  final AuthSession session;

  @override
  Widget build(BuildContext context) {
    return DashboardShell(
      session: session,
      tagline: 'Kelola kelas dan pantau aktivitas pembelajaran.',
      topContent: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PreviewNotice(),
          SizedBox(height: 28),
          _StatisticsSection(),
          SizedBox(height: 32),
          _ClassesSection(),
        ],
      ),
      cards: const [],
    );
  }
}

class _PreviewNotice extends StatelessWidget {
  const _PreviewNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.055),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.visibility_outlined,
            color: AppColors.primary,
            size: 19,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Pratinjau desain — statistik dan daftar kelas menggunakan data contoh.',
              style: body(
                11,
                color: AppColors.textSecondary,
                weight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatisticsSection extends StatelessWidget {
  const _StatisticsSection();

  static const _items = [
    _StatisticData(
      title: 'Total Kelas',
      value: '06',
      description: 'Kelas yang Anda ampu',
      icon: Icons.menu_book_rounded,
      color: AppColors.primary,
    ),
    _StatisticData(
      title: 'Total Siswa',
      value: '128',
      description: 'Siswa dari seluruh kelas',
      icon: Icons.groups_rounded,
      color: Color(0xFF2196A6),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Ringkasan', style: heading(19, color: AppColors.textPrimary)),
        const SizedBox(height: 15),
        LayoutBuilder(
          builder: (context, constraints) {
            const spacing = 14.0;
            final columns = constraints.maxWidth >= 520 ? 2 : 1;
            final cardWidth =
                (constraints.maxWidth - spacing * (columns - 1)) / columns;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final item in _items)
                  SizedBox(
                    width: cardWidth,
                    child: _StatisticCard(data: item),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _StatisticData {
  const _StatisticData({
    required this.title,
    required this.value,
    required this.description,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final String description;
  final IconData icon;
  final Color color;
}

class _StatisticCard extends StatelessWidget {
  const _StatisticCard({required this.data});

  final _StatisticData data;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: data.color.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(data.icon, color: data.color, size: 25),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  style: body(
                    12,
                    color: AppColors.textSecondary,
                    weight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  data.value,
                  style: heading(27, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  data.description,
                  style: body(10, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ClassesSection extends StatelessWidget {
  const _ClassesSection();

  static const _classes = [
    _ClassData(
      name: 'Pemrograman Web',
      code: 'IF-301',
      students: 28,
      materials: 12,
      icon: Icons.code_rounded,
      color: AppColors.primary,
    ),
    _ClassData(
      name: 'Basis Data',
      code: 'IF-302',
      students: 24,
      materials: 8,
      icon: Icons.storage_rounded,
      color: Color(0xFF2196A6),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kelas yang Diampu',
                    style: heading(19, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Daftar ruang pembelajaran yang Anda kelola.',
                    style: body(12, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => context.push(RouteNames.classes),
              child: const Text('Lihat semua'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            const spacing = 14.0;
            final columns = constraints.maxWidth >= 760 ? 2 : 1;
            final cardWidth =
                (constraints.maxWidth - spacing * (columns - 1)) / columns;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final item in _classes)
                  SizedBox(
                    width: cardWidth,
                    child: _ClassPreviewCard(data: item),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ClassData {
  const _ClassData({
    required this.name,
    required this.code,
    required this.students,
    required this.materials,
    required this.icon,
    required this.color,
  });

  final String name;
  final String code;
  final int students;
  final int materials;
  final IconData icon;
  final Color color;
}

class _ClassPreviewCard extends StatelessWidget {
  const _ClassPreviewCard({required this.data});

  final _ClassData data;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => context.push(RouteNames.classes),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: data.color.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(data.icon, color: data.color, size: 24),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'DATA DEMO',
                      style: body(
                        9,
                        color: AppColors.primary,
                        weight: FontWeight.w800,
                      ).copyWith(letterSpacing: 0.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 17),
              Text(
                data.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: body(
                  15,
                  color: AppColors.textPrimary,
                  weight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                data.code,
                style: body(
                  12,
                  color: AppColors.textSecondary,
                  weight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 17),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(
                    Icons.people_outline_rounded,
                    size: 17,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${data.students} siswa',
                    style: body(11, color: AppColors.textSecondary),
                  ),
                  const SizedBox(width: 18),
                  const Icon(
                    Icons.menu_book_outlined,
                    size: 17,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${data.materials} materi',
                    style: body(11, color: AppColors.textSecondary),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

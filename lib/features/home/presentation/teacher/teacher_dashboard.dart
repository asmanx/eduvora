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
          _TeacherQuickActions(),
          SizedBox(height: 26),
          _PreviewNotice(),
          SizedBox(height: 26),
          _StatisticsSection(),
          SizedBox(height: 30),
          _ClassesSection(),
        ],
      ),
      cards: const [],
    );
  }
}

class _TeacherQuickActions extends StatelessWidget {
  const _TeacherQuickActions();

  static const _actions = [
    _ActionData(
      title: 'Kelola Kelas',
      icon: Icons.menu_book_rounded,
      color: AppColors.primary,
      route: RouteNames.classes,
    ),
    _ActionData(
      title: 'Buat Kelas',
      icon: Icons.add_circle_rounded,
      color: Color(0xFFF4B740),
      route: RouteNames.classCreate,
    ),
    _ActionData(
      title: 'Statistik',
      icon: Icons.analytics_rounded,
      color: Color(0xFF4ECDC4),
      route: RouteNames.teacherStatistics,
    ),
    _ActionData(
      title: 'Jadwal',
      icon: Icons.calendar_month_rounded,
      color: Color(0xFFE57373),
      route: RouteNames.schedule,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tileHeight = constraints.maxWidth < 340
              ? 100.0
              : constraints.maxWidth < 600
              ? 104.0
              : constraints.maxWidth < 900
              ? 110.0
              : 116.0;

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _actions.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 4,
              mainAxisSpacing: 10,
              mainAxisExtent: tileHeight,
            ),
            itemBuilder: (context, index) {
              final action = _actions[index];

              return _QuickActionButton(
                action: action,
                onTap: () => context.push(action.route),
              );
            },
          );
        },
      ),
    );
  }
}

class _ActionData {
  const _ActionData({
    required this.title,
    required this.icon,
    required this.color,
    required this.route,
  });

  final String title;
  final IconData icon;
  final Color color;
  final String route;
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({required this.action, required this.onTap});

  final _ActionData action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: action.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(action.icon, color: action.color, size: 24),
              ),
              const SizedBox(height: 9),
              Text(
                action.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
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
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: data.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(17),
            ),
            child: Icon(data.icon, color: data.color, size: 27),
          ),
          const SizedBox(width: 15),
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
                Text(data.value, style: heading(28, color: data.color)),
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
                      color: data.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(15),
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
                      color: data.color.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'DATA DEMO',
                      style: body(
                        9,
                        color: data.color,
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
                  Icon(
                    Icons.people_outline_rounded,
                    size: 17,
                    color: data.color,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${data.students} siswa',
                    style: body(11, color: AppColors.textSecondary),
                  ),
                  const SizedBox(width: 18),
                  Icon(Icons.menu_book_outlined, size: 17, color: data.color),
                  const SizedBox(width: 6),
                  Text(
                    '${data.materials} materi',
                    style: body(11, color: AppColors.textSecondary),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: data.color,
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

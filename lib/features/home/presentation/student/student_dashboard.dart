import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/data/models/auth_session.dart';
import '../../../classes/presentation/widgets/classes_summary_card.dart';
import '../widgets/dashboard_shell.dart';

class StudentDashboard extends StatelessWidget {
  const StudentDashboard({super.key, required this.session});

  final AuthSession session;

  @override
  Widget build(BuildContext context) {
    return DashboardShell(
      session: session,
      tagline: 'Siap belajar hari ini?',
      topContent: const _StudentDashboardTools(),
      cards: const [ClassesSummaryCard(isTeacher: false)],
    );
  }
}

class _StudentDashboardTools extends StatelessWidget {
  const _StudentDashboardTools();

  @override
  Widget build(BuildContext context) {
    return const _StudentQuickActions();
  }
}

class _StudentQuickActions extends StatelessWidget {
  const _StudentQuickActions();

  @override
  Widget build(BuildContext context) {
    final actions = [
      _QuickActionData(
        icon: Icons.event_note_rounded,
        title: 'Personal Planner',
        color: AppColors.primary,
      ),
      _QuickActionData(
        icon: Icons.calendar_month_rounded,
        title: 'Aktivitas Pribadi',
        color: const Color(0xFFE57373),
      ),
      _QuickActionData(
        icon: Icons.groups_rounded,
        title: 'Kolaborasi',
        color: AppColors.highlight,
      ),
      _QuickActionData(
        icon: Icons.insights_rounded,
        title: 'Progres Belajar',
        color: const Color(0xFFF4B740),
      ),
      _QuickActionData(
        icon: Icons.calendar_month_rounded,
        title: 'Jadwal Pelajaran',
        color: AppColors.primary,
      ),
      _QuickActionData(
        icon: Icons.style_rounded,
        title: 'Flashcard',
        color: const Color(0xFFE57373),
      ),
      _QuickActionData(
        icon: Icons.menu_book_rounded,
        title: 'Catatan Materi',
        color: AppColors.highlight,
      ),
      _QuickActionData(
        icon: Icons.sticky_note_2_rounded,
        title: 'Sticky Note',
        color: const Color(0xFFF4B740),
      ),
    ];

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
            itemCount: actions.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 4,
              mainAxisSpacing: 10,
              mainAxisExtent: tileHeight,
            ),
            itemBuilder: (context, index) {
              final action = actions[index];

              return _QuickActionButton(
                action: action,
                onTap: () {
                  switch (action.title) {
                    case 'Personal Planner':
                      context.push(RouteNames.personalActivities);
                    case 'Aktivitas Pribadi':
                      context.push(RouteNames.planner);
                    case 'Kolaborasi':
                      context.push(RouteNames.collaboration);
                    case 'Progres Belajar':
                      context.push(RouteNames.progress);
                    case 'Jadwal Pelajaran':
                      context.push(RouteNames.schedule);
                    case 'Flashcard':
                      context.push(RouteNames.flashcards);
                    case 'Catatan Materi':
                      context.push(RouteNames.materialNotes);
                    case 'Sticky Note':
                      context.push(RouteNames.stickyNotes);
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _QuickActionData {
  const _QuickActionData({
    required this.icon,
    required this.title,
    required this.color,
  });

  final IconData icon;
  final String title;
  final Color color;
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({required this.action, required this.onTap});

  final _QuickActionData action;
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

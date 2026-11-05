import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/data/models/auth_session.dart';
import '../../../classes/presentation/widgets/classes_summary_card.dart';
import '../widgets/dashboard_shell.dart';
import '../widgets/summary_card.dart';

class StudentDashboard extends StatelessWidget {
  const StudentDashboard({super.key, required this.session});

  final AuthSession session;

  @override
  Widget build(BuildContext context) {
    return DashboardShell(
      session: session,
      tagline: 'Siap belajar hari ini?',
      topContent: const _StudentQuickActions(),
      cards: const [
        ClassesSummaryCard(isTeacher: false),
        SummaryCard(
          icon: Icons.assignment_rounded,
          title: 'Tugas Mendatang',
          description: 'Pantau tugas dan tenggat waktunya.',
          color: AppColors.accent,
        ),
        SummaryCard(
          icon: Icons.trending_up_rounded,
          title: 'Progres Belajar',
          description: 'Lihat perkembangan belajarmu.',
          color: AppColors.highlight,
        ),
      ],
    );
  }
}

class _StudentQuickActions extends StatelessWidget {
  const _StudentQuickActions();

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature sedang dipersiapkan.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final actions = [
      _QuickActionData(
        icon: Icons.route_rounded,
        title: 'Learning Journey',
        color: AppColors.primary,
      ),
      _QuickActionData(
        icon: Icons.calendar_month_rounded,
        title: 'Personal Planner',
        color: AppColors.accent,
      ),
      _QuickActionData(
        icon: Icons.groups_rounded,
        title: 'Kolaborasi',
        color: AppColors.highlight,
      ),
      _QuickActionData(
        icon: Icons.insights_rounded,
        title: 'Progres Belajar',
        color: const Color(0xFF8B70D6),
      ),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          for (final action in actions)
            Expanded(
              child: _QuickActionButton(
                action: action,
                onTap: () => _showComingSoon(context, action.title),
              ),
            ),
        ],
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

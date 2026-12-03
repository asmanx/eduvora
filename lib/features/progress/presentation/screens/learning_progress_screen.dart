import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../widgets/evaluation_summary_card.dart';
import '../widgets/learning_trend_chart.dart';
import '../widgets/evaluation_history_list.dart';
import '../widgets/learning_reflection_card.dart';
import '../widgets/learning_recommendation_card.dart';

class LearningProgressScreen extends StatelessWidget {
  const LearningProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.bg,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          foregroundColor: AppColors.textPrimary,
          title: Text('Progres Belajar', style: heading(20)),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Progres Belajar'),
              Tab(text: 'Evaluasi Belajar'),
            ],
          ),
        ),
        body: TabBarView(
          children: [_buildProgressTab(), _buildEvaluationTab()],
        ),
      ),
    );
  }

  Widget _buildProgressTab() {
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
            children: const [
              _ProgressSummary(),
              SizedBox(height: 28),
              _SectionHeading(
                title: 'Statistik Pembelajaran',
                subtitle: 'Lihat perkembangan aktivitas belajarmu.',
              ),
              SizedBox(height: 12),
              _ProgressStatistics(),
              SizedBox(height: 28),
              _SectionHeading(
                title: 'Progres per Mata Pelajaran',
                subtitle: 'Pantau perkembangan setiap mata pelajaran.',
              ),
              SizedBox(height: 12),
              _SubjectProgressList(),
              SizedBox(height: 28),
              _SectionHeading(
                title: 'Aktivitas Terbaru',
                subtitle: 'Catatan aktivitas pembelajaranmu.',
              ),
              SizedBox(height: 12),
              _RecentActivities(),
              SizedBox(height: 28),
              _AchievementCard(),
              SizedBox(height: 16),
              _DemoInformation(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEvaluationTab() {
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
            children: const [
              _SectionHeading(
                title: 'Hasil Evaluasi',
                subtitle: 'Pantau nilai dari kuis, latihan, dan tugas.',
              ),
              SizedBox(height: 12),
              EvaluationSummaryCard(),
              SizedBox(height: 24),
              LearningTrendChart(),
              SizedBox(height: 28),
              _SectionHeading(
                title: 'Riwayat Evaluasi',
                subtitle: 'Lihat hasil kuis, latihan, dan tugas yang telah diselesaikan.',
              ),
              SizedBox(height: 12),
              EvaluationHistoryList(),
              SizedBox(height: 28),
              _SectionHeading(
                title: 'Refleksi Belajar',
                subtitle: 'Kenali pemahaman dan kebutuhan belajarmu.',
              ),
              SizedBox(height: 12),
              LearningReflectionCard(),
              SizedBox(height: 28),
              _SectionHeading(
                title: 'Rekomendasi Belajar',
                subtitle: 'Saran berdasarkan hasil evaluasimu.',
              ),
              SizedBox(height: 12),
              LearningRecommendationCard(),
              SizedBox(height: 28),
              _DemoInformation(),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressSummary extends StatelessWidget {
  const _ProgressSummary();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFF887DEB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.insights_rounded, color: Colors.white, size: 30),
          const SizedBox(height: 16),
          Text(
            'Terus berkembang setiap hari!',
            style: heading(21, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            'Setiap materi yang dipelajari dan tugas yang '
            'diselesaikan adalah bagian dari kemajuanmu.',
            style: body(13.5, color: Colors.white.withValues(alpha: 0.9)),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Keseluruhan progres', style: body(13, color: Colors.white)),
              Text('68%', style: heading(22, color: Colors.white)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: const LinearProgressIndicator(
              value: 0.68,
              minHeight: 10,
              backgroundColor: Color(0x55FFFFFF),
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Kamu sudah menyelesaikan sebagian besar target belajar.',
            style: body(12, color: Colors.white.withValues(alpha: 0.9)),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: heading(17)),
        const SizedBox(height: 4),
        Text(subtitle, style: body(12.5, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _ProgressStatistics extends StatelessWidget {
  const _ProgressStatistics();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 600 ? 4 : 2;
        final spacing = 10.0;
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        const items = [
          _ProgressMetric(
            icon: Icons.menu_book_rounded,
            label: 'Materi selesai',
            value: '12',
            color: AppColors.primary,
          ),
          _ProgressMetric(
            icon: Icons.assignment_turned_in_rounded,
            label: 'Tugas selesai',
            value: '8',
            color: AppColors.success,
          ),
          _ProgressMetric(
            icon: Icons.edit_note_rounded,
            label: 'Latihan selesai',
            value: '15',
            color: Color(0xFFE9A23B),
          ),
          _ProgressMetric(
            icon: Icons.schedule_rounded,
            label: 'Belum selesai',
            value: '5',
            color: Color(0xFF4E9BD8),
          ),
        ];

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in items)
              SizedBox(
                width: width,
                child: _MetricCard(metric: item),
              ),
          ],
        );
      },
    );
  }
}

class _ProgressMetric {
  const _ProgressMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.metric});

  final _ProgressMetric metric;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(metric.icon, color: metric.color, size: 23),
          const SizedBox(height: 12),
          Text(metric.value, style: heading(22)),
          const SizedBox(height: 3),
          Text(metric.label, style: body(11.5, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _SubjectProgressList extends StatelessWidget {
  const _SubjectProgressList();

  static const subjects = [
    _SubjectProgress(
      name: 'Pemrograman Web',
      teacher: 'Ibu Rina',
      progress: 0.85,
      percentage: '85%',
      color: AppColors.primary,
    ),
    _SubjectProgress(
      name: 'Basis Data',
      teacher: 'Pak Budi',
      progress: 0.70,
      percentage: '70%',
      color: AppColors.success,
    ),
    _SubjectProgress(
      name: 'Analisis Sistem',
      teacher: 'Ibu Sari',
      progress: 0.55,
      percentage: '55%',
      color: Color(0xFFE9A23B),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final subject in subjects) ...[
          _SubjectProgressCard(subject: subject),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _SubjectProgress {
  const _SubjectProgress({
    required this.name,
    required this.teacher,
    required this.progress,
    required this.percentage,
    required this.color,
  });

  final String name;
  final String teacher;
  final double progress;
  final String percentage;
  final Color color;
}

class _SubjectProgressCard extends StatelessWidget {
  const _SubjectProgressCard({required this.subject});

  final _SubjectProgress subject;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(subject.name, style: heading(14)),
                    const SizedBox(height: 4),
                    Text(
                      subject.teacher,
                      style: body(11.5, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Text(
                subject.percentage,
                style: heading(15, color: subject.color),
              ),
            ],
          ),
          const SizedBox(height: 13),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: subject.progress,
              minHeight: 8,
              backgroundColor: AppColors.surface,
              valueColor: AlwaysStoppedAnimation<Color>(subject.color),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentActivities extends StatelessWidget {
  const _RecentActivities();

  static const activities = [
    _LearningActivity(
      title: 'Menyelesaikan latihan HTML',
      subject: 'Pemrograman Web',
      time: 'Hari ini',
      icon: Icons.check_circle_rounded,
      color: AppColors.success,
    ),
    _LearningActivity(
      title: 'Mempelajari normalisasi database',
      subject: 'Basis Data',
      time: 'Kemarin',
      icon: Icons.menu_book_rounded,
      color: AppColors.primary,
    ),
    _LearningActivity(
      title: 'Mengumpulkan tugas analisis sistem',
      subject: 'Analisis Sistem',
      time: '2 hari lalu',
      icon: Icons.assignment_turned_in_rounded,
      color: Color(0xFFE9A23B),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < activities.length; i++) ...[
            _ActivityItem(activity: activities[i]),
            if (i != activities.length - 1)
              const Divider(height: 1, color: AppColors.border),
          ],
        ],
      ),
    );
  }
}

class _LearningActivity {
  const _LearningActivity({
    required this.title,
    required this.subject,
    required this.time,
    required this.icon,
    required this.color,
  });

  final String title;
  final String subject;
  final String time;
  final IconData icon;
  final Color color;
}

class _ActivityItem extends StatelessWidget {
  const _ActivityItem({required this.activity});

  final _LearningActivity activity;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: activity.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(activity.icon, color: activity.color, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.title,
                  style: body(12.5, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 4),
                Text(
                  activity.subject,
                  style: body(11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            activity.time,
            style: body(10.5, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF5E4BD)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.emoji_events_rounded,
            color: Color(0xFFE5A329),
            size: 38,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pencapaian Belajar', style: heading(14)),
                const SizedBox(height: 4),
                Text(
                  'Kamu telah menyelesaikan 8 tugas. '
                  'Pertahankan semangat belajarmu!',
                  style: body(11.5, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DemoInformation extends StatelessWidget {
  const _DemoInformation();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.primary,
            size: 19,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Informasi progres saat ini menggunakan data demo. '
              'Data sebenarnya akan terhubung setelah integrasi backend.',
              style: body(11, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

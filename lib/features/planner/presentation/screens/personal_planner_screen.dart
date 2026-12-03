import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';

// ---------------------------------------------------------------------------
// Konstanta & helper bersama
// ---------------------------------------------------------------------------

const _monthNames = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

int _compareActivities(_PlannerActivity a, _PlannerActivity b) {
  final byTime = a.time.compareTo(b.time);
  return byTime != 0 ? byTime : a.title.compareTo(b.title);
}

/// Dekorasi kartu yang seragam dengan `AppCard` (radius, border, bayangan).
BoxDecoration _plannerCardDecoration({double radius = 20}) {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: AppColors.border),
    boxShadow: [
      BoxShadow(
        color: AppColors.primary.withValues(alpha: 0.05),
        blurRadius: 14,
        offset: const Offset(0, 6),
      ),
    ],
  );
}

// ---------------------------------------------------------------------------
// Layar utama
// ---------------------------------------------------------------------------

class PersonalPlannerScreen extends StatefulWidget {
  const PersonalPlannerScreen({super.key});

  @override
  State<PersonalPlannerScreen> createState() => _PersonalPlannerScreenState();
}

class _PersonalPlannerScreenState extends State<PersonalPlannerScreen> {
  late DateTime _selectedDate;

  final List<_PlannerActivity> _activities = [];

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);

    DateTime daysFromToday(int days) {
      return DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day + days,
      );
    }

    _activities.addAll([
      _PlannerActivity(
        title: 'Tugas Basis Data',
        description: 'Kumpulkan tugas melalui kelas Basis Data.',
        time: '23:59',
        category: 'Tugas',
        date: daysFromToday(2),
        source: _ActivitySource.teacher,
      ),
      _PlannerActivity(
        title: 'Latihan Pemrograman',
        description: 'Selesaikan latihan yang diberikan oleh guru.',
        time: '23:59',
        category: 'Latihan',
        date: daysFromToday(4),
        source: _ActivitySource.teacher,
      ),
    ]);
  }

  Iterable<_PlannerActivity> _onSelectedDate(_ActivitySource source) {
    return _activities.where((activity) {
      return activity.source == source &&
          DateUtils.isSameDay(activity.date, _selectedDate);
    });
  }

  List<_PlannerActivity> get _filteredTeacherActivities {
    return _onSelectedDate(_ActivitySource.teacher).toList()
      ..sort(_compareActivities);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.textPrimary,
        title: Text('Aktivitas Pribadi', style: heading(20)),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: _buildMainTab(),
          ),
        ),
      ),
    );
  }

  Widget _buildMainTab() {
    final teacherActivities = _filteredTeacherActivities;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
      children: [
        const _SectionHeader(title: 'Kalender Belajar'),
        const SizedBox(height: 16),
        _MonthCalendar(
          selectedDate: _selectedDate,
          activities: _activities,
          onSelected: (date) => setState(() => _selectedDate = date),
        ),
        const SizedBox(height: 28),
        _SectionHeader(
          title: 'Agenda dari Guru',
          trailing: '${teacherActivities.length} tugas',
        ),
        const SizedBox(height: 14),
        if (teacherActivities.isEmpty)
          const _EmptyActivities(
            title: 'Belum ada tugas dari guru',
            message: 'Tugas atau latihan dari kelas yang kamu ikuti akan muncul di sini.',
          )
        else
          for (final activity in teacherActivities)
            _ActivityCard(
              activity: activity,
              showCompletionControl: false,
              onChanged: (_) {},
            ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: Text(title, style: heading(18))),
            if (trailing != null)
              Text(trailing!, style: body(12, color: AppColors.textSecondary)),
          ],
        ),
      ],
    );
  }
}

// Kalender
// ---------------------------------------------------------------------------

class _MonthCalendar extends StatefulWidget {
  const _MonthCalendar({
    required this.selectedDate,
    required this.activities,
    required this.onSelected,
  });

  final DateTime selectedDate;
  final List<_PlannerActivity> activities;
  final ValueChanged<DateTime> onSelected;

  @override
  State<_MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<_MonthCalendar> {
  late DateTime _visibleMonth;

  static const _days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

  @override
  void initState() {
    super.initState();
    _visibleMonth = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
    );
  }

  bool _hasActivity(DateTime date) {
    return widget.activities.any(
      (activity) => DateUtils.isSameDay(activity.date, date),
    );
  }

  void _changeMonth(int offset) {
    setState(() {
      _visibleMonth = DateTime(
        _visibleMonth.year,
        _visibleMonth.month + offset,
      );
    });
  }

  void _goToToday() {
    final now = DateTime.now();
    setState(() => _visibleMonth = DateTime(now.year, now.month));
    widget.onSelected(DateTime(now.year, now.month, now.day));
  }

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(_visibleMonth.year, _visibleMonth.month, 1);
    final leadingDays = firstDay.weekday - 1;
    final daysInMonth = DateTime(
      _visibleMonth.year,
      _visibleMonth.month + 1,
      0,
    ).day;

    // Hanya tampilkan baris yang dibutuhkan (4-6 minggu), bukan selalu 6.
    final weeks = ((leadingDays + daysInMonth) / 7).ceil();
    final startDate = DateTime(
      _visibleMonth.year,
      _visibleMonth.month,
      1 - leadingDays,
    );

    final today = DateTime.now();

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: _plannerCardDecoration(),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${_monthNames[_visibleMonth.month - 1]} ${_visibleMonth.year}',
                  style: heading(16),
                ),
              ),
              TextButton(
                onPressed: _goToToday,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  minimumSize: const Size(0, 34),
                ),
                child: Text(
                  'Hari ini',
                  style: body(
                    12,
                    color: AppColors.primary,
                    weight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              _CalendarNavButton(
                tooltip: 'Bulan sebelumnya',
                icon: Icons.chevron_left_rounded,
                onPressed: () => _changeMonth(-1),
              ),
              const SizedBox(width: 6),
              _CalendarNavButton(
                tooltip: 'Bulan berikutnya',
                icon: Icons.chevron_right_rounded,
                onPressed: () => _changeMonth(1),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final day in _days)
                Expanded(
                  child: Center(
                    child: Text(
                      day,
                      style: body(
                        11,
                        color: AppColors.textSecondary,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          GridView.builder(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: weeks * 7,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1.3,
            ),
            itemBuilder: (context, index) {
              final date = DateTime(
                startDate.year,
                startDate.month,
                startDate.day + index,
              );
              final isCurrentMonth =
                  date.month == _visibleMonth.month &&
                  date.year == _visibleMonth.year;
              final isSelected = DateUtils.isSameDay(date, widget.selectedDate);
              final isToday = DateUtils.isSameDay(date, today);
              final hasActivity = _hasActivity(date);

              return Padding(
                padding: const EdgeInsets.all(2),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    setState(() {
                      _visibleMonth = DateTime(date.year, date.month);
                    });
                    widget.onSelected(date);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : isToday
                          ? AppColors.primary.withValues(alpha: 0.09)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(11),
                      border: isToday && !isSelected
                          ? Border.all(color: AppColors.primarySoft)
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${date.day}',
                          style: body(
                            12.5,
                            color: isSelected
                                ? Colors.white
                                : isCurrentMonth
                                ? AppColors.textPrimary
                                : AppColors.textSecondary.withValues(
                                    alpha: 0.4,
                                  ),
                            weight: isSelected || isToday
                                ? FontWeight.w800
                                : FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: hasActivity
                                ? isSelected
                                      ? Colors.white
                                      : AppColors.accent
                                : Colors.transparent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 16,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _LegendItem(
                  label: 'Dipilih',
                  marker: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                _LegendItem(
                  label: 'Hari ini',
                  marker: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppColors.primarySoft),
                    ),
                  ),
                ),
                _LegendItem(
                  label: 'Ada agenda',
                  marker: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CalendarNavButton extends StatelessWidget {
  const _CalendarNavButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 22),
      color: AppColors.textPrimary,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.primary.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.label, required this.marker});

  final String label;
  final Widget marker;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        marker,
        const SizedBox(width: 6),
        Text(label, style: body(10.5, color: AppColors.textSecondary)),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Kartu aktivitas, kondisi kosong, tips
// ---------------------------------------------------------------------------

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    required this.activity,
    required this.onChanged,
    this.showCompletionControl = true,
  });

  final _PlannerActivity activity;
  final ValueChanged<bool> onChanged;
  final bool showCompletionControl;

  @override
  Widget build(BuildContext context) {
    final color = switch (activity.category) {
      'Tugas' => AppColors.accent,
      'Latihan' => AppColors.highlight,
      'Review' => const Color(0xFF8B70D6),
      _ => AppColors.primary,
    };

    final icon = switch (activity.category) {
      'Tugas' => Icons.assignment_rounded,
      'Latihan' => Icons.edit_note_rounded,
      'Review' => Icons.replay_rounded,
      _ => Icons.menu_book_rounded,
    };

    final done = activity.completed;

    return Opacity(
      opacity: done ? 0.72 : 1,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
        decoration: _plannerCardDecoration(radius: 18),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activity.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style:
                        body(
                          13.5,
                          weight: FontWeight.w800,
                          color: done
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                        ).copyWith(
                          decoration: done ? TextDecoration.lineThrough : null,
                        ),
                  ),
                  if (activity.description.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      activity.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: body(11.5, color: AppColors.textSecondary),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            size: 13,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            activity.time,
                            style: body(11, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          activity.category,
                          style: body(
                            10,
                            color: color,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            if (showCompletionControl)
              Checkbox(
                value: done,
                activeColor: AppColors.success,
                visualDensity: VisualDensity.compact,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                side: BorderSide(
                  color: AppColors.textSecondary.withValues(alpha: 0.5),
                  width: 1.5,
                ),
                onChanged: (value) => onChanged(value ?? false),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                margin: const EdgeInsets.only(right: 4),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Dari guru',
                  style: body(
                    10,
                    color: AppColors.textPrimary,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyActivities extends StatelessWidget {
  const _EmptyActivities({
    this.title = 'Belum ada agenda',
    this.message = 'Tambahkan aktivitas untuk mengatur kegiatan belajarmu.',
  });

  final String title;
  final String message;
  final IconData icon = Icons.event_available_rounded;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: _plannerCardDecoration(radius: 18),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 30, color: AppColors.primarySoft),
          ),
          const SizedBox(height: 12),
          Text(title, style: heading(15)),
          const SizedBox(height: 5),
          Text(
            message,
            textAlign: TextAlign.center,
            style: body(12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

enum _ActivitySource { teacher }

class _PlannerActivity {
  _PlannerActivity({
    required this.title,
    required this.description,
    required this.time,
    required this.category,
    required this.date,
    this.source = _ActivitySource.teacher,
  });

  final String title;
  final String description;
  final String time;
  final String category;
  final DateTime date;
  final _ActivitySource source;
  bool completed = false;
}

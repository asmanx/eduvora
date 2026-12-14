import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../data/models/class_schedule.dart';
import '../../data/repositories/schedule_repository.dart';
import '../../../auth/data/models/user_role.dart';
import '../../../auth/presentation/auth_scope.dart';
import 'schedule_management_screen.dart';

class ClassScheduleScreen extends StatefulWidget {
  const ClassScheduleScreen({super.key, required this.repository});

  final ScheduleRepository repository;

  @override
  State<ClassScheduleScreen> createState() => _ClassScheduleScreenState();
}

class _ClassScheduleScreenState extends State<ClassScheduleScreen> {
  bool _initialized = false;
  late Future<List<ClassSchedule>> _schedulesFuture;

  late DateTime _selectedDate;
  late DateTime _weekStart;

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _weekStart = _selectedDate.subtract(
      Duration(days: _selectedDate.weekday - 1),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_initialized) {
      _initialized = true;
      _loadSchedules();
    }
  }

  void _loadSchedules() {
    final token = AuthScope.read(context).session?.token;

    _schedulesFuture = token == null
        ? Future.error(StateError('Sesi login tidak tersedia.'))
        : widget.repository.list(token);
  }

  List<DateTime> get _weekDays =>
      List.generate(7, (index) => _weekStart.add(Duration(days: index)));

  List<ClassSchedule> _getDaySchedules(List<ClassSchedule> schedules) {
    final result = schedules
        .where((schedule) => schedule.dayOfWeek == _selectedDate.weekday)
        .toList();

    result.sort((a, b) {
      final aTime = a.startHour * 60 + a.startMinute;
      final bTime = b.startHour * 60 + b.startMinute;
      return aTime.compareTo(bTime);
    });

    return result;
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _monthName(int month) {
    const months = [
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

    return months[month - 1];
  }

  String _dayName(int weekday) {
    const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

    return days[weekday - 1];
  }

  String _statusFor(ClassSchedule schedule) {
    final now = DateTime.now();

    if (!_isSameDay(_selectedDate, now)) return '';

    final currentMinutes = now.hour * 60 + now.minute;
    final start = schedule.startHour * 60 + schedule.startMinute;
    final end = schedule.endHour * 60 + schedule.endMinute;

    if (currentMinutes >= start && currentMinutes < end) {
      return 'Sedang berlangsung';
    }

    if (currentMinutes < start) {
      return 'Berikutnya';
    }

    return 'Selesai';
  }

  @override
  Widget build(BuildContext context) {
    final isTeacher = AuthScope.of(context).session?.role == UserRole.teacher;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.textPrimary,
        title: Text('Jadwal Pelajaran', style: heading(20)),
        actions: isTeacher
            ? [
                IconButton(
                  tooltip: 'Kelola Jadwal',
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ScheduleManagementScreen(
                          repository: widget.repository,
                        ),
                      ),
                    );

                    if (!mounted) return;
                    setState(_loadSchedules);
                  },
                ),
              ]
            : null,
      ),
      body: FutureBuilder<List<ClassSchedule>>(
        future: _schedulesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Gagal memuat jadwal pelajaran.',
                    style: body(14, color: AppColors.error),
                  ),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: () {
                      setState(_loadSchedules);
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final schedules = (snapshot.data ?? [])
              .where((schedule) => schedule.isActive)
              .toList();
          final daySchedules = _getDaySchedules(schedules);

          return SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 20),
                    _buildWeekSelector(),
                    const SizedBox(height: 24),
                    _buildSummary(daySchedules.length),
                    const SizedBox(height: 28),
                    _buildScheduleHeading(),
                    const SizedBox(height: 14),
                    if (daySchedules.isEmpty)
                      _buildEmptyState()
                    else
                      ...daySchedules.map(
                        (schedule) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _ScheduleCard(
                            schedule: schedule,
                            status: _statusFor(schedule),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${_monthName(_selectedDate.month)} ${_selectedDate.year}',
          style: heading(24),
        ),
        const SizedBox(height: 5),
        Text(
          'Lihat jadwal kelas selama satu minggu.',
          style: body(13, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildWeekSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: _weekDays.map((date) {
          final selected = _isSameDay(date, _selectedDate);
          final today = _isSameDay(date, DateTime.now());

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => _selectedDate = date),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _dayName(date.weekday),
                        style: body(
                          10,
                          color: selected
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${date.day}',
                        style: heading(
                          15,
                          color: selected
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: today
                              ? (selected ? Colors.white : AppColors.primary)
                              : Colors.transparent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSummary(int total) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFF8177EE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.calendar_month_rounded,
              color: Colors.white,
              size: 25,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total kelas hari ini',
                  style: body(12, color: Colors.white.withValues(alpha: 0.85)),
                ),
                const SizedBox(height: 3),
                Text(
                  '$total Mata Pelajaran',
                  style: heading(20, color: Colors.white),
                ),
              ],
            ),
          ),
          const Icon(Icons.menu_book_rounded, color: Colors.white70, size: 30),
        ],
      ),
    );
  }

  Widget _buildScheduleHeading() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Daftar Pelajaran', style: heading(18)),
              const SizedBox(height: 4),
              Text(
                '${_dayName(_selectedDate.weekday)}, '
                '${_selectedDate.day} ${_monthName(_selectedDate.month)}',
                style: body(12, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        Text(
          'Mingguan',
          style: body(12, color: AppColors.primary, weight: FontWeight.w700),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.event_available_rounded,
            size: 42,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 12),
          Text('Tidak ada jadwal kelas', style: heading(16)),
          const SizedBox(height: 5),
          Text(
            'Belum ada mata pelajaran pada hari ini.',
            textAlign: TextAlign.center,
            style: body(12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({required this.schedule, required this.status});

  final ClassSchedule schedule;
  final String status;

  @override
  Widget build(BuildContext context) {
    final isOngoing = status == 'Sedang berlangsung';
    final isNext = status == 'Berikutnya';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isOngoing ? AppColors.primarySoft : AppColors.border,
          width: isOngoing ? 1.5 : 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 5,
            height: 76,
            decoration: BoxDecoration(
              color: isOngoing ? AppColors.primary : AppColors.highlight,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(schedule.subjectName, style: heading(15)),
                const SizedBox(height: 9),
                _ScheduleDetail(
                  icon: Icons.person_outline_rounded,
                  text: schedule.teacherName,
                ),
                if (schedule.room != null &&
                    schedule.room!.trim().isNotEmpty) ...[
                  const SizedBox(height: 5),

                  _ScheduleDetail(
                    icon: Icons.location_on_outlined,

                    text: schedule.room!,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                schedule.startTime,
                style: heading(14, color: AppColors.primary),
              ),
              Text(
                schedule.endTime,
                style: body(11, color: AppColors.textSecondary),
              ),
              if (status.isNotEmpty) ...[
                const SizedBox(height: 9),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isOngoing
                        ? AppColors.primary.withValues(alpha: 0.12)
                        : isNext
                        ? AppColors.success.withValues(alpha: 0.12)
                        : AppColors.border,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status,
                    style: body(
                      9,
                      color: isOngoing
                          ? AppColors.primary
                          : isNext
                          ? AppColors.success
                          : AppColors.textSecondary,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _ScheduleDetail extends StatelessWidget {
  const _ScheduleDetail({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text, style: body(11, color: AppColors.textSecondary)),
        ),
      ],
    );
  }
}

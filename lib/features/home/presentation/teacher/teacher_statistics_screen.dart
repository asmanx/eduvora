import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../classes/data/models/class_progress.dart';
import '../../../classes/data/models/class_room.dart';
import '../../../classes/presentation/classes_controller.dart';
import '../../../classes/presentation/classes_scope.dart';

class TeacherStatisticsScreen extends StatefulWidget {
  const TeacherStatisticsScreen({super.key});

  @override
  State<TeacherStatisticsScreen> createState() =>
      _TeacherStatisticsScreenState();
}

class _TeacherStatisticsScreenState extends State<TeacherStatisticsScreen> {
  Map<String, ClassProgress> _progressByClass = {};
  String? _selectedClassId;
  bool _loading = true;
  String? _error;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProgress();
    });
  }

  Future<void> _loadProgress({bool refreshClasses = false}) async {
    final requestId = ++_requestId;
    final controller = ClassesScope.read(context);

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      if (refreshClasses || controller.status == LoadStatus.idle) {
        await controller.load();
      }

      if (!mounted || requestId != _requestId) return;

      if (controller.status == LoadStatus.error) {
        throw Exception(controller.error ?? 'Gagal memuat daftar kelas.');
      }

      final classes = controller.classes;

      if (classes.isEmpty) {
        setState(() {
          _progressByClass = {};
          _loading = false;
        });
        return;
      }

      final entries = await Future.wait(
        classes.map((classRoom) async {
          final progress = await controller.getClassProgress(classRoom.id);
          return MapEntry(classRoom.id, progress);
        }),
      );

      if (!mounted || requestId != _requestId) return;

      setState(() {
        _progressByClass = Map.fromEntries(entries);
        _loading = false;
      });
    } catch (e) {
      if (!mounted || requestId != _requestId) return;

      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  List<ClassRoom> get _classes {
    return ClassesScope.read(context).classes;
  }

  List<ClassRoom> get _visibleClasses {
    if (_selectedClassId == null) return _classes;
    return _classes.where((c) => c.id == _selectedClassId).toList();
  }

  List<ClassProgress> get _visibleProgress {
    return _visibleClasses
        .map((c) => _progressByClass[c.id])
        .whereType<ClassProgress>()
        .toList();
  }

  int get _studentCount {
    final ids = <String>{};
    for (final progress in _visibleProgress) {
      for (final student in progress.students) {
        ids.add(student.studentId);
      }
    }
    return ids.length;
  }

  int get _materialCount {
    return _visibleProgress.fold(
      0,
      (sum, progress) => sum + progress.summary.materialCount,
    );
  }

  int get _notStarted {
    return _visibleProgress.fold(
      0,
      (sum, progress) => sum + progress.summary.notStarted,
    );
  }

  int get _inProgress {
    return _visibleProgress.fold(
      0,
      (sum, progress) => sum + progress.summary.inProgress,
    );
  }

  int get _completed {
    return _visibleProgress.fold(
      0,
      (sum, progress) => sum + progress.summary.completed,
    );
  }

  double get _completionPercentage {
    var total = 0;
    for (final progress in _visibleProgress) {
      for (final student in progress.students) {
        total += student.totalMaterials;
      }
    }
    if (total == 0) return 0;
    return (_completed / total * 100).clamp(0, 100).toDouble();
  }

  List<_StudentAggregate> get _students {
    final map = <String, _StudentAggregate>{};

    for (final progress in _visibleProgress) {
      for (final student in progress.students) {
        final current = map.putIfAbsent(
          student.studentId,
          () => _StudentAggregate(
            id: student.studentId,
            name: student.displayName,
            username: student.username,
          ),
        );

        current
          ..totalMaterials += student.totalMaterials
          ..notStarted += student.notStarted
          ..inProgress += student.inProgress
          ..completed += student.completed;
      }
    }

    final result = map.values.toList();
    result.sort((a, b) {
      final completionCompare = b.completed.compareTo(a.completed);
      if (completionCompare != 0) return completionCompare;
      return b.percentage.compareTo(a.percentage);
    });
    return result;
  }

  List<_StudentAggregate> get _studentsNeedingAttention {
    final result = _students
        .where(
          (student) => student.totalMaterials > 0 && student.percentage < 40,
        )
        .toList();
    result.sort((a, b) => a.percentage.compareTo(b.percentage));
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _loadProgress(refreshClasses: true),
          color: AppColors.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 24),
                _buildClassFilter(),
                const SizedBox(height: 22),
                if (_loading)
                  const _LoadingView()
                else if (_error != null)
                  _ErrorView(
                    message: _error!,
                    onRetry: () => _loadProgress(refreshClasses: true),
                  )
                else if (_classes.isEmpty)
                  const _EmptyView(
                    title: 'Belum ada kelas',
                    message: 'Buat kelas terlebih dahulu untuk melihat statistik pembelajaran.',
                  )
                else
                  _buildStatistics(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Statistik Pembelajaran',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'Pantau perkembangan dan aktivitas belajar siswa di kelas.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        IconButton(
          onPressed: _loading
              ? null
              : () => _loadProgress(refreshClasses: true),
          tooltip: 'Muat ulang statistik',
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.primary,
            padding: const EdgeInsets.all(12),
          ),
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
    );
  }

  Widget _buildClassFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Filter Kelas',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _filterChip('Semua Kelas', null),
              ..._classes.map(
                (classRoom) => Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: _filterChip(classRoom.name, classRoom.id),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _filterChip(String label, String? id) {
    final selected = _selectedClassId == id;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) {
        setState(() {
          _selectedClassId = id;
        });
      },
      selectedColor: AppColors.primary,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.textSecondary,
        fontWeight: FontWeight.w600,
        fontSize: 12,
      ),
      side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      showCheckmark: false,
    );
  }

  Widget _buildStatistics() {
    if (_visibleProgress.isEmpty) {
      return const _EmptyView(
        title: 'Belum ada data progres',
        message:
            'Belum tersedia data aktivitas belajar untuk kelas yang dipilih.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildOverview(),
        const SizedBox(height: 24),
        const _SectionHeading(
          title: 'Aktivitas Belajar Kelas',
          subtitle: 'Ringkasan penyelesaian materi oleh siswa.',
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 760) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      children: [
                        _buildStatusCard(),
                        const SizedBox(height: 18),
                        _buildClassProgress(),
                      ],
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    flex: 2,
                    child: Column(
                      children: [
                        _buildAttentionCard(),
                        const SizedBox(height: 18),
                        _buildRankingCard(),
                      ],
                    ),
                  ),
                ],
              );
            }

            return Column(
              children: [
                _buildStatusCard(),
                const SizedBox(height: 18),
                _buildAttentionCard(),
                const SizedBox(height: 18),
                _buildRankingCard(),
                const SizedBox(height: 18),
                _buildClassProgress(),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildOverview() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 520;
        final cards = [
          _MetricData(
            title: 'Total Siswa',
            value: '$_studentCount',
            subtitle: 'Siswa terdaftar',
            icon: Icons.people_alt_rounded,
            color: const Color(0xFF5B4FE0),
            background: const Color(0xFFEDEBFF),
          ),
          _MetricData(
            title: 'Total Materi',
            value: '$_materialCount',
            subtitle: 'Materi di kelas',
            icon: Icons.menu_book_rounded,
            color: const Color(0xFF269D91),
            background: const Color(0xFFE2F8F4),
          ),
          _MetricData(
            title: 'Penyelesaian',
            value: '${_completionPercentage.toStringAsFixed(1)}%',
            subtitle: 'Rata-rata progres',
            icon: Icons.trending_up_rounded,
            color: const Color(0xFFE29A28),
            background: const Color(0xFFFFF3D9),
          ),
        ];

        return GridView.count(
          crossAxisCount: compact ? 1 : 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: compact ? 3.2 : 1.65,
          children: cards.map((data) => _MetricCard(data: data)).toList(),
        );
      },
    );
  }

  Widget _buildStatusCard() {
    final total = _notStarted + _inProgress + _completed;

    return _SectionCard(
      title: 'Distribusi Aktivitas',
      subtitle: 'Status penyelesaian seluruh aktivitas siswa.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _StatusLegend(
                label: 'Belum dimulai',
                value: _notStarted,
                color: const Color(0xFFF0B44D),
              ),
              const Spacer(),
              _StatusLegend(
                label: 'Berlangsung',
                value: _inProgress,
                color: const Color(0xFF4ECDC4),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _StatusLegend(
            label: 'Selesai',
            value: _completed,
            color: const Color(0xFF5B4FE0),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 13,
              child: Row(
                children: [
                  _barSegment(_notStarted, total, const Color(0xFFF0B44D)),
                  _barSegment(_inProgress, total, const Color(0xFF4ECDC4)),
                  _barSegment(_completed, total, const Color(0xFF5B4FE0)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '$total aktivitas tercatat dari seluruh siswa.',
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _barSegment(int value, int total, Color color) {
    if (value == 0 || total == 0) return const SizedBox.shrink();
    return Expanded(
      flex: value,
      child: Container(color: color),
    );
  }

  Widget _buildAttentionCard() {
    final students = _studentsNeedingAttention;

    return _SectionCard(
      title: 'Perlu Perhatian',
      subtitle: 'Siswa dengan progres di bawah 40%.',
      trailing: _CountBadge(
        count: students.length,
        color: const Color(0xFFE57373),
      ),
      child: students.isEmpty
          ? const _InlineEmpty(
              icon: Icons.check_circle_outline_rounded,
              message: 'Semua siswa memiliki progres yang cukup baik.',
            )
          : Column(
              children: students.take(5).map((student) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 13),
                  child: _StudentRow(
                    student: student,
                    color: const Color(0xFFE57373),
                  ),
                );
              }).toList(),
            ),
    );
  }

  Widget _buildRankingCard() {
    final students = _students.take(5).toList();

    return _SectionCard(
      title: 'Aktivitas Siswa',
      subtitle: 'Siswa dengan materi selesai terbanyak.',
      child: students.isEmpty
          ? const _InlineEmpty(
              icon: Icons.people_outline_rounded,
              message: 'Belum ada aktivitas siswa.',
            )
          : Column(
              children: [
                for (var i = 0; i < students.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 13),
                    child: Row(
                      children: [
                        Container(
                          width: 27,
                          height: 27,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: i == 0
                                ? const Color(0xFFFFF0CC)
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Text(
                            '${i + 1}',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                              color: i == 0
                                  ? const Color(0xFFB7791F)
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            students[i].name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          '${students[i].completed} selesai',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _buildClassProgress() {
    return _SectionCard(
      title: 'Progres Setiap Kelas',
      subtitle: 'Perbandingan penyelesaian materi di kelas yang diampu.',
      child: Column(
        children: _visibleClasses.map((classRoom) {
          final progress = _progressByClass[classRoom.id];
          if (progress == null) return const SizedBox.shrink();

          final summary = progress.summary;
          final percentage = summary.completionPercentage.clamp(0, 100);

          return Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        classRoom.name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      '${percentage.toStringAsFixed(1)}%',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: percentage / 100,
                    minHeight: 9,
                    backgroundColor: AppColors.surface,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${summary.studentCount} siswa  •  '
                  '${summary.materialCount} materi  •  '
                  '${summary.completed} aktivitas selesai',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _StudentAggregate {
  _StudentAggregate({
    required this.id,
    required this.name,
    required this.username,
  });

  final String id;
  final String name;
  final String username;
  int totalMaterials = 0;
  int notStarted = 0;
  int inProgress = 0;
  int completed = 0;

  double get percentage => totalMaterials == 0
      ? 0
      : (completed / totalMaterials * 100).clamp(0, 100).toDouble();
}

class _MetricData {
  const _MetricData({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.background,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color background;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.data});

  final _MetricData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: data.background,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(data.icon, color: data.color, size: 21),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  data.value,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  data.subtitle,
                  style: const TextStyle(
                    fontSize: 9,
                    color: AppColors.textSecondary,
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

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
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
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 10,
                        height: 1.4,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 19),
          child,
        ],
      ),
    );
  }
}

class _StatusLegend extends StatelessWidget {
  const _StatusLegend({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '$label ($value)',
          style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count, required this.color});

  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$count',
        style: TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 12,
          color: color,
        ),
      ),
    );
  }
}

class _StudentRow extends StatelessWidget {
  const _StudentRow({required this.student, required this.color});

  final _StudentAggregate student;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 17,
          backgroundColor: color.withValues(alpha: 0.10),
          child: Text(
            student.name.isEmpty ? '?' : student.name[0].toUpperCase(),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                student.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '@${student.username}',
                style: const TextStyle(
                  fontSize: 9,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Text(
          '${student.percentage.toStringAsFixed(0)}%',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _InlineEmpty extends StatelessWidget {
  const _InlineEmpty({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 20),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 90),
      child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _EmptyView(
      title: 'Statistik gagal dimuat',
      message: message,
      action: TextButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh_rounded),
        label: const Text('Coba lagi'),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.title, required this.message, this.action});

  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 42),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.analytics_outlined,
            size: 42,
            color: AppColors.primarySoft,
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
          if (action != null) ...[const SizedBox(height: 12), action!],
        ],
      ),
    );
  }
}

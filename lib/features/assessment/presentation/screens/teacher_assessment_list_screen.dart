import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../features/classes/presentation/widgets/class_page.dart';
import '../../data/models/assessment_item.dart';
import '../../data/repositories/assessment_demo_repository.dart';

enum _AssessmentFilter { all, published, draft, closed }

enum _AssessmentTypeFilter { all, quiz, assignment }

class TeacherAssessmentListScreen extends StatefulWidget {
  const TeacherAssessmentListScreen({super.key, required this.classId});

  final String classId;

  @override
  State<TeacherAssessmentListScreen> createState() =>
      _TeacherAssessmentListScreenState();
}

class _TeacherAssessmentListScreenState
    extends State<TeacherAssessmentListScreen> {
  final TextEditingController _searchController = TextEditingController();

  _AssessmentFilter _filter = _AssessmentFilter.all;
  _AssessmentTypeFilter _typeFilter = _AssessmentTypeFilter.all;

  List<AssessmentItem> get _items =>
      AssessmentDemoRepository.getAssessments(widget.classId);

  List<AssessmentItem> get _filteredItems {
    final query = _searchController.text.trim().toLowerCase();

    return _items.where((item) {
      final matchesQuery =
          item.title.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query) ||
          item.instruction.toLowerCase().contains(query);

      final matchesFilter = switch (_filter) {
        _AssessmentFilter.all => true,
        _AssessmentFilter.published =>
          item.status == AssessmentStatus.published,
        _AssessmentFilter.draft => item.status == AssessmentStatus.draft,
        _AssessmentFilter.closed => item.status == AssessmentStatus.closed,
      };

      final matchesType = switch (_typeFilter) {
        _AssessmentTypeFilter.all => true,
        _AssessmentTypeFilter.quiz => item.isQuiz,
        _AssessmentTypeFilter.assignment => item.isAssignment,
      };

      return matchesQuery && matchesFilter && matchesType;
    }).toList();
  }
  int _count(AssessmentStatus status) =>
      _items.where((item) => item.status == status).length;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClassPage(
      title: 'Assessment',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(),
          const SizedBox(height: 16),
          _buildStatistics(),
          const SizedBox(height: 20),
          _buildSearch(),
          const SizedBox(height: 16),
          Text(
            'Status',
            style: body(
              11,
              color: AppColors.textSecondary,
              weight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          _buildFilters(),
          const SizedBox(height: 14),
          Text(
            'Jenis Assessment',
            style: body(
              11,
              color: AppColors.textSecondary,
              weight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          _buildTypeFilters(),
          const SizedBox(height: 20),
          _buildListHeader(),
          const SizedBox(height: 12),
          if (_filteredItems.isEmpty)
            _buildEmptyState()
          else
            ..._filteredItems.map(_buildAssessmentCard),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFF8175F0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.22),
              ),
            ),
            child: const Icon(
              Icons.quiz_outlined,
              color: Colors.white,
              size: 25,
            ),
          ),
          const SizedBox(height: 17),
          Text(
            'Kelola Assessment',
            style: heading(23, color: Colors.white),
          ),
          const SizedBox(height: 7),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Text(
              'Kelola ujian, kuis, dan tugas pengumpulan dalam satu tempat.',
              style: body(
                13,
                color: Colors.white.withValues(alpha: 0.92),
              ),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () async {
                await context.push(
                  RouteNames.classAssessmentCreate(widget.classId),
                );

                if (!mounted) return;
                setState(() {});
              },
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              icon: const Icon(Icons.add_rounded),
              label: Text(
                'Buat Assessment',
                style: body(13, weight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics() {
    return Row(
      children: [
        Expanded(
          child: _StatisticCard(
            label: 'Total Assessment',
            value: '${_items.length}',
            icon: Icons.library_books_outlined,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _StatisticCard(
            label: 'Aktif',
            value: '${_count(AssessmentStatus.published)}',
            icon: Icons.play_circle_outline_rounded,
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _StatisticCard(
            label: 'Draf',
            value: '${_count(AssessmentStatus.draft)}',
            icon: Icons.edit_note_rounded,
            color: AppColors.accent,
          ),
        ),
      ],
    );
  }

  Widget _buildSearch() {
    return TextField(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: 'Cari judul atau instruksi Assessment...',
        hintStyle: body(12.5, color: AppColors.textSecondary),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.primary,
        ),
        suffixIcon: _searchController.text.isEmpty
            ? null
            : IconButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() {});
                },
                icon: const Icon(Icons.close_rounded),
              ),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    final filters = [
      (_AssessmentFilter.all, 'Semua'),
      (_AssessmentFilter.published, 'Aktif'),
      (_AssessmentFilter.draft, 'Draf'),
      (_AssessmentFilter.closed, 'Ditutup'),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((entry) {
          final selected = _filter == entry.$1;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(entry.$2),
              selected: selected,
              onSelected: (_) => setState(() => _filter = entry.$1),
              selectedColor: AppColors.primary.withValues(alpha: 0.12),
              backgroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              visualDensity: const VisualDensity(
                horizontal: -1,
                vertical: -1,
              ),
              side: BorderSide(
                color: selected ? AppColors.primary : AppColors.border,
              ),
              labelStyle: body(
                12,
                color: selected ? AppColors.primary : AppColors.textSecondary,
                weight: FontWeight.w800,
              ),
              showCheckmark: false,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTypeFilters() {
    final filters = [
      (_AssessmentTypeFilter.all, 'Semua jenis'),
      (_AssessmentTypeFilter.quiz, 'Ujian / Kuis'),
      (_AssessmentTypeFilter.assignment, 'Tugas Pengumpulan'),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((entry) {
          final selected = _typeFilter == entry.$1;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(entry.$2),
              selected: selected,
              onSelected: (_) => setState(() => _typeFilter = entry.$1),
              selectedColor:
                  entry.$1 == _AssessmentTypeFilter.assignment
                  ? AppColors.accent.withValues(alpha: 0.16)
                  : AppColors.primary.withValues(alpha: 0.12),
              backgroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              visualDensity: const VisualDensity(
                horizontal: -1,
                vertical: -1,
              ),
              side: BorderSide(
                color: selected
                    ? entry.$1 == _AssessmentTypeFilter.assignment
                        ? AppColors.accent
                        : AppColors.primary
                    : AppColors.border,
              ),
              labelStyle: body(
                12,
                color: selected
                    ? entry.$1 == _AssessmentTypeFilter.assignment
                        ? AppColors.accent
                        : AppColors.primary
                    : AppColors.textSecondary,
                weight: FontWeight.w800,
              ),
              showCheckmark: false,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
  Widget _buildListHeader() {
    return Row(
      children: [
        Expanded(child: Text('Daftar Assessment', style: heading(17))),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.09),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            ' item',
            style: body(
              11,
              color: AppColors.primary,
              weight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAssessmentCard(AssessmentItem item) {
    final status = _statusInfo(item.status);
    final isQuiz = item.isQuiz;

    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final dueDate = item.dueDate;
    final dueDay = dueDate == null
        ? null
        : DateTime(dueDate.year, dueDate.month, dueDate.day);

    final isOverdue = dueDay != null && dueDay.isBefore(todayDate);
    final isDueToday = dueDay != null && dueDay.isAtSameMomentAs(todayDate);

    final dueLabel = dueDate == null
        ? 'Belum dijadwalkan'
        : isOverdue
        ? 'Tenggat terlewat'
        : isDueToday
        ? 'Tenggat hari ini'
        : 'Tenggat: ${_formatDate(dueDate)}';

    final dueColor = isOverdue
        ? Colors.red
        : isDueToday
        ? Colors.orange
        : dueDate == null
        ? AppColors.textSecondary
        : AppColors.primary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: isQuiz
                        ? AppColors.primary.withValues(alpha: 0.09)
                        : AppColors.accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isQuiz
                        ? Icons.quiz_outlined
                        : Icons.upload_file_outlined,
                    color: isQuiz
                        ? AppColors.primary
                        : AppColors.accent,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: body(15, weight: FontWeight.w800),
                      ),
                      const SizedBox(height: 5),
                      if (item.description.trim().isNotEmpty)
                        Text(
                          item.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: body(12, color: AppColors.textSecondary),
                        ),
                      const SizedBox(height: 7),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isQuiz
                              ? AppColors.primary.withValues(alpha: 0.09)
                              : AppColors.accent.withValues(alpha: 0.11),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isQuiz ? 'Ujian / Kuis' : 'Tugas Pengumpulan',
                          style: body(
                            10,
                            color: isQuiz
                                ? AppColors.primary
                                : AppColors.accent,
                            weight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                _StatusLabel(label: status.$1, color: status.$2),
              ],
            ),
            const SizedBox(height: 15),
            Wrap(
              spacing: 14,
              runSpacing: 8,
              children: [
                if (isQuiz) ...[
                  _InfoItem(
                    icon: Icons.help_outline_rounded,
                    label: '${item.questionCount} soal',
                  ),
                  _InfoItem(
                    icon: Icons.schedule_rounded,
                    label: '${item.durationMinutes} menit',
                  ),
                  _InfoItem(
                    icon: Icons.replay_rounded,
                    label: item.attemptLimit == 0
                        ? 'Percobaan bebas'
                        : '${item.attemptLimit} percobaan',
                  ),
                ] else ...[
                  _InfoItem(
                    icon: Icons.grade_outlined,
                    label: '${item.assignmentPoints} poin maksimal',
                  ),
                  _InfoItem(
                    icon: Icons.attach_file_rounded,
                    label: '${item.attachments.length} lampiran',
                  ),
                ],
                _InfoItem(
                  icon: Icons.people_outline_rounded,
                  label: '${item.participantCount} siswa',
                ),
              ],
            ),
            if (item.status != AssessmentStatus.draft) ...[
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isQuiz ? 'Pengerjaan' : 'Pengumpulan',
                    style: body(11, color: AppColors.textSecondary),
                  ),
                  Text(
                    '${item.submissionCount}/${item.participantCount} siswa · ${(item.completionRate * 100).round()}%',
                    style: body(11, weight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: item.completionRate,
                  minHeight: 7,
                  backgroundColor: AppColors.surface,
                  color: item.participantCount > 0 && item.completionRate >= 1
                      ? Colors.green
                      : item.completionRate <= 0
                      ? AppColors.textSecondary
                      : AppColors.primary,
                ),
              ),
            ],
            const SizedBox(height: 13),
            const Divider(color: AppColors.border, height: 1),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: dueColor.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          dueDate == null
                              ? Icons.event_outlined
                              : isOverdue
                              ? Icons.warning_amber_rounded
                              : isDueToday
                              ? Icons.today_rounded
                              : Icons.calendar_month_outlined,
                          size: 15,
                          color: dueColor,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            dueLabel,
                            overflow: TextOverflow.ellipsis,
                            style: body(
                              11,
                              color: dueColor,
                              weight: isOverdue || isDueToday
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => context.push(
                    RouteNames.classAssessmentDetail(widget.classId, item.id),
                  ),
                  icon: const Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                  ),
                  label: Text(
                    'Lihat Detail',
                    style: body(
                      12,
                      color: AppColors.primary,
                      weight: FontWeight.w800,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildEmptyState() {
    final hasSearch = _searchController.text.trim().isNotEmpty;
    final hasFilter =
        _filter != _AssessmentFilter.all ||
        _typeFilter != _AssessmentTypeFilter.all;

    final title = _items.isEmpty
        ? 'Belum ada Assessment'
        : hasSearch
        ? 'Assessment tidak ditemukan'
        : 'Tidak ada Assessment pada filter ini';

    final description = _items.isEmpty
        ? 'Buat ujian, kuis, atau tugas pengumpulan pertama untuk kelas ini.'
        : hasSearch
        ? 'Coba gunakan kata kunci lain atau periksa kembali penulisannya.'
        : 'Coba ubah filter status atau jenis Assessment.';

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _items.isEmpty
                    ? Icons.assignment_outlined
                    : Icons.search_off_rounded,
                size: 30,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              title,
              textAlign: TextAlign.center,
              style: heading(16),
            ),
            const SizedBox(height: 6),
            Text(
              description,
              textAlign: TextAlign.center,
              style: body(12, color: AppColors.textSecondary),
            ),
            if (hasSearch || hasFilter) ...[
              const SizedBox(height: 15),
              OutlinedButton.icon(
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    _filter = _AssessmentFilter.all;
                    _typeFilter = _AssessmentTypeFilter.all;
                  });
                },
                icon: const Icon(Icons.refresh_rounded, size: 17),
                label: const Text('Reset pencarian dan filter'),
              ),
            ],
          ],
        ),
      ),
    );
  }
  (String, Color) _statusInfo(AssessmentStatus status) {
    return switch (status) {
      AssessmentStatus.published => ('Aktif', AppColors.success),
      AssessmentStatus.draft => ('Draf', AppColors.accent),
      AssessmentStatus.closed => ('Ditutup', AppColors.textSecondary),
    };
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }
}

class _StatisticCard extends StatelessWidget {
  const _StatisticCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.11),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 19),
          ),
          const SizedBox(height: 9),
          Text(value, style: heading(21, color: color)),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: body(10, color: AppColors.textSecondary, weight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _StatusLabel extends StatelessWidget {
  const _StatusLabel({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: body(10, color: color, weight: FontWeight.w800),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 15,
          color: AppColors.primary.withValues(alpha: 0.85),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: body(
            11,
            color: AppColors.textSecondary,
            weight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}









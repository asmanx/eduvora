import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../data/repositories/assessment_demo_repository.dart';
import '../../data/repositories/student_assessment_submission_repository.dart';
import '../../../assessment/data/models/assessment_item.dart';
import '../../../classes/presentation/widgets/class_page.dart';

enum _StudentAssessmentFilter { all, pending, completed, closed }

enum _StudentAssessmentStatus { pending, completed, closed }

class StudentAssessmentListScreen extends StatefulWidget {
  const StudentAssessmentListScreen({
    super.key,
    required this.classId,
    required this.studentUsername,
    this.embedded = false,
  });

  final String classId;
  final String studentUsername;
  final bool embedded;

  @override
  State<StudentAssessmentListScreen> createState() =>
      _StudentAssessmentListScreenState();
}

class _StudentAssessmentListScreenState
    extends State<StudentAssessmentListScreen> {
  _StudentAssessmentFilter _filter = _StudentAssessmentFilter.all;

  _StudentAssessmentStatus _statusFor(AssessmentItem item) {
    if (StudentAssessmentSubmissionRepository.hasSubmission(
      item.id,
      widget.studentUsername,
    )) {
      return _StudentAssessmentStatus.completed;
    }

    if (item.status == AssessmentStatus.closed) {
      return _StudentAssessmentStatus.closed;
    }

    return _StudentAssessmentStatus.pending;
  }

  List<AssessmentItem> get _assessments {
    final published = AssessmentDemoRepository.getAssessments(widget.classId)
        .where((item) => item.status != AssessmentStatus.draft)
        .toList();

    if (_filter == _StudentAssessmentFilter.pending) {
      return published
          .where((item) => _statusFor(item) == _StudentAssessmentStatus.pending)
          .toList();
    }

    if (_filter == _StudentAssessmentFilter.completed) {
      return published
          .where(
            (item) => _statusFor(item) == _StudentAssessmentStatus.completed,
          )
          .toList();
    }

    if (_filter == _StudentAssessmentFilter.closed) {
      return published
          .where((item) => _statusFor(item) == _StudentAssessmentStatus.closed)
          .toList();
    }

    return published;
  }

  int get _pendingCount =>
      AssessmentDemoRepository.getAssessments(widget.classId)
          .where(
            (item) =>
                item.status != AssessmentStatus.draft &&
                _statusFor(item) == _StudentAssessmentStatus.pending,
          )
          .length;

  int get _completedCount =>
      AssessmentDemoRepository.getAssessments(widget.classId)
          .where(
            (item) =>
                item.status != AssessmentStatus.draft &&
                _statusFor(item) == _StudentAssessmentStatus.completed,
          )
          .length;

  int get _closedCount =>
      AssessmentDemoRepository.getAssessments(widget.classId)
          .where(
            (item) =>
                item.status != AssessmentStatus.draft &&
                _statusFor(item) == _StudentAssessmentStatus.closed,
          )
          .length;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!widget.embedded) ...[_buildHeader(), const SizedBox(height: 20)],
        _buildSummary(),
        const SizedBox(height: 24),
        Text('Daftar Assessment', style: heading(18)),
        const SizedBox(height: 12),
        _buildFilters(),
        const SizedBox(height: 16),
        if (_assessments.isEmpty)
          _buildEmptyState()
        else
          ..._assessments.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _AssessmentCard(
                item: item,
                classId: widget.classId,
                status: _statusFor(item),
                studentUsername: widget.studentUsername,
                onRefresh: () => setState(() {}),
              ),
            ),
          ),
        const SizedBox(height: 8),
        _buildDemoInformation(),
      ],
    );

    if (widget.embedded) return content;

    return ClassPage(title: 'Assessment', child: content);
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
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
          const Icon(Icons.assignment_rounded, color: Colors.white, size: 30),
          const SizedBox(height: 14),
          Text('Uji pemahamanmu!', style: heading(21, color: Colors.white)),
          const SizedBox(height: 7),
          Text(
            'Kerjakan Assessment dari guru dan pantau '
            'perkembangan hasil belajarmu.',
            style: body(13, color: Colors.white.withValues(alpha: 0.92)),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    return Row(
      children: [
        Expanded(
          child: _SummaryItem(
            label: 'Belum dikerjakan',
            value: '$_pendingCount',
            icon: Icons.pending_actions_rounded,
            color: AppColors.accent,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryItem(
            label: 'Dikumpulkan',
            value: '$_completedCount',
            icon: Icons.check_circle_outline_rounded,
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryItem(
            label: 'Ditutup',
            value: '$_closedCount',
            icon: Icons.lock_outline_rounded,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterChip(
            label: 'Semua',
            selected: _filter == _StudentAssessmentFilter.all,
            onTap: () => _setFilter(_StudentAssessmentFilter.all),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Belum Dikerjakan',
            selected: _filter == _StudentAssessmentFilter.pending,
            onTap: () => _setFilter(_StudentAssessmentFilter.pending),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Selesai',
            selected: _filter == _StudentAssessmentFilter.completed,
            onTap: () => _setFilter(_StudentAssessmentFilter.completed),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Ditutup',
            selected: _filter == _StudentAssessmentFilter.closed,
            onTap: () => _setFilter(_StudentAssessmentFilter.closed),
          ),
        ],
      ),
    );
  }

  void _setFilter(_StudentAssessmentFilter value) {
    setState(() => _filter = value);
  }

  Widget _buildEmptyState() {
    return AppCard(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            children: [
              Icon(
                Icons.assignment_outlined,
                size: 42,
                color: AppColors.textSecondary.withValues(alpha: 0.6),
              ),
              const SizedBox(height: 12),
              Text('Belum ada Assessment', style: heading(16)),
              const SizedBox(height: 5),
              Text(
                'Assessment dengan filter ini belum tersedia.',
                textAlign: TextAlign.center,
                style: body(13, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDemoInformation() {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 17,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Data Assessment pada halaman ini masih berupa '
              'data demonstrasi.',
              style: body(11.5, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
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
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 12),
          Text(value, style: heading(23)),
          const SizedBox(height: 3),
          Text(label, style: body(11.5, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : Colors.white,
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: body(
              12,
              color: selected ? Colors.white : AppColors.textSecondary,
              weight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _AssessmentCard extends StatelessWidget {
  const _AssessmentCard({
    required this.item,
    required this.status,
    required this.classId,
    required this.studentUsername,
    required this.onRefresh,
  });

  final AssessmentItem item;
  final _StudentAssessmentStatus status;
  final String classId;
  final String studentUsername;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final submission = StudentAssessmentSubmissionRepository.getSubmission(
      item.id,
      studentUsername,
    );

    final statusLabel = switch (status) {
      _StudentAssessmentStatus.pending => 'Belum dikerjakan',
      _StudentAssessmentStatus.completed =>
        item.isAssignment
            ? (submission?.assignmentGraded == true
                  ? 'Sudah dinilai'
                  : 'Sudah dikumpulkan')
            : 'Selesai',
      _StudentAssessmentStatus.closed => 'Ditutup',
    };

    final statusColor = switch (status) {
      _StudentAssessmentStatus.pending => AppColors.accent,
      _StudentAssessmentStatus.completed => AppColors.success,
      _StudentAssessmentStatus.closed => AppColors.textSecondary,
    };

    final actionLabel = switch (status) {
      _StudentAssessmentStatus.pending =>
        item.isAssignment ? 'Kerjakan Tugas' : 'Mulai Kuis',
      _StudentAssessmentStatus.completed =>
        item.isAssignment
            ? (submission?.assignmentGraded == true
                  ? 'Lihat Penilaian'
                  : 'Lihat Pengumpulan')
            : 'Lihat Hasil',
      _StudentAssessmentStatus.closed => 'Assessment Ditutup',
    };

    return AppCard(
      padding: const EdgeInsets.all(17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.title, style: heading(16)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      item.isAssignment
                          ? Icons.assignment_outlined
                          : Icons.quiz_outlined,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      item.isAssignment ? 'Tugas Pengumpulan' : 'Ujian / Kuis',
                      style: body(
                        10.5,
                        color: AppColors.primary,
                        weight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusLabel,
                  style: body(
                    10.5,
                    color: statusColor,
                    weight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: body(12.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 10,
            children: [
              if (item.isAssignment) ...[
                _InfoItem(
                  icon: Icons.stars_outlined,
                  label: '${item.assignmentPoints} poin',
                ),
                _InfoItem(
                  icon: Icons.attach_file_rounded,
                  label: '${item.attachments.length} lampiran',
                ),
              ] else ...[
                _InfoItem(
                  icon: Icons.quiz_outlined,
                  label: '${item.questionCount} soal',
                ),
                _InfoItem(
                  icon: Icons.timer_outlined,
                  label: '${item.durationMinutes} menit',
                ),
                _InfoItem(
                  icon: Icons.replay_rounded,
                  label: '${item.attemptLimit} kesempatan',
                ),
              ],
              _InfoItem(
                icon: Icons.calendar_today_outlined,
                label: item.dueDate == null
                    ? 'Tanpa tenggat'
                    : 'Tenggat ${_formatDate(item.dueDate!)}',
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              onPressed: status == _StudentAssessmentStatus.closed
                  ? null
                  : () async {
                      final result = await context.push<bool>(
                        RouteNames.classAssessmentDetail(classId, item.id),
                      );

                      if (result == true && context.mounted) {
                        onRefresh();

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              item.isAssignment
                                  ? 'Tugas berhasil dikumpulkan.'
                                  : 'Assessment berhasil dikumpulkan.',
                            ),
                          ),
                        );
                      }
                    },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                actionLabel,
                style: body(12.5, weight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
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
        Icon(icon, size: 15, color: AppColors.textSecondary),
        const SizedBox(width: 5),
        Text(label, style: body(11.5, color: AppColors.textSecondary)),
      ],
    );
  }
}

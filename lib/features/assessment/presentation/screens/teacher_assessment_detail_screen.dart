import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../features/classes/presentation/widgets/class_page.dart';
import '../../../../features/classes/data/models/class_room.dart';
import '../../../../features/classes/presentation/classes_scope.dart';
import '../../data/models/assessment_item.dart';
import '../../data/repositories/assessment_demo_repository.dart';
import '../../data/models/student_assessment_submission.dart';
import '../../data/repositories/student_assessment_submission_repository.dart';
import 'teacher_assessment_submission_detail_screen.dart';

class TeacherAssessmentDetailScreen extends StatefulWidget {
  const TeacherAssessmentDetailScreen({
    super.key,
    required this.classId,
    required this.assessmentId,
  });

  final String classId;
  final String assessmentId;

  @override
  State<TeacherAssessmentDetailScreen> createState() =>
      _TeacherAssessmentDetailScreenState();
}

class _TeacherAssessmentDetailScreenState
    extends State<TeacherAssessmentDetailScreen> {
  late Future<ClassDetail> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void didUpdateWidget(covariant TeacherAssessmentDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.classId != widget.classId) {
      _future = _load();
    }
  }

  Future<ClassDetail> _load() =>
      ClassesScope.read(context).detail(widget.classId);

  void _retry() {
    setState(() {
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = AssessmentDemoRepository.getAssessments(widget.classId);
    AssessmentItem? assessment;

    for (final item in items) {
      if (item.id == widget.assessmentId) {
        assessment = item;
        break;
      }
    }

    if (assessment == null) {
      return const ClassPage(
        title: 'Detail Assessment',
        child: AppCard(child: Text('Assessment tidak ditemukan.')),
      );
    }

    final item = assessment;

    return ClassPage(
      title: 'Detail Assessment',
      child: FutureBuilder<ClassDetail>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const AppCard(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
            );
          }

          if (snapshot.hasError) {
            return AppCard(
              child: Column(
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: AppColors.accent,
                    size: 32,
                  ),
                  const SizedBox(height: 10),
                  const Text('Daftar siswa gagal dimuat.'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _retry,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final students = snapshot.data?.students;

          if (students == null) {
            return const AppCard(
              child: Text(
                'Daftar siswa kelas tidak tersedia. '
                'Silakan muat ulang detail kelas.',
              ),
            );
          }

          final submissions =
              StudentAssessmentSubmissionRepository.getSubmissions(item.id);

          final submissionsByUsername = {
            for (final submission in submissions)
              submission.studentUsername: submission,
          };

          final submissionCount = students
              .where(
                (student) =>
                    submissionsByUsername.containsKey(student.username),
              )
              .length;

          final participantCount = students.length;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _AssessmentHeader(item: item, participantCount: participantCount),
              const SizedBox(height: 18),
              if (item.isAssignment) ...[
                _AssignmentInfoCard(item: item),
                const SizedBox(height: 18),
              ],
              _SectionTitle(
                title: 'Ringkasan Pengerjaan',
                subtitle: 'Pantau aktivitas peserta Assessment.',
              ),
              const SizedBox(height: 10),
              _SummaryGrid(
                item: item,
                participantCount: participantCount,
                submissionCount: submissionCount,
              ),
              const SizedBox(height: 18),
              _ProgressCard(
                item: item,
                participantCount: participantCount,
                submissionCount: submissionCount,
              ),
              const SizedBox(height: 22),
              _SectionTitle(
                title: 'Daftar Siswa',
                subtitle: 'Status dan hasil pengerjaan peserta.',
              ),
              const SizedBox(height: 10),
              _StudentList(
                item: item,
                students: students,
                submissions: submissions,
                onGradingComplete: () {
                  if (!mounted) return;
                  setState(() {});
                },
              ),
              if (item.isQuiz) ...[
                const SizedBox(height: 22),
                _SectionTitle(
                  title: 'Struktur Soal',
                  subtitle: 'Ringkasan komposisi soal Assessment.',
                ),
                const SizedBox(height: 10),
                _QuestionSummary(item: item),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _AssessmentHeader extends StatelessWidget {
  const _AssessmentHeader({required this.item, required this.participantCount});

  final AssessmentItem item;
  final int participantCount;

  @override
  Widget build(BuildContext context) {
    final status = switch (item.status) {
      AssessmentStatus.published => ('Aktif', AppColors.success),
      AssessmentStatus.draft => ('Draf', AppColors.accent),
      AssessmentStatus.closed => ('Ditutup', AppColors.textSecondary),
    };

    return Container(
      width: double.infinity,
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
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.18),
                  ),
                ),
                child: Icon(
                  item.isQuiz ? Icons.quiz_rounded : Icons.upload_file_rounded,
                  color: Colors.white,
                  size: 25,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.15),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: status.$2,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      status.$1,
                      style: body(
                        11,
                        color: Colors.white,
                        weight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(item.title, style: heading(21, color: Colors.white)),
          const SizedBox(height: 7),
          Text(
            item.description,
            style: body(12, color: Colors.white.withValues(alpha: 0.9)),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 18,
            runSpacing: 10,
            children: [
              if (item.isQuiz) ...[
                _HeaderInfo(
                  icon: Icons.help_outline_rounded,
                  text: '${item.questionCount} soal',
                ),
                _HeaderInfo(
                  icon: Icons.schedule_rounded,
                  text: '${item.durationMinutes} menit',
                ),
              ] else ...[
                _HeaderInfo(
                  icon: Icons.grade_outlined,
                  text: '${item.assignmentPoints} poin maksimal',
                ),
                _HeaderInfo(
                  icon: Icons.attach_file_rounded,
                  text: '${item.attachments.length} lampiran',
                ),
              ],
              _HeaderInfo(
                icon: Icons.people_outline_rounded,
                text: '$participantCount siswa',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AssignmentInfoCard extends StatelessWidget {
  const _AssignmentInfoCard({required this.item});

  final AssessmentItem item;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.assignment_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(child: Text('Informasi Tugas', style: heading(15))),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${item.assignmentPoints} poin',
                  style: body(
                    10,
                    color: AppColors.primary,
                    weight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Instruksi Pengerjaan',
            style: body(
              11,
              color: AppColors.textSecondary,
              weight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              item.instruction.trim().isEmpty
                  ? 'Belum ada instruksi tambahan.'
                  : item.instruction,
              style: body(12),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.event_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    item.dueDate == null
                        ? 'Tidak ada tenggat pengumpulan'
                        : 'Tenggat: ${_formatDueDate(item.dueDate!)}',
                    style: body(
                      11,
                      color: AppColors.textPrimary,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (item.attachments.isNotEmpty) ...[
            const SizedBox(height: 18),
            Row(
              children: [
                const Icon(
                  Icons.attach_file_rounded,
                  size: 17,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 7),
                Text(
                  'Lampiran Tugas',
                  style: body(12, weight: FontWeight.w800),
                ),
                const SizedBox(width: 7),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${item.attachments.length}',
                    style: body(
                      10,
                      color: AppColors.primary,
                      weight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final attachment in item.attachments) ...[
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.09),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.insert_drive_file_outlined,
                        color: AppColors.primary,
                        size: 19,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        attachment.name,
                        style: body(11, weight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      attachment.extension.toUpperCase(),
                      style: body(
                        9,
                        color: AppColors.textSecondary,
                        weight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 7),
            ],
          ],
        ],
      ),
    );
  }

  String _formatDueDate(DateTime date) {
    String two(int value) => value.toString().padLeft(2, '0');

    return '${two(date.day)}/${two(date.month)}/${date.year} '
        '${two(date.hour)}:${two(date.minute)}';
  }
}

class _HeaderInfo extends StatelessWidget {
  const _HeaderInfo({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white.withValues(alpha: 0.95)),
          const SizedBox(width: 6),
          Text(
            text,
            style: body(10.5, color: Colors.white, weight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: heading(17)),
        const SizedBox(height: 3),
        Text(subtitle, style: body(11.5, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({
    required this.item,
    required this.participantCount,
    required this.submissionCount,
  });

  final AssessmentItem item;
  final int participantCount;
  final int submissionCount;

  @override
  Widget build(BuildContext context) {
    final pending = (participantCount - submissionCount).clamp(
      0,
      participantCount,
    );

    final metrics = [
      _MetricData(
        label: 'Total Peserta',
        value: '$participantCount',
        icon: Icons.people_outline_rounded,
        color: AppColors.primary,
      ),
      _MetricData(
        label: 'Mengumpulkan',
        value: '$submissionCount',
        icon: Icons.check_circle_outline_rounded,
        color: AppColors.success,
      ),
      _MetricData(
        label: 'Belum Selesai',
        value: '$pending',
        icon: Icons.hourglass_empty_rounded,
        color: AppColors.accent,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth >= 520
            ? (constraints.maxWidth - 20) / 3
            : constraints.maxWidth;

        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: metrics.map((metric) {
            return SizedBox(
              width: width,
              child: AppCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(metric.icon, color: metric.color, size: 21),
                    const SizedBox(height: 10),
                    Text(metric.value, style: heading(23)),
                    const SizedBox(height: 3),
                    Text(
                      metric.label,
                      style: body(10.5, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _MetricData {
  const _MetricData({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.item,
    required this.participantCount,
    required this.submissionCount,
  });

  final AssessmentItem item;
  final int participantCount;
  final int submissionCount;

  @override
  Widget build(BuildContext context) {
    final rate = participantCount == 0
        ? 0.0
        : (submissionCount / participantCount).clamp(0.0, 1.0);

    final progressColor = rate == 0
        ? AppColors.textSecondary
        : rate >= 1
        ? AppColors.success
        : AppColors.primary;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: progressColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  Icons.trending_up_rounded,
                  color: progressColor,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text('Progres Pengumpulan', style: heading(14))),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: progressColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${(rate * 100).round()}%',
                  style: body(
                    12,
                    color: progressColor,
                    weight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: rate,
              minHeight: 9,
              backgroundColor: AppColors.surface,
              color: progressColor,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            '$submissionCount dari $participantCount siswa telah mengumpulkan jawaban.',
            style: body(11, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _StudentList extends StatelessWidget {
  const _StudentList({
    required this.item,
    required this.students,
    required this.submissions,
    required this.onGradingComplete,
  });

  final AssessmentItem item;
  final List<ClassStudent> students;
  final List<StudentAssessmentSubmission> submissions;
  final VoidCallback onGradingComplete;

  @override
  Widget build(BuildContext context) {
    final submissionsByUsername = {
      for (final submission in submissions)
        submission.studentUsername: submission,
    };

    if (students.isEmpty) {
      return AppCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              Icons.people_outline_rounded,
              size: 34,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 10),
            Text(
              'Belum Ada Siswa',
              style: body(13, weight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 5),
            Text(
              'Belum ada siswa yang tergabung dalam kelas ini.',
              style: body(11, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          for (var index = 0; index < students.length; index++) ...[
            if (index > 0) const Divider(height: 18, color: AppColors.border),
            _StudentRow(
              student: students[index],
              submission: submissionsByUsername[students[index].username],
              item: item,
              onGradingComplete: onGradingComplete,
            ),
          ],
        ],
      ),
    );
  }
}

class _StudentRow extends StatelessWidget {
  const _StudentRow({
    required this.student,
    required this.submission,
    required this.item,
    required this.onGradingComplete,
  });

  final ClassStudent student;
  final StudentAssessmentSubmission? submission;
  final AssessmentItem item;
  final VoidCallback onGradingComplete;

  @override
  Widget build(BuildContext context) {
    final isAssignment = item.isAssignment;
    final hasSubmitted = submission != null;

    final completed =
        hasSubmitted &&
        (isAssignment
            ? submission!.assignmentGraded
            : submission!.essayPendingCount == 0);

    final score = !hasSubmitted
        ? null
        : isAssignment
        ? submission!.assignmentScore
        : (submission!.maximumPoints > 0
              ? submission!.multipleChoiceScore.round()
              : null);

    final scoreLabel = score == null
        ? null
        : isAssignment
        ? '$score/${item.assignmentPoints}'
        : '$score/100';

    final canOpenGrading =
        hasSubmitted &&
        (isAssignment ||
            item.questions.any((question) {
              return question.type == AssessmentQuestionType.essay &&
                  (submission!.essayAnswers[question.id] ?? '')
                      .trim()
                      .isNotEmpty;
            }));

    final studentName = student.displayName.trim();
    final displayName = studentName.isEmpty ? student.username : studentName;

    final statusLabel = !hasSubmitted
        ? 'Belum Mengumpulkan'
        : isAssignment
        ? (submission!.assignmentGraded
              ? 'Sudah dinilai'
              : 'Menunggu penilaian tugas')
        : (submission!.essayPendingCount > 0
              ? 'Menunggu penilaian esai'
              : 'Selesai');

    final statusColor = !hasSubmitted
        ? AppColors.accent
        : completed
        ? AppColors.success
        : AppColors.accent;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: canOpenGrading
            ? () async {
                final result = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    builder: (_) => TeacherAssessmentSubmissionDetailScreen(
                      assessmentId: item.id,
                      studentUsername: submission!.studentUsername,
                    ),
                  ),
                );

                if (result == true) {
                  onGradingComplete();
                }
              }
            : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.primary.withValues(alpha: 0.10),
                child: Text(
                  displayName.isEmpty
                      ? '?'
                      : displayName.substring(0, 1).toUpperCase(),
                  style: body(
                    14,
                    color: AppColors.primary,
                    weight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: body(13, weight: FontWeight.w800),
                    ),
                    const SizedBox(height: 3),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            !hasSubmitted
                                ? Icons.pending_actions_rounded
                                : completed
                                ? Icons.check_circle_outline_rounded
                                : Icons.schedule_rounded,
                            size: 12,
                            color: statusColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            statusLabel,
                            style: body(
                              9,
                              color: statusColor,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (canOpenGrading)
                      Text(
                        isAssignment
                            ? 'Ketuk untuk memeriksa dan menilai tugas'
                            : 'Ketuk untuk melihat jawaban esai',
                        style: body(10, color: AppColors.primary),
                      ),
                  ],
                ),
              ),
              if (scoreLabel != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    scoreLabel,
                    style: body(
                      11,
                      color: AppColors.primary,
                      weight: FontWeight.w800,
                    ),
                  ),
                )
              else
                const Icon(
                  Icons.remove_rounded,
                  color: AppColors.textSecondary,
                  size: 18,
                ),
              if (canOpenGrading) ...[
                const SizedBox(width: 5),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _QuestionSummary extends StatelessWidget {
  const _QuestionSummary({required this.item});

  final AssessmentItem item;

  @override
  Widget build(BuildContext context) {
    final multipleChoice = item.questions
        .where(
          (question) => question.type == AssessmentQuestionType.multipleChoice,
        )
        .length;

    final essay = item.questions
        .where((question) => question.type == AssessmentQuestionType.essay)
        .length;

    if (item.questions.isEmpty) {
      return AppCard(
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.quiz_outlined, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Detail struktur soal belum tersedia.',
                style: body(11, color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Komposisi Soal', style: heading(14))),
              Text(
                '${item.questions.length} soal',
                style: body(
                  11,
                  color: AppColors.primary,
                  weight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          _QuestionTypeRow(
            icon: Icons.radio_button_checked_rounded,
            title: 'Pilihan Ganda',
            count: multipleChoice,
          ),
          const Divider(height: 22, color: AppColors.border),
          _QuestionTypeRow(
            icon: Icons.short_text_rounded,
            title: 'Esai',
            count: essay,
          ),
        ],
      ),
    );
  }
}

class _QuestionTypeRow extends StatelessWidget {
  const _QuestionTypeRow({
    required this.icon,
    required this.title,
    required this.count,
  });

  final IconData icon;
  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(title, style: body(12, weight: FontWeight.w700)),
        ),
        Text('$count soal', style: body(12, weight: FontWeight.w800)),
      ],
    );
  }
}

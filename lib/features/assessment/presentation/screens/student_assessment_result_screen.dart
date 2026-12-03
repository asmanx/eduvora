import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../classes/presentation/widgets/class_page.dart';
import '../../data/models/assessment_item.dart';
import '../../data/models/student_assessment_submission.dart';
import '../../data/repositories/assessment_demo_repository.dart';
import '../../data/repositories/student_assessment_submission_repository.dart';

class StudentAssessmentResultScreen extends StatelessWidget {
  const StudentAssessmentResultScreen({
    super.key,
    required this.classId,
    required this.assessmentId,
    required this.studentUsername,
  });

  final String classId;
  final String assessmentId;
  final String studentUsername;

  @override
  Widget build(BuildContext context) {
    final assessment = AssessmentDemoRepository.getAssessmentById(assessmentId);
    final submission = StudentAssessmentSubmissionRepository.getSubmission(
      assessmentId,
      studentUsername,
    );

    if (assessment == null || submission == null) {
      return const ClassPage(
        title: 'Hasil Assessment',
        child: AppCard(child: Text('Hasil Assessment belum tersedia.')),
      );
    }

    return ClassPage(
      title: 'Hasil Assessment',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ResultHeader(assessment: assessment, submission: submission),
          const SizedBox(height: 18),
          if (assessment.isAssignment) ...[
            const SizedBox(height: 18),
            _AssignmentResultContent(
              assessment: assessment,
              submission: submission,
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Tugas telah tersimpan pada data dummy lokal. '
                      'Nilai dan umpan balik akan muncul setelah guru '
                      'menyelesaikan penilaian.',
                      style: body(12, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            const SizedBox(height: 18),
            _ScoreCard(assessment: assessment, submission: submission),
            const SizedBox(height: 18),
            _AnswerSummary(assessment: assessment, submission: submission),
            const SizedBox(height: 18),
            if (submission.needsManualGrading)
              _PendingGradingCard(count: submission.essayPendingCount),
            if (submission.gradedEssayCount > 0) ...[
              const SizedBox(height: 18),
              _EssayReview(assessment: assessment, submission: submission),
            ],
            const SizedBox(height: 12),
            AppCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Hasil ini menggunakan data dummy lokal. '
                      'Nilai pilihan ganda dihitung otomatis, sedangkan '
                      'esai memerlukan penilaian guru.',
                      style: body(12, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ResultHeader extends StatelessWidget {
  const _ResultHeader({required this.assessment, required this.submission});

  final AssessmentItem assessment;
  final StudentAssessmentSubmission submission;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFF887DEB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.task_alt_rounded, color: Colors.white, size: 32),
          const SizedBox(height: 14),
          Text(
            assessment.isAssignment
                ? 'Tugas berhasil dikumpulkan'
                : 'Assessment dikumpulkan',
            style: heading(19, color: Colors.white),
          ),
          const SizedBox(height: 6),
          Text(
            assessment.title,
            style: body(13, color: Colors.white.withValues(alpha: 0.9)),
          ),
          const SizedBox(height: 14),
          Text(
            'Dikumpulkan: ${_formatDateTime(submission.submittedAt)}',
            style: body(11, color: Colors.white.withValues(alpha: 0.85)),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime date) {
    String twoDigits(int value) => value.toString().padLeft(2, '0');

    return '${twoDigits(date.day)}/${twoDigits(date.month)}/${date.year} '
        '${twoDigits(date.hour)}:${twoDigits(date.minute)}';
  }
}

class _AssignmentResultContent extends StatelessWidget {
  const _AssignmentResultContent({
    required this.assessment,
    required this.submission,
  });

  final AssessmentItem assessment;
  final StudentAssessmentSubmission submission;

  @override
  Widget build(BuildContext context) {
    final isGraded = submission.assignmentGraded;
    final response = submission.assignmentResponseText.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Informasi tugas', style: heading(15)),
              const SizedBox(height: 12),
              Text(
                assessment.instruction.trim().isEmpty
                    ? 'Tidak ada instruksi tambahan.'
                    : assessment.instruction,
                style: body(13),
              ),
              const Divider(height: 24),
              _SummaryRow(
                label: 'Status pengumpulan',
                value: 'Sudah dikumpulkan',
              ),
              _SummaryRow(
                label: 'Batas nilai',
                value: '${assessment.assignmentPoints} poin',
              ),
              _SummaryRow(
                label: 'Status penilaian',
                value: isGraded ? 'Sudah dinilai' : 'Menunggu penilaian',
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Jawaban kamu', style: heading(15)),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  response.isEmpty
                      ? 'Tidak ada jawaban teks yang dikumpulkan.'
                      : response,
                  style: body(13),
                ),
              ),
            ],
          ),
        ),
        if (submission.assignmentAttachments.isNotEmpty) ...[
          const SizedBox(height: 18),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Lampiran yang dikumpulkan', style: heading(15)),
                const SizedBox(height: 12),
                for (final attachment in submission.assignmentAttachments)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.attach_file_rounded,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                attachment.name,
                                style: body(12, weight: FontWeight.w800),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${attachment.extension.toUpperCase()} • '
                                '${(attachment.sizeBytes / 1024).toStringAsFixed(1)} KB',
                                style: body(
                                  11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    isGraded
                        ? Icons.verified_rounded
                        : Icons.hourglass_top_rounded,
                    color: isGraded
                        ? AppColors.success
                        : AppColors.accent,
                    size: 21,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      isGraded
                          ? 'Tugas sudah dinilai'
                          : 'Menunggu penilaian guru',
                      style: heading(15),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (isGraded) ...[
                Text('Nilai tugas', style: body(12)),
                const SizedBox(height: 5),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${submission.assignmentScore ?? 0}',
                      style: heading(36, color: AppColors.success),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 5, bottom: 6),
                      child: Text(
                        '/ ${assessment.assignmentPoints} poin',
                        style: body(12, color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
                if (submission.assignmentFeedback.trim().isNotEmpty) ...[
                  const Divider(height: 26),
                  Text('Umpan balik guru', style: heading(13)),
                  const SizedBox(height: 8),
                  Text(
                    submission.assignmentFeedback,
                    style: body(13),
                  ),
                ],
              ] else
                Text(
                  'Guru belum menyelesaikan penilaian tugas ini. '
                  'Nilai dan umpan balik akan ditampilkan di sini setelah '
                  'penilaian selesai.',
                  style: body(12, color: AppColors.textSecondary),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.assessment, required this.submission});

  final AssessmentItem assessment;
  final StudentAssessmentSubmission submission;

  @override
  Widget build(BuildContext context) {
    final hasScoredQuestions = submission.maximumPoints > 0;

    final totalPossiblePoints = assessment.questions.fold<int>(
      0,
      (total, question) => total + question.points,
    );

    final totalEarnedPoints =
        submission.earnedPoints + submission.essayEarnedPoints;

    final canShowFinalScore =
        submission.essayPendingCount == 0 && totalPossiblePoints > 0;

    final finalScore = canShowFinalScore
        ? totalEarnedPoints / totalPossiblePoints * 100
        : 0.0;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Nilai pilihan ganda', style: heading(15)),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                hasScoredQuestions
                    ? submission.multipleChoiceScore.toStringAsFixed(0)
                    : 'Belum tersedia',
                style: heading(30, color: AppColors.primary),
              ),
              if (hasScoredQuestions)
                Padding(
                  padding: const EdgeInsets.only(bottom: 5, left: 5),
                  child: Text(
                    '/ 100',
                    style: body(12, color: AppColors.textSecondary),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${submission.correctAnswerCount} jawaban benar dari '
            '${submission.gradedQuestionCount} soal pilihan ganda yang dinilai.',
            style: body(12, color: AppColors.textSecondary),
          ),
          if (canShowFinalScore) ...[
            const Divider(height: 28),
            Text('Nilai akhir', style: heading(15)),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  finalScore.toStringAsFixed(0),
                  style: heading(38, color: AppColors.success),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 7, left: 5),
                  child: Text(
                    '/ 100',
                    style: body(12, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '$totalEarnedPoints dari $totalPossiblePoints poin',
              style: body(12, color: AppColors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

class _AnswerSummary extends StatelessWidget {
  const _AnswerSummary({required this.assessment, required this.submission});

  final AssessmentItem assessment;
  final StudentAssessmentSubmission submission;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Ringkasan pengerjaan', style: heading(15)),
          const SizedBox(height: 16),
          _SummaryRow(
            label: 'Total soal',
            value: '${assessment.questions.length}',
          ),
          _SummaryRow(
            label: 'Soal dijawab',
            value: '${submission.answeredQuestionCount}',
          ),
          _SummaryRow(
            label: 'Pilihan ganda benar',
            value: '${submission.correctAnswerCount}',
          ),
          _SummaryRow(
            label: 'Esai menunggu penilaian',
            value: '${submission.essayPendingCount}',
          ),
          _SummaryRow(
            label: 'Poin pilihan ganda',
            value:
                '${submission.earnedPoints} / '
                '${submission.maximumPoints}',
          ),
          _SummaryRow(
            label: 'Poin esai',
            value: '${submission.essayEarnedPoints}',
          ),
          _SummaryRow(
            label: 'Esai sudah dinilai',
            value: '${submission.gradedEssayCount}',
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: body(12, color: AppColors.textSecondary)),
          ),
          Text(value, style: body(12, weight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _EssayReview extends StatelessWidget {
  const _EssayReview({required this.assessment, required this.submission});

  final AssessmentItem assessment;
  final StudentAssessmentSubmission submission;

  @override
  Widget build(BuildContext context) {
    final reviewedQuestions = assessment.questions.where((question) {
      return question.type == AssessmentQuestionType.essay &&
          submission.essayScores.containsKey(question.id);
    }).toList();

    if (reviewedQuestions.isEmpty) {
      return const SizedBox.shrink();
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Hasil penilaian esai', style: heading(15)),
          const SizedBox(height: 14),
          for (var index = 0; index < reviewedQuestions.length; index++) ...[
            if (index > 0) const Divider(height: 24),
            _buildReviewedQuestion(reviewedQuestions[index]),
          ],
        ],
      ),
    );
  }

  Widget _buildReviewedQuestion(AssessmentQuestion question) {
    final score = submission.essayScores[question.id] ?? 0;
    final answer = submission.essayAnswers[question.id] ?? '';
    final feedback = submission.essayFeedback[question.id] ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(question.prompt, style: body(13, weight: FontWeight.w800)),
        const SizedBox(height: 10),
        Text('Jawaban kamu', style: body(11, color: AppColors.textSecondary)),
        const SizedBox(height: 5),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            answer.isEmpty ? 'Tidak ada jawaban.' : answer,
            style: body(12),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(
              Icons.check_circle_outline_rounded,
              color: AppColors.success,
              size: 18,
            ),
            const SizedBox(width: 7),
            Text(
              'Nilai: $score / ${question.points}',
              style: body(
                13,
                color: AppColors.success,
                weight: FontWeight.w800,
              ),
            ),
          ],
        ),
        if (feedback.trim().isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            'Umpan balik guru',
            style: body(11, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 5),
          Text(feedback, style: body(12)),
        ],
      ],
    );
  }
}

class _PendingGradingCard extends StatelessWidget {
  const _PendingGradingCard({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.hourglass_top_rounded,
            color: AppColors.accent,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Menunggu penilaian guru', style: heading(14)),
                const SizedBox(height: 5),
                Text(
                  '$count jawaban esai menunggu diperiksa oleh guru. '
                  'Nilai akhir belum tersedia.',
                  style: body(12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


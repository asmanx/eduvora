import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../classes/presentation/widgets/class_page.dart';
import '../../data/models/assessment_item.dart';
import '../../data/models/student_assessment_submission.dart';
import '../../data/repositories/assessment_demo_repository.dart';
import '../../data/repositories/student_assessment_submission_repository.dart';

class TeacherAssessmentSubmissionDetailScreen extends StatefulWidget {
  const TeacherAssessmentSubmissionDetailScreen({
    super.key,
    required this.assessmentId,
    required this.studentUsername,
  });

  final String assessmentId;
  final String studentUsername;

  @override
  State<TeacherAssessmentSubmissionDetailScreen> createState() =>
      _TeacherAssessmentSubmissionDetailScreenState();
}

class _TeacherAssessmentSubmissionDetailScreenState
    extends State<TeacherAssessmentSubmissionDetailScreen> {
  AssessmentItem? _assessment;
  StudentAssessmentSubmission? _submission;

  final Map<String, TextEditingController> _scoreControllers = {};
  final Map<String, TextEditingController> _feedbackControllers = {};

  final TextEditingController _assignmentScoreController =
      TextEditingController();
  final TextEditingController _assignmentFeedbackController =
      TextEditingController();

  bool _isSaving = false;

  List<AssessmentQuestion> get _answeredEssayQuestions {
    final assessment = _assessment;
    final submission = _submission;

    if (assessment == null || submission == null) return [];

    return assessment.questions.where((question) {
      return question.type == AssessmentQuestionType.essay &&
          (submission.essayAnswers[question.id] ?? '').trim().isNotEmpty;
    }).toList();
  }

  @override
  void initState() {
    super.initState();

    _assessment = AssessmentDemoRepository.getAssessmentById(
      widget.assessmentId,
    );

    _submission = StudentAssessmentSubmissionRepository.getSubmission(
      widget.assessmentId,
      widget.studentUsername,
    );

    final submission = _submission;
    if (submission == null) return;

    if (_assessment?.isAssignment ?? false) {
      _assignmentScoreController.text =
          submission.assignmentScore?.toString() ?? '';
      _assignmentFeedbackController.text = submission.assignmentFeedback;
      return;
    }

    for (final question in _assessment?.questions ?? <AssessmentQuestion>[]) {
      if (question.type != AssessmentQuestionType.essay) continue;

      _scoreControllers[question.id] = TextEditingController(
        text: submission.essayScores[question.id]?.toString() ?? '',
      );

      _feedbackControllers[question.id] = TextEditingController(
        text: submission.essayFeedback[question.id] ?? '',
      );
    }
  }

  @override
  void dispose() {
    for (final controller in _scoreControllers.values) {
      controller.dispose();
    }

    for (final controller in _feedbackControllers.values) {
      controller.dispose();
    }

    _assignmentScoreController.dispose();
    _assignmentFeedbackController.dispose();

    super.dispose();
  }

  Future<void> _saveGrades() async {
    final assessment = _assessment;
    final submission = _submission;

    if (assessment == null || submission == null) return;

    final scores = <String, int>{};

    for (final question in _answeredEssayQuestions) {
      final rawScore = _scoreControllers[question.id]?.text.trim() ?? '';
      final score = int.tryParse(rawScore);

      if (score == null || score < 0 || score > question.points) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Nilai soal harus diisi antara 0 sampai ${question.points} poin.',
            ),
          ),
        );
        return;
      }

      scores[question.id] = score;
    }

    setState(() => _isSaving = true);

    try {
      for (final question in _answeredEssayQuestions) {
        StudentAssessmentSubmissionRepository.gradeEssay(
          assessment: assessment,
          studentUsername: submission.studentUsername,
          questionId: question.id,
          score: scores[question.id]!,
          feedback: _feedbackControllers[question.id]?.text ?? '',
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Penilaian esai berhasil disimpan.')),
      );

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      setState(() => _isSaving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan penilaian: $error')),
      );
    }
  }

  Future<void> _saveAssignmentGrade() async {
    final assessment = _assessment;
    final submission = _submission;

    if (assessment == null || submission == null) return;

    final score = int.tryParse(_assignmentScoreController.text.trim());

    if (score == null ||
        score < 0 ||
        score > assessment.assignmentPoints) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Nilai harus diisi antara 0 sampai '
            '${assessment.assignmentPoints} poin.',
          ),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final updatedSubmission =
          StudentAssessmentSubmissionRepository.gradeAssignment(
        assessment: assessment,
        studentUsername: submission.studentUsername,
        score: score,
        feedback: _assignmentFeedbackController.text,
      );

      if (!mounted) return;

      setState(() {
        _submission = updatedSubmission;
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Penilaian tugas berhasil disimpan.'),
        ),
      );

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      setState(() => _isSaving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan penilaian: $error')),
      );
    }
  }

  Widget _buildAssignmentGradingPage(
    AssessmentItem assessment,
    StudentAssessmentSubmission submission,
  ) {
    final attachments = submission.assignmentAttachments;

    return ClassPage(
      title: 'Penilaian Tugas',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StudentSubmissionHeader(
            assessment: assessment,
            submission: submission,
          ),
          const SizedBox(height: 20),
          Text('Instruksi Tugas', style: heading(17)),
          const SizedBox(height: 10),
          AppCard(
            child: Text(
              assessment.instruction.isEmpty
                  ? 'Tidak ada instruksi tambahan.'
                  : assessment.instruction,
              style: body(13),
            ),
          ),
          const SizedBox(height: 20),
          Text('Jawaban Siswa', style: heading(17)),
          const SizedBox(height: 10),
          AppCard(
            child: submission.assignmentResponseText.trim().isEmpty
                ? Text(
                    'Siswa tidak menyertakan jawaban teks.',
                    style: body(12, color: AppColors.textSecondary),
                  )
                : SelectableText(
                    submission.assignmentResponseText,
                    style: body(13),
                  ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text('Lampiran Siswa', style: heading(17)),
              ),
              Text(
                '${attachments.length} file',
                style: body(11, color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (attachments.isEmpty)
            AppCard(
              child: Text(
                'Tidak ada file yang dilampirkan.',
                style: body(12, color: AppColors.textSecondary),
              ),
            ),
          for (final attachment in attachments) ...[
            AppCard(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.insert_drive_file_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          attachment.name,
                          style: body(12, weight: FontWeight.w700),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${attachment.extension.toUpperCase()} • '
                          '${(attachment.sizeBytes / 1024).toStringAsFixed(1)} KB',
                          style: body(
                            10,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 16),
          Text('Penilaian Guru', style: heading(17)),
          const SizedBox(height: 5),
          Text(
            'Berikan nilai dan umpan balik berdasarkan hasil pekerjaan siswa.',
            style: body(12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nilai Tugas (maksimal ${assessment.assignmentPoints} poin)',
                  style: body(12, weight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _assignmentScoreController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: InputDecoration(
                    hintText: 'Masukkan nilai siswa',
                    suffixText: '/ ${assessment.assignmentPoints}',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Umpan Balik Guru',
                  style: body(12, weight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _assignmentFeedbackController,
                  minLines: 3,
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText: 'Tulis komentar atau masukan untuk siswa...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _isSaving ? null : _saveAssignmentGrade,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_rounded),
              label: Text(
                _isSaving ? 'Menyimpan...' : 'Simpan Penilaian',
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final assessment = _assessment;
    final submission = _submission;

    if (assessment == null || submission == null) {
      return const ClassPage(
        title: 'Penilaian Esai',
        child: AppCard(child: Text('Data pengumpulan siswa tidak ditemukan.')),
      );
    }

    if (assessment.isAssignment) {
      return _buildAssignmentGradingPage(assessment, submission);
    }

    final questions = _answeredEssayQuestions;

    return ClassPage(
      title: 'Penilaian Esai',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StudentSubmissionHeader(
            assessment: assessment,
            submission: submission,
          ),
          const SizedBox(height: 20),
          Text('Jawaban Esai', style: heading(17)),
          const SizedBox(height: 5),
          Text(
            'Baca jawaban siswa dan berikan nilai untuk setiap soal.',
            style: body(12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          if (questions.isEmpty)
            const AppCard(
              child: Text('Tidak ada jawaban esai yang perlu dinilai.'),
            ),
          for (var index = 0; index < questions.length; index++) ...[
            _EssayGradingCard(
              index: index + 1,
              question: questions[index],
              answer: submission.essayAnswers[questions[index].id] ?? '',
              scoreController: _scoreControllers[questions[index].id]!,
              feedbackController: _feedbackControllers[questions[index].id]!,
              existingScore: submission.essayScores[questions[index].id],
            ),
            const SizedBox(height: 12),
          ],
          if (questions.isNotEmpty) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _isSaving ? null : _saveGrades,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_rounded),
                label: Text(_isSaving ? 'Menyimpan...' : 'Simpan Penilaian'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StudentSubmissionHeader extends StatelessWidget {
  const _StudentSubmissionHeader({
    required this.assessment,
    required this.submission,
  });

  final AssessmentItem assessment;
  final StudentAssessmentSubmission submission;

  @override
  Widget build(BuildContext context) {
    final remaining = submission.essayPendingCount;
    final statusText = assessment.isAssignment
        ? (submission.assignmentGraded
            ? 'Tugas sudah dinilai'
            : 'Menunggu penilaian tugas')
        : '$remaining jawaban esai menunggu penilaian';
    final statusColor = assessment.isAssignment
        ? (submission.assignmentGraded
            ? AppColors.success
            : AppColors.accent)
        : (remaining > 0 ? AppColors.accent : AppColors.success);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                child: Text(
                  submission.studentName.isEmpty
                      ? '?'
                      : submission.studentName.substring(0, 1).toUpperCase(),
                  style: body(
                    15,
                    color: AppColors.primary,
                    weight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      submission.studentName,
                      style: body(14, weight: FontWeight.w800),
                    ),
                    Text(
                      submission.studentUsername,
                      style: body(11, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 24, color: AppColors.border),
          Text(assessment.title, style: heading(15)),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: 15,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Dikumpulkan ${_formatDate(submission.submittedAt)}',
                  style: body(11, color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            statusText,
            style: body(
              11,
              color: statusColor,
              weight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    String two(int value) => value.toString().padLeft(2, '0');

    return '${two(date.day)}/${two(date.month)}/${date.year} '
        '${two(date.hour)}:${two(date.minute)}';
  }
}

class _EssayGradingCard extends StatelessWidget {
  const _EssayGradingCard({
    required this.index,
    required this.question,
    required this.answer,
    required this.scoreController,
    required this.feedbackController,
    required this.existingScore,
  });

  final int index;
  final AssessmentQuestion question;
  final String answer;
  final TextEditingController scoreController;
  final TextEditingController feedbackController;
  final int? existingScore;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Soal Esai $index',
                  style: body(13, weight: FontWeight.w800),
                ),
              ),
              if (existingScore != null)
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.success,
                  size: 18,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(question.prompt, style: body(13)),
          const SizedBox(height: 14),
          Text(
            'Jawaban siswa',
            style: body(
              11,
              color: AppColors.textSecondary,
              weight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: SelectableText(answer, style: body(12)),
          ),
          const SizedBox(height: 16),
          Text(
            'Nilai (maksimal ${question.points} poin)',
            style: body(12, weight: FontWeight.w700),
          ),
          const SizedBox(height: 7),
          TextField(
            controller: scoreController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              hintText: 'Masukkan nilai',
              suffixText: '/ ${question.points}',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text('Umpan balik guru', style: body(12, weight: FontWeight.w700)),
          const SizedBox(height: 7),
          TextField(
            controller: feedbackController,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Tulis komentar atau masukan untuk siswa...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
        ],
      ),
    );
  }
}


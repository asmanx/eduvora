import 'dart:async';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../classes/presentation/widgets/class_page.dart';
import '../../data/models/assessment_item.dart';
import '../../data/repositories/assessment_demo_repository.dart';
import '../../data/repositories/student_assessment_submission_repository.dart';

class StudentAssessmentAttemptScreen extends StatefulWidget {
  const StudentAssessmentAttemptScreen({
    super.key,
    required this.classId,
    required this.assessmentId,
    required this.studentUsername,
    required this.studentName,
  });

  final String classId;
  final String assessmentId;
  final String studentUsername;
  final String studentName;

  @override
  State<StudentAssessmentAttemptScreen> createState() =>
      _StudentAssessmentAttemptScreenState();
}

class _StudentAssessmentAttemptScreenState
    extends State<StudentAssessmentAttemptScreen> {
  final Map<String, int> _selectedOptions = {};
  final Map<String, TextEditingController> _essayControllers = {};
  final TextEditingController _assignmentResponseController =
      TextEditingController();
  final List<AssessmentAttachment> _assignmentFiles = [];
  bool _isPickingFiles = false;

  Timer? _countdownTimer;
  DateTime? _deadline;
  int _remainingSeconds = 0;
  bool _isSubmitting = false;
  bool _isConfirmationDialogOpen = false;

  final Map<String, GlobalKey> _questionKeys = {};
  int? _activeQuestionIndex;

  AssessmentItem? get _assessment =>
      AssessmentDemoRepository.getAssessmentById(widget.assessmentId);

  int get _answeredCount {
    final item = _assessment;
    if (item == null) return 0;

    return item.questions.where((question) {
      if (question.type == AssessmentQuestionType.multipleChoice) {
        return _selectedOptions.containsKey(question.id);
      }

      return _essayControllers[question.id]?.text.trim().isNotEmpty ?? false;
    }).length;
  }

  @override
  void initState() {
    super.initState();

    final item = _assessment;
    if (item == null || item.isAssignment) return;

    final now = DateTime.now();
    final dueDate = item.dueDate;

    final dueDateDeadline = dueDate == null
        ? null
        : DateTime(
            dueDate.year,
            dueDate.month,
            dueDate.day,
            23,
            59,
            59,
            999,
            999,
          );

    if (dueDateDeadline != null && now.isAfter(dueDateDeadline)) {
      return;
    }

    final durationDeadline = now.add(
      Duration(minutes: item.durationMinutes > 0 ? item.durationMinutes : 1),
    );

    _deadline =
        dueDateDeadline != null && dueDateDeadline.isBefore(durationDeadline)
        ? dueDateDeadline
        : durationDeadline;

    _remainingSeconds = _deadline!.difference(now).inSeconds;

    _countdownTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _handleCountdown(),
    );
  }

  void _handleCountdown() {
    final deadline = _deadline;
    if (!mounted || deadline == null) return;

    final remaining = deadline.difference(DateTime.now()).inSeconds;

    setState(() {
      _remainingSeconds = remaining > 0 ? remaining : 0;
    });

    if (remaining <= 0) {
      _countdownTimer?.cancel();

      if (_isConfirmationDialogOpen && mounted) {
        _isConfirmationDialogOpen = false;
        Navigator.of(context, rootNavigator: true).pop(false);

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _submitAnswers(automatic: true);
          }
        });

        return;
      }

      _submitAnswers(automatic: true);
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();

    for (final controller in _essayControllers.values) {
      controller.dispose();
    }

    _assignmentResponseController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = _assessment;

    if (item == null ||
        item.status != AssessmentStatus.published ||
        (item.classId != null && item.classId != widget.classId)) {
      return const ClassPage(
        title: 'Pengerjaan Assessment',
        child: AppCard(
          child: Text('Assessment tidak ditemukan atau belum diterbitkan.'),
        ),
      );
    }

    final dueDate = item.dueDate;

    if (dueDate != null) {
      final dueDateDeadline = DateTime(
        dueDate.year,
        dueDate.month,
        dueDate.day,
        23,
        59,
        59,
        999,
        999,
      );

      if (DateTime.now().isAfter(dueDateDeadline)) {
        return const ClassPage(
          title: 'Pengerjaan Assessment',
          child: AppCard(
            child: Text(
              'Batas waktu pengerjaan Assessment ini sudah berakhir.',
            ),
          ),
        );
      }
    }

    if (item.isAssignment) {
      return ClassPage(
        title: 'Pengumpulan Tugas',
        child: _buildAssignmentPage(item),
      );
    }

    return ClassPage(
      title: 'Pengerjaan Assessment',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(item),
          const SizedBox(height: 18),
          _buildProgress(item),
          const SizedBox(height: 12),
          _buildQuestionNavigator(item),
          const SizedBox(height: 18),
          _buildTimer(),
          const SizedBox(height: 22),
          if (item.instruction.trim().isNotEmpty) ...[
            _buildInstruction(item.instruction),
            const SizedBox(height: 20),
          ],
          if (item.attachments.isNotEmpty) ...[
            _buildAttachments(item.attachments),
            const SizedBox(height: 20),
          ],
          Text('Daftar Soal', style: heading(18)),
          const SizedBox(height: 12),
          if (item.questions.isEmpty)
            _buildNoQuestions()
          else
            ...List.generate(
              item.questions.length,
              (index) => Padding(
                key: _questionKeys.putIfAbsent(
                  item.questions[index].id,
                  () => GlobalKey(),
                ),
                padding: const EdgeInsets.only(bottom: 14),
                child: _buildQuestion(item.questions[index], index),
              ),
            ),
          const SizedBox(height: 10),
          AppCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.fact_check_rounded,
                          color: AppColors.primary,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Siap Mengumpulkan?',
                              style: heading(14),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Periksa kembali jawabanmu sebelum dikumpulkan. Pastikan semua soal sudah dijawab sesuai pemahamanmu.',
                              style: body(12, color: AppColors.textSecondary).copyWith(height: 1.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _buildSubmitButton(item),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Pastikan jawaban sudah diperiksa sebelum dikumpulkan.',
                        textAlign: TextAlign.center,
                        style: body(11, color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssignmentPage(AssessmentItem item) {
    final dueDate = item.dueDate;
    final dueDateLabel = dueDate == null
        ? 'Tidak ada batas waktu'
        : '${dueDate.day.toString().padLeft(2, '0')}/'
              '${dueDate.month.toString().padLeft(2, '0')}/'
              '${dueDate.year}';

    final totalBytes = _assignmentFiles.fold<int>(
      0,
      (total, file) => total + file.sizeBytes,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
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
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    child: const Icon(
                      Icons.assignment_turned_in_outlined,
                      color: Colors.white,
                      size: 25,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Text(
                      'TUGAS PENGUMPULAN',
                      style: body(
                        9,
                        color: Colors.white,
                      ).copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                item.title,
                style: heading(21, color: Colors.white).copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
              if (item.description.trim().isNotEmpty) ...[
                const SizedBox(height: 7),
                Text(
                  item.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: body(
                    12,
                    color: Colors.white.withValues(alpha: 0.92),
                  ).copyWith(height: 1.5),
                ),
              ],
              const SizedBox(height: 16),
              Wrap(
                spacing: 9,
                runSpacing: 9,
                children: [
                  _assignmentHeaderInfo(
                    Icons.stars_outlined,
                    '${item.assignmentPoints} poin',
                  ),
                  _assignmentHeaderInfo(
                    Icons.event_outlined,
                    dueDateLabel,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (item.instruction.trim().isNotEmpty) ...[
          _buildInstruction(item.instruction),
          const SizedBox(height: 18),
        ],
        if (item.attachments.isNotEmpty) ...[
          _buildAttachments(item.attachments),
          const SizedBox(height: 18),
        ],
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.edit_note_outlined,
                      color: AppColors.primary,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('Jawaban Tugas', style: heading(15)),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Tuliskan jawaban atau penjelasan tugasmu di bawah ini.',
                style: body(12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _assignmentResponseController,
                style: body(13).copyWith(height: 1.5),
                minLines: 5,
                maxLines: 10,
                textAlignVertical: TextAlignVertical.top,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Ketik jawaban tugas di sini...',
                  hintStyle: body(
                    12,
                    color: AppColors.textSecondary,
                  ),
                  contentPadding: const EdgeInsets.all(16),
                  filled: true,
                  fillColor: AppColors.bg,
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
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.7,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.text_fields_rounded,
                        size: 12,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${_assignmentResponseController.text.length} karakter',
                        style: body(
                          10,
                          color: AppColors.primary,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.attach_file,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Lampiran Jawaban', style: heading(15))),
                  Text(
                    '${_assignmentFiles.length} file',
                    style: body(11, color: AppColors.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Tambahkan dokumen, gambar, atau video sebagai pendukung jawaban.',
                style: body(12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isPickingFiles ? null : _pickAssignmentFiles,
                  icon: _isPickingFiles
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.upload_file_outlined),
                  label: Text(
                    _isPickingFiles ? 'Memilih file...' : 'Pilih Lampiran',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Format: PDF, DOC, DOCX, PPT, PPTX, JPG, PNG, GIF, MP4, MOV, AVI.',
                style: body(
                  10,
                  color: AppColors.textSecondary,
                ),
              ),
              if (_assignmentFiles.isNotEmpty) ...[
                const SizedBox(height: 12),
                ...List.generate(_assignmentFiles.length, (index) {
                  final file = _assignmentFiles[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.bg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(
                              _fileIcon(file.extension),
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  file.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: body(
                                    12,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${file.extension.toUpperCase()} - ${_formatFileSize(file.sizeBytes)}',
                                  style: body(
                                    10,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Hapus lampiran',
                            onPressed: () {
                              setState(() => _assignmentFiles.removeAt(index));
                            },
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 19,
                              color: AppColors.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.data_usage_rounded,
                        size: 14,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        'Total ukuran: ${(totalBytes / 1024).toStringAsFixed(1)} KB',
                        style: body(
                          11,
                          color: AppColors.primary,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.fact_check_rounded,
                        color: AppColors.primary,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Siap Mengumpulkan Tugas?',
                            style: heading(14),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Periksa kembali jawaban dan lampiran sebelum '
                            'mengirimkan tugas kepada guru.',
                            style: body(
                              11,
                              color: AppColors.textSecondary,
                            ).copyWith(height: 1.45),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed: _isSubmitting
                      ? null
                      : () => _confirmAssignmentSubmission(item),
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded, size: 19),
                  label: Text(
                    _isSubmitting ? 'Mengumpulkan...' : 'Kumpulkan Tugas',
                    style: body(13, color: Colors.white).copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.textSecondary,
                    size: 16,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      'Jawaban teks atau minimal satu lampiran harus tersedia. '
                      'Tugas yang dikumpulkan akan menunggu penilaian guru.',
                      style: body(
                        10,
                        color: AppColors.textSecondary,
                      ).copyWith(height: 1.4),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickAssignmentFiles() async {
    setState(() => _isPickingFiles = true);

    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
          'doc',
          'docx',
          'ppt',
          'pptx',
          'jpg',
          'jpeg',
          'png',
          'gif',
          'mp4',
          'mov',
          'avi',
        ],
      );

      if (!mounted || result.isEmpty) return;

      final existingNames = _assignmentFiles
          .map((file) => file.name.toLowerCase())
          .toSet();

      final selectedFiles = await Future.wait(
        result
            .where((file) => !existingNames.contains(file.name.toLowerCase()))
            .map(
              (file) async => AssessmentAttachment(
                name: file.name,
                extension: file.extension ?? '',
                sizeBytes: (await file.length()) ?? 0,
              ),
            ),
      );

      if (!mounted) return;

      setState(() => _assignmentFiles.addAll(selectedFiles));

      if (selectedFiles.isEmpty && result.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFF9A6700),
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            content: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: Colors.white,
                  size: 21,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'File tersebut sudah ditambahkan.',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFFB42318),
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          content: Row(
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: Colors.white,
                size: 21,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Tidak dapat memilih file: $error',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isPickingFiles = false);
      }
    }
  }

  Future<void> _confirmAssignmentSubmission(AssessmentItem item) async {
    if (_isSubmitting) return;

    final responseText = _assignmentResponseController.text.trim();

    if (responseText.isEmpty && _assignmentFiles.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFF9A6700),
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            content: Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.white,
                  size: 21,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Isi jawaban atau tambahkan minimal satu lampiran.',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        titlePadding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
        contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.assignment_turned_in_outlined,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Kumpulkan Tugas?',
                style: heading(17),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Periksa kembali jawaban sebelum dikirim kepada guru.',
              style: body(12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.edit_note_outlined,
                        size: 19,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          'Jawaban teks',
                          style: body(12),
                        ),
                      ),
                      Text(
                        responseText.isEmpty ? 'Belum diisi' : 'Sudah diisi',
                        style: body(
                          11,
                          color: responseText.isEmpty
                              ? AppColors.textSecondary
                              : AppColors.primary,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.attach_file,
                        size: 19,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          'Lampiran',
                          style: body(12),
                        ),
                      ),
                      Text(
                        '${_assignmentFiles.length} file',
                        style: body(
                          11,
                          color: AppColors.primary,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Tugas yang sudah dikumpulkan akan diteruskan kepada guru untuk diperiksa.',
              style: body(11, color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Periksa Kembali'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
            child: const Text('Ya, Kumpulkan'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    await _submitAssignment(item);
  }

  Future<void> _submitAssignment(AssessmentItem item) async {
    if (_isSubmitting) return;

    setState(() => _isSubmitting = true);

    try {
      StudentAssessmentSubmissionRepository.submitAssignment(
        assessment: item,
        studentUsername: widget.studentUsername,
        studentName: widget.studentName,
        responseText: _assignmentResponseController.text,
        attachments: List<AssessmentAttachment>.from(_assignmentFiles),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF18794E),
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          content: Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: Colors.white,
                size: 21,
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Tugas berhasil dikumpulkan.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      );

      Navigator.of(context).pop(true);
    } on StateError catch (error) {
      if (!mounted) return;

      setState(() => _isSubmitting = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFFB42318),
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          content: Row(
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: Colors.white,
                size: 21,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  error.message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } on ArgumentError catch (error) {
      if (!mounted) return;

      setState(() => _isSubmitting = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFFB42318),
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          content: Row(
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: Colors.white,
                size: 21,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  error.message?.toString() ?? 'Data tidak valid.',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }
  Widget _buildTimer() {
    final hours = _remainingSeconds ~/ 3600;
    final minutes = ((_remainingSeconds % 3600) ~/ 60).toString().padLeft(
      2,
      '0',
    );
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');

    final timerText = hours > 0
        ? '${hours.toString().padLeft(2, '0')}:$minutes:$seconds'
        : '$minutes:$seconds';

    final timerColor = _remainingSeconds <= 300
        ? AppColors.error
        : AppColors.primary;

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: timerColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.timer_outlined,
              color: timerColor,
              size: 23,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sisa Waktu',
                  style: heading(13),
                ),
                const SizedBox(height: 3),
                Text(
                  'Waktu pengerjaan Assessment',
                  style: body(10, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: timerColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: timerColor.withValues(alpha: 0.18),
              ),
            ),
            child: Text(
              timerText,
              style: heading(19, color: timerColor),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildHeader(AssessmentItem item) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                ),
                child: const Icon(
                  Icons.quiz_outlined,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  'UJIAN / KUIS',
                  style: body(
                    9,
                    color: Colors.white,
                  ).copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(item.title, style: heading(20, color: Colors.white)),
          if (item.description.trim().isNotEmpty) ...[
            const SizedBox(height: 7),
            Text(
              item.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: body(12, color: Colors.white.withValues(alpha: 0.9)),
            ),
          ],
          const SizedBox(height: 16),
          Wrap(
            spacing: 9,
            runSpacing: 9,
            children: [
              _assignmentHeaderInfo(
                Icons.quiz_outlined,
                '${item.questions.length} soal',
              ),
              _assignmentHeaderInfo(
                Icons.timer_outlined,
                '${item.durationMinutes} menit',
              ),
              _assignmentHeaderInfo(
                Icons.repeat_outlined,
                '${item.attemptLimit} kesempatan',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _assignmentHeaderInfo(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
        ),
      ),
      child: _headerInfo(icon, label),
    );
  }

  Widget _headerInfo(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 15),
        const SizedBox(width: 5),
        Text(label, style: body(11, color: Colors.white)),
      ],
    );
  }

  Widget _buildProgress(AssessmentItem item) {
    final total = item.questions.length;
    final answered = _answeredCount.clamp(0, total);
    final unanswered = total - answered;
    final progress = total == 0 ? 0.0 : answered / total;
    final percentage = (progress * 100).round();

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(
                        Icons.trending_up_rounded,
                        color: AppColors.primary,
                        size: 19,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Progres pengerjaan',
                        style: heading(14),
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
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$percentage%',
                  style: body(
                    12,
                    color: AppColors.primary,
                    weight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress),
              duration: const Duration(milliseconds: 350),
              builder: (context, value, child) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 9,
                  backgroundColor: AppColors.surface,
                  color: AppColors.primary,
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '$answered terjawab',
                        style: body(
                          11,
                          color: AppColors.textSecondary,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Icon(
                      Icons.radio_button_unchecked,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '$unanswered belum dijawab',
                        style: body(
                          11,
                          color: AppColors.textSecondary,
                          weight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  bool _isQuestionAnswered(AssessmentQuestion question) {
    if (question.type == AssessmentQuestionType.multipleChoice) {
      return _selectedOptions.containsKey(question.id);
    }

    return _essayControllers[question.id]?.text.trim().isNotEmpty ?? false;
  }

  Future<void> _goToQuestion(String questionId, int index) async {
    final targetContext = _questionKeys[questionId]?.currentContext;

    if (targetContext == null) return;

    setState(() {
      _activeQuestionIndex = index;
    });

    await Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
      alignment: 0.08,
    );
  }

  Widget _buildQuestionNavigator(AssessmentItem item) {
    final total = item.questions.length;
    final answered = _answeredCount;

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(
                        Icons.grid_view_rounded,
                        color: AppColors.primary,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Navigasi Soal',
                        style: heading(14),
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
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$answered/$total terjawab',
                  style: body(
                    10,
                    color: AppColors.primary,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 9,
            runSpacing: 9,
            children: List.generate(total, (index) {
              final question = item.questions[index];
              final isAnswered = _isQuestionAnswered(question);
              final isActive = _activeQuestionIndex == index;

              final backgroundColor = isAnswered
                  ? AppColors.primary
                  : AppColors.surface;

              final textColor = isAnswered
                  ? Colors.white
                  : AppColors.textPrimary;

              return SizedBox(
                width: 42,
                height: 42,
                child: Material(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(11),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(11),
                    onTap: () => _goToQuestion(question.id, index),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(
                          color: isActive
                              ? const Color(0xFFFFB547)
                              : isAnswered
                                  ? AppColors.primary
                                  : AppColors.border,
                          width: isActive ? 2 : 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${index + 1}',
                        style: body(
                          12,
                          color: textColor,
                          weight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 13),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Sudah dijawab',
                    style: body(10, color: AppColors.textSecondary),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Belum dijawab',
                    style: body(10, color: AppColors.textSecondary),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      border: Border.all(
                        color: const Color(0xFFFFB547),
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Sedang dibuka',
                    style: body(10, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInstruction(String instruction) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Petunjuk pengerjaan',
                      style: heading(14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Baca sebelum menjawab soal',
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
          const SizedBox(height: 15),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.045),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.10),
              ),
            ),
            child: Text(
              instruction,
              style: body(13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttachments(List<AssessmentAttachment> attachments) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.attach_file_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lampiran Assessment',
                      style: heading(14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'File pendukung pengerjaan',
                      style: body(10, color: AppColors.textSecondary),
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
                  color: AppColors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${attachments.length} file',
                  style: body(
                    10,
                    color: AppColors.primary,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          ...attachments.map(
            (attachment) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(
                        _fileIcon(attachment.extension),
                        color: AppColors.primary,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        attachment.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: body(12, weight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.bg,
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        attachment.extension.toUpperCase(),
                        style: body(
                          9,
                          color: AppColors.textSecondary,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 3),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.08),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Pratinjau file akan tersedia pada tahap integrasipenyimpanan.',
                    style: body(10, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildNoQuestions() {
    return const AppCard(
      child: Column(
        children: [
          Icon(Icons.quiz_outlined, size: 34, color: AppColors.textSecondary),
          SizedBox(height: 10),
          Text(
            'Soal belum tersedia pada data contoh ini.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildQuestion(AssessmentQuestion question, int index) {
    final isChoice = question.type == AssessmentQuestionType.multipleChoice;

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'No. ${index + 1}',
                  style: body(
                    11,
                    color: AppColors.primary,
                    weight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isChoice ? 'Pilihan Ganda' : 'Esai',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: body(
                      10,
                      color: AppColors.primary,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 13,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${question.points} poin',
                      style: body(
                        10,
                        color: AppColors.textPrimary,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.045),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.12),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.help_outline_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      'Pertanyaan',
                      style: body(
                        11,
                        color: AppColors.primary,
                        weight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 11),
                Text(
                  question.prompt,
                  style: body(14, weight: FontWeight.w600).copyWith(
                    height: 1.55,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (isChoice)
            RadioGroup<int>(
              groupValue: _selectedOptions[question.id],
              onChanged: (value) {
                if (value == null) return;
                setState(() => _selectedOptions[question.id] = value);
              },
              child: Material(
                color: Colors.transparent,
                child: Column(
                  children: List.generate(question.options.length, (optionIndex) {
                    final option = question.options[optionIndex];
                    final isSelected =
                        _selectedOptions[question.id] == optionIndex;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: RadioListTile<int>(
                        value: optionIndex,
                        selected: isSelected,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        activeColor: AppColors.primary,
                        tileColor: AppColors.surface,
                        selectedTileColor: AppColors.primary.withValues(
                          alpha: 0.08,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.border,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        title: Text(
                          option.text,
                          style: body(
                            13,
                            weight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                TextField(
                  controller: _essayControllers.putIfAbsent(
                    question.id,
                    TextEditingController.new,
                  ),
                  minLines: 3,
                  maxLines: 6,
                  textAlignVertical: TextAlignVertical.top,
                  onChanged: (_) => setState(() {}),
                  style: body(13).copyWith(height: 1.5),
                  decoration: InputDecoration(
                    hintText: 'Tuliskan jawabanmu di sini...',
                    hintStyle: body(12, color: AppColors.textSecondary),
                    filled: true,
                    fillColor: AppColors.surface,
                    contentPadding: const EdgeInsets.all(16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.7,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    '${_essayControllers[question.id]!.text.length} karakter',
                    style: body(10, color: AppColors.primary, weight: FontWeight.w600),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton(AssessmentItem item) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton.icon(
        onPressed:
            item.questions.isEmpty || _isSubmitting || _remainingSeconds <= 0
            ? null
            : _confirmSubmission,
        icon: const Icon(Icons.send_rounded, size: 19),
        label: const Text('Kumpulkan Jawaban', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 0.2)),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  IconData _fileIcon(String extension) {
    switch (extension.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf_outlined;
      case 'doc':
      case 'docx':
        return Icons.description_outlined;
      case 'ppt':
      case 'pptx':
        return Icons.slideshow_outlined;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
        return Icons.image_outlined;
      case 'mp4':
      case 'mov':
      case 'avi':
        return Icons.video_file_outlined;
      default:
        return Icons.insert_drive_file_outlined;
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }

    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }

  Future<void> _confirmSubmission() async {
    if (_isSubmitting || _remainingSeconds <= 0) return;

    final item = _assessment;
    if (item == null) return;

    final unanswered = item.questions.length - _answeredCount;

    _isConfirmationDialogOpen = true;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        titlePadding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
        contentPadding: const EdgeInsets.fromLTRB(22, 8, 22, 12),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.assignment_turned_in_outlined,
                color: AppColors.primary,
                size: 21,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Kumpulkan Assessment?',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          unanswered == 0
              ? 'Semua soal sudah dijawab. Kumpulkan jawaban sekarang?'
              : 'Masih ada $unanswered soal yang belum dijawab. '
                    'Apakah kamu tetap ingin mengumpulkan jawaban?',
          style: const TextStyle(
            fontSize: 13,
            height: 1.5,
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
              textStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Periksa Kembali'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 11,
              ),
              textStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Ya, Kumpulkan'),
          ),
        ],
      ),
    );

    _isConfirmationDialogOpen = false;

    if (!mounted || confirmed != true) return;

    await _submitAnswers();
  }

  Future<void> _submitAnswers({bool automatic = false}) async {
    if (_isSubmitting) return;

    final item = _assessment;
    if (item == null) return;

    _isSubmitting = true;
    _countdownTimer?.cancel();

    try {
      final essayAnswers = <String, String>{
        for (final entry in _essayControllers.entries)
          entry.key: entry.value.text.trim(),
      };

      StudentAssessmentSubmissionRepository.submit(
        assessment: item,
        studentUsername: widget.studentUsername,
        studentName: widget.studentName,
        selectedOptions: Map<String, int>.from(_selectedOptions),
        essayAnswers: essayAnswers,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF18794E),
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          content: Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: Colors.white,
                size: 21,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  automatic
                      ? 'Waktu habis. Jawaban berhasil dikumpulkan otomatis.'
                      : 'Jawaban berhasil dikumpulkan.',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      );

      Navigator.of(context).pop(true);
    } on StateError catch (error) {
      if (!mounted) return;

      _isSubmitting = false;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFFB42318),
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          content: Row(
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: Colors.white,
                size: 21,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  error.message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }
}


























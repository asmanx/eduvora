import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../classes/presentation/widgets/class_page.dart';
import '../../data/models/assessment_item.dart';
import '../../data/repositories/assessment_demo_repository.dart';

enum _QuestionType { multipleChoice, essay }

class _AssessmentAttachment {
  const _AssessmentAttachment({required this.file, required this.sizeBytes});

  final PlatformFile file;
  final int sizeBytes;
}

class _QuestionDraft {
  _QuestionDraft()
    : prompt = TextEditingController(),
      options = List.generate(4, (_) => TextEditingController());

  final TextEditingController prompt;
  final List<TextEditingController> options;
  _QuestionType type = _QuestionType.multipleChoice;
  int correctOption = 0;

  void dispose() {
    prompt.dispose();
    for (final option in options) {
      option.dispose();
    }
  }
}

class CreateAssessmentScreen extends StatefulWidget {
  const CreateAssessmentScreen({super.key, required this.classId});

  final String classId;

  @override
  State<CreateAssessmentScreen> createState() => _CreateAssessmentScreenState();
}

class _CreateAssessmentScreenState extends State<CreateAssessmentScreen> {
  static const _allowedExtensions = [
    'pdf',
    'doc',
    'docx',
    'ppt',
    'pptx',
    'jpg',
    'jpeg',
    'png',
    'mp4',
    'webm',
  ];

  final _formKey = GlobalKey<FormState>();
  AssessmentType _assessmentType = AssessmentType.quiz;
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _instructionController = TextEditingController();
  final _durationController = TextEditingController(text: '30');
  final _assignmentPointsController = TextEditingController(text: '100');

  final List<_QuestionDraft> _questions = [];
  final List<_AssessmentAttachment> _attachments = [];

  DateTime? _dueDate;
  int _attemptLimit = 1;
  String? _savedAssessmentId;
  DateTime? _assessmentCreatedAt;
  bool _isPickingFiles = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _instructionController.dispose();
    _durationController.dispose();
    _assignmentPointsController.dispose();

    for (final question in _questions) {
      question.dispose();
    }

    super.dispose();
  }

  void _addQuestion() {
    setState(() => _questions.add(_QuestionDraft()));
  }

  void _removeQuestion(int index) {
    setState(() => _questions.removeAt(index).dispose());
  }

  Future<void> _pickAttachments() async {
    if (_isPickingFiles) return;

    setState(() => _isPickingFiles = true);

    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: _allowedExtensions,
      );

      if (!mounted || result.isEmpty) return;

      final combined = [..._attachments];
      final errors = <String>[];

      for (final file in result) {
        final extension = file.extension?.toLowerCase() ?? '';

        if (!_allowedExtensions.contains(extension)) {
          errors.add('${file.name}: format tidak didukung.');
          continue;
        }

        final size = await file.length();

        if (size == null) {
          errors.add('${file.name}: ukuran file tidak dapat dibaca.');
          continue;
        }

        if (combined.any(
          (item) => item.file.name == file.name && item.sizeBytes == size,
        )) {
          continue;
        }

        if (combined.length >= 10) {
          errors.add('Maksimal 10 lampiran.');
          break;
        }

        combined.add(_AssessmentAttachment(file: file, sizeBytes: size));
      }

      setState(() {
        _attachments
          ..clear()
          ..addAll(combined);
      });

      if (errors.isNotEmpty) {
        _showMessage(errors.join('\n'));
      }
    } catch (_) {
      if (mounted) {
        _showMessage('File gagal dipilih. Silakan coba lagi.');
      }
    } finally {
      if (mounted) {
        setState(() => _isPickingFiles = false);
      }
    }
  }

  void _removeAttachment(int index) {
    setState(() => _attachments.removeAt(index));
  }

  Future<void> _selectDueDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now.add(const Duration(days: 7)),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
      helpText: 'Pilih tenggat Assessment',
    );

    if (selected != null && mounted) {
      setState(() => _dueDate = selected);
    }
  }

  bool _validateAssessment() {
    if (!_formKey.currentState!.validate()) return false;

    if (_assessmentType == AssessmentType.assignment) {
      if (_instructionController.text.trim().isEmpty) {
        _showMessage('Tuliskan instruksi untuk tugas pengumpulan.');
        return false;
      }

      return true;
    }

    if (_questions.isEmpty) {
      _showMessage('Tambahkan minimal satu soal terlebih dahulu.');
      return false;
    }

    for (var i = 0; i < _questions.length; i++) {
      final question = _questions[i];

      if (question.prompt.text.trim().isEmpty) {
        _showMessage('Isi pertanyaan nomor ${i + 1}.');
        return false;
      }

      if (question.type == _QuestionType.multipleChoice) {
        final filledOptions = question.options
            .where((option) => option.text.trim().isNotEmpty)
            .length;

        if (filledOptions < 2) {
          _showMessage('Soal ${i + 1} harus memiliki minimal 2 pilihan.');
          return false;
        }

        if (question.options[question.correctOption].text.trim().isEmpty) {
          _showMessage('Tentukan jawaban benar untuk soal ${i + 1}.');
          return false;
        }
      }
    }

    return true;
  }
  AssessmentItem _buildAssessment({
    required String id,
    required AssessmentStatus status,
    required DateTime createdAt,
  }) {
    final isQuiz = _assessmentType == AssessmentType.quiz;
    final questions = <AssessmentQuestion>[];

    if (isQuiz) {
      for (var i = 0; i < _questions.length; i++) {
        final draft = _questions[i];

        final options = draft.options
            .where((option) => option.text.trim().isNotEmpty)
            .map(
              (option) => AssessmentOption(
                id: 'option-${DateTime.now().microsecondsSinceEpoch}-$i-${draft.options.indexOf(option)}',
                text: option.text.trim(),
              ),
            )
            .toList();

        final correctOptionIndex =
            draft.type == _QuestionType.multipleChoice
                ? options.indexWhere(
                    (option) =>
                        option.text ==
                        draft.options[draft.correctOption].text.trim(),
                  )
                : null;

        questions.add(
          AssessmentQuestion(
            id: 'question-${DateTime.now().microsecondsSinceEpoch}-$i',
            prompt: draft.prompt.text.trim(),
            type: draft.type == _QuestionType.multipleChoice
                ? AssessmentQuestionType.multipleChoice
                : AssessmentQuestionType.essay,
            options: options,
            correctOptionIndex: correctOptionIndex,
          ),
        );
      }
    }

    final attachments = _attachments
        .map(
          (item) => AssessmentAttachment(
            name: item.file.name,
            extension: item.file.extension?.toLowerCase() ?? '',
            sizeBytes: item.sizeBytes,
          ),
        )
        .toList();

    return AssessmentItem(
      id: id,
      classId: widget.classId,
      type: _assessmentType,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      instruction: _instructionController.text.trim(),
      questionCount: questions.length,
      durationMinutes:
          isQuiz ? (int.tryParse(_durationController.text.trim()) ?? 30) : 0,
      participantCount: 0,
      submissionCount: 0,
      status: status,
      createdAt: createdAt,
      dueDate: _dueDate,
      attemptLimit: isQuiz ? _attemptLimit : 1,
      assignmentPoints: isQuiz
          ? 100
          : (int.tryParse(_assignmentPointsController.text.trim()) ?? 100),
      questions: questions,
      attachments: attachments,
    );
  }
  void _persistAssessment(AssessmentStatus status) {
    if (!_validateAssessment()) return;

    final now = DateTime.now();
    final assessmentId =
        _savedAssessmentId ?? '${_assessmentType.name}-${now.microsecondsSinceEpoch}';
    final createdAt = _assessmentCreatedAt ?? now;

    final assessment = _buildAssessment(
      id: assessmentId,
      status: status,
      createdAt: createdAt,
    );

    try {
      if (_savedAssessmentId == null) {
        AssessmentDemoRepository.addAssessment(assessment);
      } else {
        final updated = AssessmentDemoRepository.updateAssessment(assessment);

        if (!updated) {
          throw StateError('Assessment yang akan diperbarui tidak ditemukan.');
        }
      }

      _savedAssessmentId = assessmentId;
      _assessmentCreatedAt ??= createdAt;

      if (status == AssessmentStatus.draft) {
        _showMessage('Assessment berhasil disimpan sebagai draf sementara.');
      } else {
        _showMessage('Assessment berhasil diterbitkan.');
      }
    } catch (error) {
      _showMessage('Gagal menyimpan Assessment: $error');
    }
  }

  void _saveDraft() {
    _persistAssessment(AssessmentStatus.draft);
  }

  Future<void> _publishAssessment() async {
    if (!_validateAssessment()) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Terbitkan Assessment?'),
        content: const Text(
          'Assessment yang diterbitkan akan tersedia bagi siswa di kelas ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Terbitkan'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    _persistAssessment(AssessmentStatus.published);
  }

  void _showPreview() {
    if (!_validateAssessment()) return;

    final isQuiz = _assessmentType == AssessmentType.quiz;
    final multipleChoiceCount = _questions
        .where((item) => item.type == _QuestionType.multipleChoice)
        .length;
    final essayCount = _questions.length - multipleChoiceCount;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Pratinjau Assessment', style: heading(18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _titleController.text.trim(),
              style: body(15, weight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              _descriptionController.text.trim().isEmpty
                  ? 'Tidak ada deskripsi.'
                  : _descriptionController.text.trim(),
              style: body(12, color: AppColors.textSecondary),
            ),
            const Divider(height: 24),
            _previewRow(
              'Jenis',
              isQuiz ? 'Ujian / Kuis' : 'Tugas Pengumpulan',
            ),
            if (isQuiz) ...[
              _previewRow('Jumlah soal', '${_questions.length} soal'),
              _previewRow('Pilihan ganda', '$multipleChoiceCount soal'),
              _previewRow('Esai', '$essayCount soal'),
              _previewRow('Durasi', '${_durationController.text} menit'),
              _previewRow(
                'Batas percobaan',
                _attemptLimit == 0
                    ? 'Tidak dibatasi'
                    : '$_attemptLimit kali',
              ),
            ] else ...[
              _previewRow(
                'Nilai maksimal',
                '${_assignmentPointsController.text} poin',
              ),
            ],
            _previewRow('Lampiran', '${_attachments.length} file'),
            _previewRow(
              'Tenggat',
              _dueDate == null ? 'Belum ditentukan' : _formatDate(_dueDate!),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
  Widget _previewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: body(12, color: AppColors.textSecondary)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: body(12, weight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  InputDecoration _decoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClassPage(
      title: 'Buat Assessment',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildIntroduction(),
            const SizedBox(height: 16),
            _buildAssessmentTypeSelector(),
            const SizedBox(height: 14),
            _buildInformationSection(),
            const SizedBox(height: 14),
            _buildSettingsSection(),
            const SizedBox(height: 14),
            if (_assessmentType == AssessmentType.quiz) ...[
              _buildQuestionsSection(),
              const SizedBox(height: 14),
            ],
            _buildAttachmentsSection(),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Pratinjau Assessment',
              onPressed: _showPreview,
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: _publishAssessment,
              icon: const Icon(Icons.publish_outlined),
              label: const Text('Terbitkan Assessment'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _saveDraft,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Simpan sebagai Draf'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Mode frontend: data dan lampiran belum disimpan ke server.',
              textAlign: TextAlign.center,
              style: body(11, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIntroduction() {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFF8175F0)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.quiz_outlined, color: Colors.white, size: 27),
          const SizedBox(height: 12),
          Text('Buat Assessment Baru', style: heading(20, color: Colors.white)),
          const SizedBox(height: 5),
          Text(
            'Susun soal dan pengaturan evaluasi untuk siswa di kelas ini.',
            style: body(12, color: Colors.white.withValues(alpha: 0.9)),
          ),
        ],
      ),
    );
  }

  Widget _buildAssessmentTypeSelector() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            'Jenis Assessment',
            'Pilih bentuk evaluasi yang ingin diberikan kepada siswa.',
            Icons.category_outlined,
          ),
          const SizedBox(height: 14),
          _buildAssessmentTypeOption(
            type: AssessmentType.quiz,
            title: 'Ujian / Kuis',
            description:
                'Buat soal pilihan ganda dan esai dengan pengaturan durasi serta percobaan.',
            icon: Icons.quiz_outlined,
          ),
          const SizedBox(height: 10),
          _buildAssessmentTypeOption(
            type: AssessmentType.assignment,
            title: 'Tugas Pengumpulan',
            description:
                'Berikan instruksi dan lampiran. Siswa dapat mengumpulkan jawaban berupa teks atau file.',
            icon: Icons.upload_file_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildAssessmentTypeOption({
    required AssessmentType type,
    required String title,
    required String description,
    required IconData icon,
  }) {
    final isSelected = _assessmentType == type;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          setState(() => _assessmentType = type);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.07)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? AppColors.primary
                  : AppColors.border,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withValues(alpha: 0.12)
                      : AppColors.border.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: body(
                        14,
                        weight: FontWeight.w800,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      description,
                      style: body(
                        11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                isSelected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: isSelected
                    ? AppColors.primary
                    : AppColors.textSecondary,
                size: 21,
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildInformationSection() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            'Informasi Assessment',
            'Tentukan identitas dan petunjuk pengerjaan.',
            Icons.info_outline_rounded,
          ),
          const SizedBox(height: 17),
          TextFormField(
            controller: _titleController,
            decoration: _decoration(
              'Judul Assessment',
              hint: 'Contoh: Kuis Basis Data Bab 1',
            ),
            textCapitalization: TextCapitalization.sentences,
            validator: (value) {
              final text = (value ?? '').trim();
              if (text.length < 3) return 'Judul minimal 3 karakter.';
              if (text.length > 100) return 'Judul maksimal 100 karakter.';
              return null;
            },
          ),
          const SizedBox(height: 13),
          TextFormField(
            controller: _descriptionController,
            decoration: _decoration(
              'Deskripsi',
              hint: 'Jelaskan materi yang akan diujikan.',
            ),
            minLines: 2,
            maxLines: 4,
            maxLength: 500,
          ),
          const SizedBox(height: 13),
          TextFormField(
            controller: _instructionController,
            decoration: _decoration(
              'Petunjuk Pengerjaan',
              hint: 'Tuliskan instruksi untuk siswa.',
            ),
            minLines: 2,
            maxLines: 4,
            maxLength: 1000,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection() {
    final isQuiz = _assessmentType == AssessmentType.quiz;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            isQuiz ? 'Pengaturan Kuis' : 'Pengaturan Tugas',
            isQuiz
                ? 'Atur durasi dan kesempatan pengerjaan siswa.'
                : 'Atur nilai maksimal dan tenggat pengumpulan.',
            Icons.tune_rounded,
          ),
          const SizedBox(height: 17),
          if (isQuiz) ...[
            TextFormField(
              controller: _durationController,
              keyboardType: TextInputType.number,
              decoration: _decoration('Durasi (menit)', hint: '30'),
              validator: (value) {
                if (_assessmentType != AssessmentType.quiz) return null;

                final duration = int.tryParse(value ?? '');
                if (duration == null || duration < 1 || duration > 600) {
                  return 'Durasi harus antara 1-600 menit.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            Text(
              'Batas Percobaan',
              style: body(13, weight: FontWeight.w800),
            ),
            const SizedBox(height: 7),
            DropdownButtonFormField<int>(
              initialValue: _attemptLimit,
              decoration: _decoration('Kesempatan pengerjaan'),
              items: const [
                DropdownMenuItem(value: 1, child: Text('1 kali')),
                DropdownMenuItem(value: 2, child: Text('2 kali')),
                DropdownMenuItem(value: 3, child: Text('3 kali')),
                DropdownMenuItem(value: 0, child: Text('Tidak dibatasi')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _attemptLimit = value);
                }
              },
            ),
            const SizedBox(height: 14),
          ] else ...[
            TextFormField(
              controller: _assignmentPointsController,
              keyboardType: TextInputType.number,
              decoration: _decoration(
                'Nilai Maksimal',
                hint: '100',
              ),
              validator: (value) {
                if (_assessmentType != AssessmentType.assignment) {
                  return null;
                }

                final points = int.tryParse(value ?? '');
                if (points == null || points < 1 || points > 1000) {
                  return 'Nilai harus antara 1-1.000 poin.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
          ],
          _buildDueDateField(),
        ],
      ),
    );
  }

  Widget _buildDueDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tenggat Pengerjaan',
          style: body(13, weight: FontWeight.w800),
        ),
        const SizedBox(height: 7),
        OutlinedButton.icon(
          onPressed: _selectDueDate,
          icon: const Icon(Icons.calendar_month_outlined),
          label: Text(
            _dueDate == null
                ? 'Pilih tanggal tenggat'
                : _formatDate(_dueDate!),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            minimumSize: const Size(double.infinity, 48),
            alignment: Alignment.centerLeft,
            side: const BorderSide(color: AppColors.border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
          ),
        ),
        if (_dueDate != null)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => setState(() => _dueDate = null),
              child: const Text('Hapus tanggal'),
            ),
          ),
      ],
    );
  }
  Widget _buildQuestionsSection() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            'Daftar Soal',
            'Tambahkan soal pilihan ganda atau esai.',
            Icons.help_outline_rounded,
          ),
          const SizedBox(height: 14),
          if (_questions.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.post_add_rounded,
                    size: 34,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Belum ada soal',
                    style: body(13, weight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Mulai tambahkan pertanyaan untuk Assessment ini.',
                    textAlign: TextAlign.center,
                    style: body(11, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          for (var i = 0; i < _questions.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _buildQuestionCard(i, _questions[i]),
          ],
          const SizedBox(height: 13),
          OutlinedButton.icon(
            onPressed: _addQuestion,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Tambah Soal'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              minimumSize: const Size(double.infinity, 46),
              side: const BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(int index, _QuestionDraft question) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Soal ${index + 1}',
                  style: body(14, weight: FontWeight.w800),
                ),
              ),
              IconButton(
                tooltip: 'Hapus soal',
                onPressed: () => _removeQuestion(index),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.error,
                ),
              ),
            ],
          ),
          DropdownButton<_QuestionType>(
            value: question.type,
            isExpanded: true,
            underline: const SizedBox(),
            items: const [
              DropdownMenuItem(
                value: _QuestionType.multipleChoice,
                child: Text('Pilihan Ganda'),
              ),
              DropdownMenuItem(value: _QuestionType.essay, child: Text('Esai')),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => question.type = value);
              }
            },
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: question.prompt,
            decoration: _decoration(
              'Pertanyaan',
              hint: 'Tuliskan pertanyaan di sini...',
            ),
            minLines: 2,
            maxLines: 4,
          ),
          if (question.type == _QuestionType.multipleChoice) ...[
            const SizedBox(height: 14),
            Text('Pilihan Jawaban', style: body(12, weight: FontWeight.w800)),
            const SizedBox(height: 8),
            RadioGroup<int>(
              groupValue: question.correctOption,
              onChanged: (value) {
                if (value != null) {
                  setState(() => question.correctOption = value);
                }
              },
              child: Column(
                children: [
                  for (var optionIndex = 0; optionIndex < 4; optionIndex++)
                    Row(
                      children: [
                        Radio<int>(
                          value: optionIndex,
                          activeColor: AppColors.primary,
                        ),
                        Expanded(
                          child: TextFormField(
                            controller: question.options[optionIndex],
                            decoration: _decoration(
                              'Pilihan ${String.fromCharCode(65 + optionIndex)}',
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            Text(
              'Pilih lingkaran di samping jawaban yang benar.',
              style: body(10, color: AppColors.textSecondary),
            ),
          ] else ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.edit_note_rounded, color: AppColors.primary),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Siswa akan menjawab soal ini dalam bentuk teks.',
                      style: body(11, color: AppColors.textSecondary),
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

  Widget _buildAttachmentsSection() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            'Lampiran',
            'Tambahkan bahan pendukung untuk Assessment.',
            Icons.attach_file_rounded,
          ),
          const SizedBox(height: 10),
          Text(
            'Format: PDF, DOC, DOCX, PPT, PPTX, JPG, PNG, MP4, WEBM. Maksimal 10 file.',
            style: body(11, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _isPickingFiles ? null : _pickAttachments,
            icon: _isPickingFiles
                ? const SizedBox(
                    width: 17,
                    height: 17,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.upload_file_rounded),
            label: Text(_isPickingFiles ? 'Memilih file...' : 'Pilih Lampiran'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              minimumSize: const Size(double.infinity, 46),
              side: const BorderSide(color: AppColors.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
          ),
          if (_attachments.isNotEmpty) ...[
            const SizedBox(height: 10),
            for (var i = 0; i < _attachments.length; i++)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.insert_drive_file_outlined,
                  color: AppColors.primary,
                ),
                title: Text(
                  _attachments[i].file.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: body(12, weight: FontWeight.w700),
                ),
                subtitle: Text(
                  _formatFileSize(_attachments[i].sizeBytes),
                  style: body(10, color: AppColors.textSecondary),
                ),
                trailing: IconButton(
                  tooltip: 'Hapus lampiran',
                  onPressed: () => _removeAttachment(i),
                  icon: const Icon(Icons.close_rounded, color: AppColors.error),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: heading(16)),
              const SizedBox(height: 3),
              Text(subtitle, style: body(11, color: AppColors.textSecondary)),
            ],
          ),
        ),
      ],
    );
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

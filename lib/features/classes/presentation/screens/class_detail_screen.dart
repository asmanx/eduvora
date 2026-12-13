import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/secondary_button.dart';
import '../../../../app/router/route_names.dart';
import '../../../../features/auth/data/models/user_role.dart';
import '../../../../features/auth/presentation/auth_scope.dart';
import '../../../../features/assessment/presentation/screens/teacher_assessment_list_screen.dart';
import '../../../../features/assessment/presentation/screens/student_assessment_list_screen.dart';
import '../../data/models/class_room.dart';
import '../../data/models/class_material.dart';
import '../../data/models/class_announcement.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../classes_scope.dart';
import '../widgets/class_page.dart';
import '../widgets/join_code_card.dart';

class ClassDetailScreen extends StatefulWidget {
  const ClassDetailScreen({super.key, required this.classId});

  final String classId;

  @override
  State<ClassDetailScreen> createState() => _ClassDetailScreenState();
}

class _ClassDetailScreenState extends State<ClassDetailScreen> {
  late Future<ClassDetail> _future;
  late Future<List<ClassMaterial>> _materialsFuture;

  @override
  void initState() {
    super.initState();
    _future = _load();
    _materialsFuture = _loadMaterials();
  }

  Future<ClassDetail> _load() =>
      ClassesScope.read(context).detail(widget.classId);

  Future<List<ClassMaterial>> _loadMaterials() =>
      ClassesScope.read(context).listMaterials(widget.classId);

  void _retry() {
    setState(() {
      _future = _load();
      _materialsFuture = _loadMaterials();
    });
  }

  void _retryMaterials() {
    setState(() {
      _materialsFuture = _loadMaterials();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ClassPage(
      title: 'Detail Kelas',
      scrollable: false,
      child: FutureBuilder<ClassDetail>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Padding(
              padding: EdgeInsets.only(top: 64),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            );
          }

          if (snapshot.hasError) {
            final error = snapshot.error;
            return _ErrorView(
              message: error is ApiException
                  ? error.message
                  : 'Terjadi kesalahan. Coba lagi.',
              onRetry: _retry,
            );
          }

          final isTeacher =
              AuthScope.of(context).session?.role == UserRole.teacher;

          return _Content(
            classId: widget.classId,
            detail: snapshot.data!,
            isTeacher: isTeacher,
            materialsFuture: _materialsFuture,
            studentUsername: AuthScope.of(context).session?.username ?? '',
            onRetryMaterials: _retryMaterials,
          );
        },
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: body(14.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          SecondaryButton(label: 'Coba lagi', onPressed: onRetry),
        ],
      ),
    );
  }
}

class _Content extends StatefulWidget {
  const _Content({
    required this.classId,
    required this.detail,
    required this.materialsFuture,
    required this.onRetryMaterials,
    required this.isTeacher,
    required this.studentUsername,
  });

  final String classId;
  final ClassDetail detail;
  final String studentUsername;
  final Future<List<ClassMaterial>> materialsFuture;
  final VoidCallback onRetryMaterials;
  final bool isTeacher;

  @override
  State<_Content> createState() => _ContentState();
}

class _ContentState extends State<_Content> {
  int _selectedTab = 0;
  int _assessmentRevision = 0;
  final GlobalKey<_AnnouncementsSectionState> _announcementsKey =
      GlobalKey<_AnnouncementsSectionState>();

  Widget _buildTab({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final selected = _selectedTab == index;

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() => _selectedTab = index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 11),
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 19,
                  color: selected ? Colors.white : AppColors.textSecondary,
                ),
                const SizedBox(height: 5),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: body(
                    11.5,
                    weight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnnouncementContent() {
    final students = widget.detail.students;
    final code = widget.detail.classRoom.joinCode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _AnnouncementsSection(
          key: _announcementsKey,
          classId: widget.classId,
          isTeacher: widget.isTeacher,
        ),
        if (students != null) ...[
          const SizedBox(height: 28),
          Text('Daftar Siswa (${students.length})', style: heading(18)),
          const SizedBox(height: 10),
          if (students.isEmpty)
            Text(
              'Belum ada siswa. Bagikan kode gabung ke siswa.',
              style: body(14, color: AppColors.textSecondary),
            )
          else
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  for (final student in students) _StudentRow(student: student),
                ],
              ),
            ),
        ],
        if (code != null) ...[
          const SizedBox(height: 24),
          JoinCodeCard(code: code),
        ],
      ],
    );
  }

  Widget _buildSelectedContent() {
    switch (_selectedTab) {
      case 0:
        return _buildAnnouncementContent();
      case 1:
        return _MaterialsSection(
          isTeacher: widget.isTeacher,
          classId: widget.classId,
          future: widget.materialsFuture,
          onRetry: widget.onRetryMaterials,
        );
      default:
        if (widget.isTeacher) {
          return TeacherAssessmentListScreen(
            key: ValueKey(_assessmentRevision),
            classId: widget.classId,
            embedded: true,
          );
        }

        return StudentAssessmentListScreen(
          key: ValueKey(_assessmentRevision),
          classId: widget.classId,
          studentUsername: widget.studentUsername,
          embedded: true,
        );
    }
  }

  Future<void> _handleAdd() async {
    switch (_selectedTab) {
      case 0:
        _announcementsKey.currentState?._addAnnouncement();
        break;
      case 1:
        final created = await context.push<bool>(
          RouteNames.classMaterialCreate(widget.classId),
        );

        if (created == true) {
          widget.onRetryMaterials();
        }
        break;
      default:
        await context.push<void>(
          RouteNames.classAssessmentCreate(widget.classId),
        );

        if (mounted) {
          setState(() {
            _assessmentRevision++;
          });
        }
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    _buildTab(
                      index: 0,
                      icon: Icons.campaign_outlined,
                      label: 'Pengumuman',
                    ),
                    _buildTab(
                      index: 1,
                      icon: Icons.menu_book_outlined,
                      label: 'Materi',
                    ),
                    _buildTab(
                      index: 2,
                      icon: Icons.quiz_outlined,
                      label: 'Assessment',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 88),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: _buildSelectedContent(),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (widget.isTeacher)
          Positioned(
            right: 20,
            bottom: 16,
            child: FloatingActionButton.extended(
              onPressed: _handleAdd,
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 3,
              icon: const Icon(Icons.add_rounded),
              label: Text(switch (_selectedTab) {
                0 => 'Pengumuman',
                1 => 'Materi',
                _ => 'Kuis/Assessment',
              }, style: body(13, color: Colors.white, weight: FontWeight.w700)),
            ),
          ),
      ],
    );
  }
}

class _AnnouncementsSection extends StatefulWidget {
  const _AnnouncementsSection({
    super.key,
    required this.classId,
    required this.isTeacher,
  });

  final String classId;
  final bool isTeacher;

  @override
  State<_AnnouncementsSection> createState() => _AnnouncementsSectionState();
}

class _AnnouncementsSectionState extends State<_AnnouncementsSection> {
  late Future<List<ClassAnnouncement>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<ClassAnnouncement>> _load() {
    return ClassesScope.read(context).listAnnouncements(widget.classId);
  }

  void _refresh() {
    setState(() {
      _future = _load();
    });
  }

  Future<void> _addAnnouncement() async {
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => _CreateAnnouncementDialog(
        onSubmit: (title, body) {
          return ClassesScope.read(context).createAnnouncement(
            classId: widget.classId,
            title: title,
            body: body,
          );
        },
      ),
    );

    if (!mounted) return;

    if (created == true) {
      _refresh();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengumuman berhasil diterbitkan.')),
      );
    }
  }

  Future<void> _editAnnouncement(ClassAnnouncement announcement) async {
    final updated = await showDialog<bool>(
      context: context,
      builder: (_) => _CreateAnnouncementDialog(
        announcement: announcement,
        onSubmit: (title, body) {
          return ClassesScope.read(context).updateAnnouncement(
            classId: widget.classId,
            announcementId: announcement.id,
            title: title,
            body: body,
          );
        },
      ),
    );

    if (!mounted) return;

    if (updated == true) {
      _refresh();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengumuman berhasil diperbarui.')),
      );
    }
  }

  Future<void> _deleteAnnouncement(ClassAnnouncement announcement) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus pengumuman?'),
        content: Text(
          'Pengumuman "${announcement.title}" akan dihapus dan tidak '
          'dapat dilihat lagi oleh siswa.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await ClassesScope.read(context).deleteAnnouncement(
        classId: widget.classId,
        announcementId: announcement.id,
      );

      if (!mounted) return;
      _refresh();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengumuman berhasil dihapus.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is ApiException ? error.message : 'Pengumuman gagal dihapus.',
          ),
        ),
      );
    }
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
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

    final day = local.day.toString().padLeft(2, '0');
    final month = months[local.month - 1];
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return '$day $month ${local.year} • $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Pengumuman', style: heading(18)),
        const SizedBox(height: 12),
        FutureBuilder<List<ClassAnnouncement>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const AppCard(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                ),
              );
            }

            if (snapshot.hasError) {
              final error = snapshot.error;
              return AppCard(
                child: Column(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: AppColors.error,
                      size: 34,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      error is ApiException
                          ? error.message
                          : 'Pengumuman gagal dimuat.',
                      textAlign: TextAlign.center,
                      style: body(13, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: _refresh,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Coba lagi'),
                    ),
                  ],
                ),
              );
            }

            final announcements = snapshot.data ?? [];

            if (announcements.isEmpty) {
              return AppCard(
                child: Column(
                  children: [
                    Icon(
                      Icons.campaign_outlined,
                      size: 38,
                      color: AppColors.primary.withValues(alpha: 0.7),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Belum ada pengumuman',
                      style: body(14, weight: FontWeight.w800),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      widget.isTeacher
                          ? 'Bagikan informasi penting kepada siswa melalui '
                                'pengumuman kelas.'
                          : 'Guru belum membagikan pengumuman di kelas ini.',
                      textAlign: TextAlign.center,
                      style: body(12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: [
                for (var i = 0; i < announcements.length; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  _AnnouncementCard(
                    announcement: announcements[i],
                    dateLabel: _formatDate(announcements[i].createdAt),
                    onEdit: announcements[i].isMine
                        ? () => _editAnnouncement(announcements[i])
                        : null,
                    onDelete: announcements[i].isMine
                        ? () => _deleteAnnouncement(announcements[i])
                        : null,
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  const _AnnouncementCard({
    required this.announcement,
    required this.dateLabel,
    this.onEdit,
    this.onDelete,
  });

  final ClassAnnouncement announcement;
  final String dateLabel;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return AppCard(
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
                  color: AppColors.accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.campaign_outlined,
                  color: AppColors.accent,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      announcement.title,
                      style: body(14, weight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      announcement.authorName,
                      style: body(12, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      dateLabel,
                      style: body(11, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              if (onEdit != null)
                IconButton(
                  tooltip: 'Edit pengumuman',
                  onPressed: onEdit,
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.primary,
                  ),
                ),
              if (onDelete != null)
                IconButton(
                  tooltip: 'Hapus pengumuman',
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.error,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),
          SelectableText(
            announcement.body,
            style: body(13.5, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _CreateAnnouncementDialog extends StatefulWidget {
  const _CreateAnnouncementDialog({required this.onSubmit, this.announcement});

  final Future<ClassAnnouncement> Function(String title, String body) onSubmit;
  final ClassAnnouncement? announcement;

  bool get isEditing => announcement != null;

  @override
  State<_CreateAnnouncementDialog> createState() =>
      _CreateAnnouncementDialogState();
}

class _CreateAnnouncementDialogState extends State<_CreateAnnouncementDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final announcement = widget.announcement;
    if (announcement != null) {
      _titleController.text = announcement.title;
      _bodyController.text = announcement.body;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await widget.onSubmit(
        _titleController.text.trim(),
        _bodyController.text.trim(),
      );

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error is ApiException
            ? error.message
            : 'Pengumuman gagal disimpan. Coba lagi.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.isEditing ? 'Edit Pengumuman' : 'Tambah Pengumuman'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  controller: _titleController,
                  label: 'Judul pengumuman',
                  hint: 'Contoh: Informasi jadwal pembelajaran',
                  icon: Icons.title_rounded,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    if (text.length < 2) {
                      return 'Judul minimal 2 karakter.';
                    }
                    if (text.length > 100) {
                      return 'Judul maksimal 100 karakter.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                Text(
                  'Isi pengumuman',
                  style: body(13, weight: FontWeight.w700),
                ),
                const SizedBox(height: 7),
                TextFormField(
                  controller: _bodyController,
                  minLines: 4,
                  maxLines: 7,
                  maxLength: 5000,
                  enabled: !_isLoading,
                  style: body(14),
                  decoration: InputDecoration(
                    hintText: 'Tuliskan informasi untuk siswa...',
                    hintStyle: body(13, color: AppColors.textSecondary),
                    filled: true,
                    fillColor: AppColors.surface,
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
                        width: 1.6,
                      ),
                    ),
                  ),
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    if (text.isEmpty) {
                      return 'Isi pengumuman wajib diisi.';
                    }
                    if (text.length > 5000) {
                      return 'Isi maksimal 5000 karakter.';
                    }
                    return null;
                  },
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(_errorMessage!, style: body(12, color: AppColors.error)),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        SizedBox(
          width: 145,
          child: PrimaryButton(
            label: widget.isEditing ? 'Simpan Perubahan' : 'Terbitkan',
            isLoading: _isLoading,
            onPressed: _isLoading ? null : _submit,
          ),
        ),
      ],
    );
  }
}

class _StudentRow extends StatelessWidget {
  const _StudentRow({required this.student});

  final ClassStudent student;

  @override
  Widget build(BuildContext context) {
    final name = student.displayName;
    final initial = name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primarySoft,
            child: Text(initial, style: heading(16, color: AppColors.primary)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: body(14.5, weight: FontWeight.w800),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '@${student.username}',
                  style: body(12.5, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MaterialsSection extends StatelessWidget {
  const _MaterialsSection({
    required this.classId,
    required this.future,
    required this.onRetry,
    required this.isTeacher,
  });

  final String classId;
  final Future<List<ClassMaterial>> future;
  final VoidCallback onRetry;
  final bool isTeacher;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text('Materi Pembelajaran', style: heading(18))),
          ],
        ),
        const SizedBox(height: 10),
        FutureBuilder<List<ClassMaterial>>(
          future: future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const AppCard(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                ),
              );
            }

            if (snapshot.hasError) {
              final error = snapshot.error;
              final message = error is ApiException
                  ? error.message
                  : 'Materi gagal dimuat. Silakan coba lagi.';

              return AppCard(
                child: Column(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: AppColors.error,
                      size: 32,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: body(13, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    SecondaryButton(
                      label: 'Muat ulang materi',
                      onPressed: onRetry,
                    ),
                  ],
                ),
              );
            }

            final materials = snapshot.data ?? [];

            if (materials.isEmpty) {
              return AppCard(
                child: Column(
                  children: [
                    Icon(
                      Icons.menu_book_outlined,
                      size: 36,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Belum ada materi',
                      style: body(14, weight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Materi yang dibagikan guru akan muncul di sini.',
                      textAlign: TextAlign.center,
                      style: body(12.5, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: [
                for (var i = 0; i < materials.length; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  _MaterialCard(
                    classId: classId,
                    material: materials[i],
                    isTeacher: isTeacher,
                    onRefresh: onRetry,
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _MaterialCard extends StatelessWidget {
  const _MaterialCard({
    required this.classId,
    required this.material,
    required this.isTeacher,
    required this.onRefresh,
  });

  final String classId;
  final ClassMaterial material;
  final bool isTeacher;
  final VoidCallback onRefresh;

  String get _progressLabel {
    switch (material.progressStatus) {
      case 'in_progress':
        return 'Sedang Dipelajari';
      case 'completed':
        return 'Selesai';
      default:
        return 'Belum Dipelajari';
    }
  }

  IconData get _progressIcon {
    switch (material.progressStatus) {
      case 'in_progress':
        return Icons.pending_outlined;
      case 'completed':
        return Icons.check_circle_outline_rounded;
      default:
        return Icons.radio_button_unchecked_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () async {
        await context.push(
          RouteNames.classMaterialDetail(classId, material.id),
        );
        onRefresh();
      },
      child: AppCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primarySoft.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    material.title,
                    style: body(14.5, weight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatDate(material.createdAt),
                    style: body(12, color: AppColors.textSecondary),
                  ),
                  if (material.attachments.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      '${material.attachments.length} lampiran',
                      style: body(12, color: AppColors.textSecondary),
                    ),
                  ],
                  if (!isTeacher) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(_progressIcon, size: 15, color: AppColors.primary),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            _progressLabel,
                            style: body(
                              11.5,
                              color: AppColors.primary,
                              weight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

String _formatDate(DateTime date) {
  final local = date.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  final year = local.year;

  return '$day/$month/$year';
}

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
import '../../data/models/class_room.dart';
import '../../data/models/class_material.dart';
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

class _Content extends StatelessWidget {
  const _Content({
    required this.classId,
    required this.detail,
    required this.materialsFuture,
    required this.onRetryMaterials,
    required this.isTeacher,
  });

  final String classId;
  final ClassDetail detail;
  final Future<List<ClassMaterial>> materialsFuture;
  final VoidCallback onRetryMaterials;
  final bool isTeacher;

  @override
  Widget build(BuildContext context) {
    final room = detail.classRoom;
    final description = room.description;
    final code = room.joinCode;
    final students = detail.students;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. KETERANGAN KELAS
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(room.name, style: heading(24)),
              if (description != null && description.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  description,
                  style: body(14.5, color: AppColors.textSecondary),
                ),
              ],
              const SizedBox(height: 14),
              Text(
                'Guru: ${room.teacherName}',
                style: body(14, weight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              Text(
                '${room.memberCount} siswa',
                style: body(14, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),

        // 2. PENGUMUMAN
        const SizedBox(height: 24),
        const _AnnouncementsSection(),

        // 3. MATERI
        const SizedBox(height: 24),
        _MaterialsSection(
          isTeacher: isTeacher,
          classId: classId,
          future: materialsFuture,
          onRetry: onRetryMaterials,
        ),

        // 4. ASSESSMENT
        const SizedBox(height: 24),
        _AssessmentEntryCard(classId: classId, isTeacher: isTeacher),

        // 5. DAFTAR SISWA
        if (students != null) ...[
          const SizedBox(height: 24),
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

        // 6. KODE GABUNG
        if (code != null) ...[
          const SizedBox(height: 24),
          JoinCodeCard(code: code),
        ],
      ],
    );
  }
}

class _AnnouncementsSection extends StatelessWidget {
  const _AnnouncementsSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Pengumuman', style: heading(18)),
        const SizedBox(height: 10),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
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
                          'Informasi Pembelajaran',
                          style: body(14, weight: FontWeight.w800),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Contoh pengumuman',
                          style: body(12, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.notifications_active_outlined,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Selamat datang di kelas! Jangan lupa memeriksa materi '
                'dan informasi pembelajaran yang dibagikan oleh guru.',
                style: body(13.5, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AssessmentEntryCard extends StatelessWidget {
  const _AssessmentEntryCard({required this.classId, required this.isTeacher});

  final String classId;
  final bool isTeacher;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => context.push(RouteNames.classAssessmentList(classId)),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.quiz_outlined,
                color: AppColors.primary,
                size: 23,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Assessment', style: heading(16)),
                  const SizedBox(height: 4),
                  Text(
                    isTeacher
                        ? 'Kelola kuis, soal, dan hasil pengerjaan siswa.'
                        : 'Lihat dan kerjakan Assessment yang diberikan oleh guru.',
                    style: body(12, color: AppColors.textSecondary),
                  ),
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
            if (isTeacher)
              OutlinedButton.icon(
                onPressed: () async {
                  final created = await context.push<bool>(
                    RouteNames.classMaterialCreate(classId),
                  );

                  if (created == true) {
                    onRetry();
                  }
                },
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Tambah Materi'),
              ),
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

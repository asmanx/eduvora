import 'package:flutter/material.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/secondary_button.dart';
import '../../../../features/auth/data/models/user_role.dart';
import '../../../../features/auth/presentation/auth_scope.dart';
import '../../data/models/class_material.dart';
import '../classes_scope.dart';
import '../widgets/class_page.dart';
import '../widgets/material_attachment_row.dart';

class ClassMaterialDetailScreen extends StatefulWidget {
  const ClassMaterialDetailScreen({
    super.key,
    required this.classId,
    required this.materialId,
  });

  final String classId;
  final String materialId;

  @override
  State<ClassMaterialDetailScreen> createState() =>
      _ClassMaterialDetailScreenState();
}

class _ClassMaterialDetailScreenState extends State<ClassMaterialDetailScreen> {
  late Future<ClassMaterial> _future;
  bool _initialized = false;
  bool _trackProgress = false;
  bool _isCompleting = false;
  MaterialProgress? _updatedProgress;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_initialized) return;
    _initialized = true;

    _trackProgress = AuthScope.of(context).session?.role == UserRole.student;
    _future = _load();
  }

  Future<ClassMaterial> _load() {
    return ClassesScope.read(context).openMaterial(
      classId: widget.classId,
      materialId: widget.materialId,
      trackProgress: _trackProgress,
    );
  }

  void _retry() {
    setState(() {
      _updatedProgress = null;
      _future = _load();
    });
  }

  Future<void> _complete() async {
    if (!_trackProgress || _isCompleting) return;

    setState(() => _isCompleting = true);

    try {
      final progress = await ClassesScope.read(context).completeMaterial(
        classId: widget.classId,
        materialId: widget.materialId,
      );

      if (!mounted) return;
      setState(() => _updatedProgress = progress);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Materi berhasil ditandai selesai.')),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memperbarui progres materi.')),
      );
    } finally {
      if (mounted) setState(() => _isCompleting = false);
    }
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    return '$day/$month/${local.year}';
  }

  @override
  Widget build(BuildContext context) {
    return ClassPage(
      title: 'Detail Materi',
      child: FutureBuilder<ClassMaterial>(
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
            return AppCard(
              child: Column(
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: AppColors.error,
                    size: 36,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    error is ApiException
                        ? error.message
                        : 'Materi gagal dimuat. Silakan coba lagi.',
                    textAlign: TextAlign.center,
                    style: body(14, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 14),
                  SecondaryButton(label: 'Coba lagi', onPressed: _retry),
                ],
              ),
            );
          }

          final material = snapshot.data!;
          final progress = _updatedProgress ?? material.progress;
          final isCompleted = progress?.isCompleted ?? false;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(material.title, style: heading(22)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _formatDate(material.createdAt),
                          style: body(12.5, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    if (_trackProgress) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isCompleted
                                  ? Icons.check_circle_rounded
                                  : Icons.pending_outlined,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                isCompleted
                                    ? 'Selesai Dipelajari'
                                    : 'Sedang Dipelajari',
                                style: body(
                                  13,
                                  color: AppColors.primary,
                                  weight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Isi Materi', style: heading(17)),
                    const SizedBox(height: 12),
                    if ((material.body ?? '').trim().isEmpty)
                      Text(
                        'Tidak ada isi materi tambahan.',
                        style: body(13.5, color: AppColors.textSecondary),
                      )
                    else
                      SelectableText(
                        material.body!.trim(),
                        style: body(14, color: AppColors.textPrimary),
                      ),
                  ],
                ),
              ),
              if (material.attachments.isNotEmpty) ...[
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lampiran (${material.attachments.length})',
                        style: heading(17),
                      ),
                      const SizedBox(height: 8),
                      for (final attachment in material.attachments)
                        MaterialAttachmentRow(
                          classId: widget.classId,
                          materialId: material.id,
                          attachment: attachment,
                        ),
                    ],
                  ),
                ),
              ],
              if (_trackProgress && !isCompleted) ...[
                const SizedBox(height: 20),
                SizedBox(
                  height: 50,
                  child: FilledButton.icon(
                    onPressed: _isCompleting ? null : _complete,
                    icon: _isCompleting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_rounded),
                    label: Text(
                      _isCompleting ? 'Menyimpan progres...' : 'Tandai Selesai',
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

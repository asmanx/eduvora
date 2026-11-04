import 'package:flutter/material.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/secondary_button.dart';
import '../../data/models/class_room.dart';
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

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<ClassDetail> _load() =>
      ClassesScope.read(context).detail(widget.classId);

  void _retry() => setState(() => _future = _load());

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
          return _Content(detail: snapshot.data!);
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
  const _Content({required this.detail});

  final ClassDetail detail;

  @override
  Widget build(BuildContext context) {
    final room = detail.classRoom;
    final description = room.description;
    final code = room.joinCode;
    final students = detail.students;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
        if (code != null) ...[
          const SizedBox(height: 16),
          JoinCodeCard(code: code),
        ],
        if (students != null) ...[
          const SizedBox(height: 24),
          Text('Siswa (${students.length})', style: heading(18)),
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
                children: [for (final s in students) _StudentRow(student: s)],
              ),
            ),
        ],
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

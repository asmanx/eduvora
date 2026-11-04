import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../auth/data/models/user_role.dart';
import '../../../auth/presentation/auth_scope.dart';
import '../classes_controller.dart';
import '../classes_scope.dart';
import '../widgets/class_tile.dart';

class ClassListScreen extends StatelessWidget {
  const ClassListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ClassesScope.of(context);
    final isTeacher = AuthScope.of(context).session?.role == UserRole.teacher;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.textPrimary,
        title: Text(
          isTeacher ? 'Kelas yang Diampu' : 'Kelas Saya',
          style: heading(20),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(
          isTeacher ? RouteNames.classCreate : RouteNames.classJoin,
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: Icon(isTeacher ? Icons.add_rounded : Icons.login_rounded),
        label: Text(
          isTeacher ? 'Buat Kelas' : 'Gabung Kelas',
          style: body(14.5, color: Colors.white, weight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.load,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                children: _items(context, controller, isTeacher),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _items(
    BuildContext context,
    ClassesController controller,
    bool isTeacher,
  ) {
    final classes = controller.classes;

    if (classes.isEmpty) {
      if (controller.status == LoadStatus.error) {
        return [
          _Message(
            text: controller.error ?? 'Gagal memuat kelas.',
            actionLabel: 'Coba lagi',
            onAction: controller.load,
          ),
        ];
      }
      if (controller.status != LoadStatus.loaded) {
        return const [
          Padding(
            padding: EdgeInsets.only(top: 64),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          ),
        ];
      }
      return [
        _Message(
          text: isTeacher ? 'Belum ada kelas. Ketuk Buat Kelas untuk memulai.' : 'Belum ada kelas. Ketuk Gabung Kelas dan masukkan kode dari gurumu.',
        ),
      ];
    }

    return [
      for (final item in classes)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: ClassTile(
            classRoom: item,
            showCode: isTeacher,
            onTap: () => context.push(RouteNames.classDetail(item.id)),
          ),
        ),
    ];
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.actionLabel, this.onAction});

  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 56),
      child: Column(
        children: [
          const Icon(
            Icons.class_rounded,
            size: 44,
            color: AppColors.primarySoft,
          ),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: body(14.5, color: AppColors.textSecondary),
          ),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              child: Text(
                actionLabel!,
                style: body(
                  14,
                  color: AppColors.primary,
                  weight: FontWeight.w800,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../auth/data/models/user_role.dart';
import '../../../auth/presentation/auth_scope.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final session = auth.session;

    if (session == null) {
      return const Scaffold(
        backgroundColor: AppColors.bg,
        body: Center(child: Text('Sesi pengguna tidak ditemukan.')),
      );
    }

    final isStudent = session.role == UserRole.student;

    if (isStudent &&
        session.hasAvatar &&
        auth.avatarBytes == null &&
        !auth.isAvatarLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          auth.loadAvatar();
        }
      });
    }
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 760;
            final horizontalPadding = constraints.maxWidth < 600 ? 20.0 : 32.0;

            return SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: 32,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Profil Saya', style: heading(26)),
                        const SizedBox(height: 6),
                        Text(
                          'Kenali dan kelola identitas akun Eduvora kamu.',
                          style: body(14, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 28),
                        _ProfileHero(
                          displayName: session.displayName,
                          username: session.username,
                          role: session.role.label,
                          description: session.role.description,
                          avatarImage: auth.avatarBytes == null
                              ? null
                              : MemoryImage(auth.avatarBytes!),
                          onChangeAvatar: isStudent
                              ? () => _pickAvatar(context)
                              : null,
                        ),
                        const SizedBox(height: 28),
                        if (isWide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 3,
                                child: _AccountInformation(
                                  displayName: session.displayName,
                                  username: session.username,
                                  role: session.role.label,
                                ),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                flex: 2,
                                child: _AccountAction(
                                  isStudent: isStudent,
                                  onEditProfile: () =>
                                      _showEditProfileDialog(context),
                                  onChangePassword: () =>
                                      _showChangePasswordDialog(context),
                                  onSignOut: () =>
                                      AuthScope.read(context).signOut(),
                                ),
                              ),
                            ],
                          )
                        else
                          Column(
                            children: [
                              _AccountInformation(
                                displayName: session.displayName,
                                username: session.username,
                                role: session.role.label,
                              ),
                              const SizedBox(height: 20),
                              _AccountAction(
                                isStudent: isStudent,
                                onEditProfile: () =>
                                    _showEditProfileDialog(context),
                                onChangePassword: () =>
                                    _showChangePasswordDialog(context),
                                onSignOut: () =>
                                    AuthScope.read(context).signOut(),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _pickAvatar(BuildContext context) async {
    const maxBytes = 5 * 1024 * 1024;

    try {
      final result = await FilePicker.pickFiles(type: FileType.image);

      if (!context.mounted || result.isEmpty) return;

      final file = result.first;
      final extension = file.extension?.toLowerCase() ?? '';

      if (!{'jpg', 'jpeg', 'png'}.contains(extension)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Format foto harus JPG, JPEG, atau PNG.'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      final size = await file.length();

      if (!context.mounted) return;

      if (size == null || size <= 0 || size > maxBytes) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ukuran foto maksimal 5 MB.'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      final bytes = await file.readAsBytes();

      if (!context.mounted) return;

      if (bytes.isEmpty || bytes.length > maxBytes) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Foto tidak valid atau melebihi 5 MB.'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      final auth = AuthScope.read(context);

      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const AlertDialog(
          content: Row(
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
              SizedBox(width: 18),
              Expanded(child: Text('Mengunggah foto profil...')),
            ],
          ),
        ),
      );

      try {
        await auth.uploadAvatar(name: file.name, bytes: bytes);

        if (!context.mounted) return;

        Navigator.of(context, rootNavigator: true).pop();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Foto profil berhasil diperbarui.'),
            backgroundColor: AppColors.success,
          ),
        );
      } catch (error) {
        if (!context.mounted) return;

        Navigator.of(context, rootNavigator: true).pop();

        final message = error is ApiException
            ? error.message
            : 'Foto profil gagal diunggah. Silakan coba lagi.';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: AppColors.error),
        );
      }
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto gagal dipilih. Silakan coba lagi.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _showEditProfileDialog(BuildContext context) async {
    final session = AuthScope.read(context).session;
    if (session == null) return;

    final nameController = TextEditingController(text: session.displayName);
    final usernameController = TextEditingController(text: session.username);
    final formKey = GlobalKey<FormState>();

    String? serverError;
    bool saving = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              title: Text('Edit Profil', style: heading(21)),
              content: SizedBox(
                width: 420,
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppTextField(
                        controller: nameController,
                        label: 'Nama Lengkap',
                        hint: 'Masukkan nama lengkap',
                        icon: Icons.person_outline_rounded,
                        enabled: !saving,
                        onChanged: (_) =>
                            setDialogState(() => serverError = null),
                        validator: (value) {
                          final text = (value ?? '').trim();
                          if (text.length < 2 || text.length > 50) {
                            return 'Nama harus terdiri dari 2-50 karakter.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: usernameController,
                        label: 'Username',
                        hint: 'Masukkan username',
                        icon: Icons.alternate_email_rounded,
                        enabled: !saving,
                        autocorrect: false,
                        onChanged: (_) =>
                            setDialogState(() => serverError = null),
                        validator: (value) {
                          final username = (value ?? '').trim();
                          if (!RegExp(
                            r'^[A-Za-z][A-Za-z0-9_]{1,28}[A-Za-z0-9]$',
                          ).hasMatch(username)) {
                            return 'Username 3-30 karakter, diawali huruf.';
                          }
                          return null;
                        },
                      ),
                      if (serverError != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          serverError!,
                          style: body(12, color: AppColors.error),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving ? null : () => Navigator.pop(dialogContext),
                  child: Text(
                    'Batal',
                    style: body(14, color: AppColors.textSecondary),
                  ),
                ),
                FilledButton(
                  onPressed: saving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;

                          setDialogState(() => saving = true);

                          try {
                            await AuthScope.read(context).updateProfile(
                              displayName: nameController.text.trim(),
                              username: usernameController.text.trim(),
                            );

                            if (!dialogContext.mounted) return;
                            Navigator.pop(dialogContext);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Profil berhasil diperbarui.'),
                                backgroundColor: AppColors.success,
                              ),
                            );
                          } on ApiException catch (error) {
                            if (!dialogContext.mounted) return;
                            setDialogState(() {
                              saving = false;
                              serverError = error.message;
                            });
                          } catch (_) {
                            if (!dialogContext.mounted) return;
                            setDialogState(() {
                              saving = false;
                              serverError =
                                  'Terjadi kesalahan. Silakan coba lagi.';
                            });
                          }
                        },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Simpan',
                          style: body(14, weight: FontWeight.w800),
                        ),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    usernameController.dispose();
  }

  Future<void> _showChangePasswordDialog(BuildContext context) async {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    String? serverError;
    bool saving = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              title: Text('Ubah Password', style: heading(21)),
              content: SizedBox(
                width: 420,
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppTextField(
                          controller: currentController,
                          label: 'Password Saat Ini',
                          hint: 'Masukkan password saat ini',
                          icon: Icons.lock_outline_rounded,
                          isPassword: true,
                          enabled: !saving,
                          onChanged: (_) =>
                              setDialogState(() => serverError = null),
                          validator: (value) {
                            if ((value ?? '').isEmpty) {
                              return 'Password saat ini wajib diisi.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          controller: newController,
                          label: 'Password Baru',
                          hint: 'Minimal 8 karakter',
                          icon: Icons.lock_reset_rounded,
                          isPassword: true,
                          enabled: !saving,
                          validator: (value) {
                            if ((value ?? '').length < 8) {
                              return 'Password baru minimal 8 karakter.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          controller: confirmController,
                          label: 'Konfirmasi Password Baru',
                          hint: 'Ulangi password baru',
                          icon: Icons.verified_user_outlined,
                          isPassword: true,
                          enabled: !saving,
                          validator: (value) {
                            if (value != newController.text) {
                              return 'Konfirmasi password tidak sama.';
                            }
                            return null;
                          },
                        ),
                        if (serverError != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            serverError!,
                            style: body(12, color: AppColors.error),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving ? null : () => Navigator.pop(dialogContext),
                  child: Text(
                    'Batal',
                    style: body(14, color: AppColors.textSecondary),
                  ),
                ),
                FilledButton(
                  onPressed: saving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;

                          setDialogState(() => saving = true);

                          try {
                            await AuthScope.read(context).changePassword(
                              currentPassword: currentController.text,
                              newPassword: newController.text,
                            );

                            if (!dialogContext.mounted) return;
                            Navigator.pop(dialogContext);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Password berhasil diperbarui.'),
                                backgroundColor: AppColors.success,
                              ),
                            );
                          } on ApiException catch (error) {
                            if (!dialogContext.mounted) return;
                            setDialogState(() {
                              saving = false;
                              serverError = error.message;
                            });
                          } catch (_) {
                            if (!dialogContext.mounted) return;
                            setDialogState(() {
                              saving = false;
                              serverError =
                                  'Terjadi kesalahan. Silakan coba lagi.';
                            });
                          }
                        },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Simpan',
                          style: body(14, weight: FontWeight.w800),
                        ),
                ),
              ],
            );
          },
        );
      },
    );

    currentController.dispose();
    newController.dispose();
    confirmController.dispose();
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({
    required this.displayName,
    required this.username,
    required this.role,
    required this.description,
    required this.avatarImage,
    required this.onChangeAvatar,
  });

  final String displayName;
  final String username;
  final String role;
  final String description;
  final ImageProvider? avatarImage;
  final VoidCallback? onChangeAvatar;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 480;
        final avatarSize = compact ? 76.0 : 100.0;

        return Container(
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: const LinearGradient(
              colors: [AppColors.primary, Color(0xFF8175F2), Color(0xFF9B8CF5)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.22),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: -35,
                top: -65,
                child: _DecorationCircle(size: 190),
              ),
              Positioned(
                right: 110,
                bottom: -85,
                child: _DecorationCircle(size: 150),
              ),
              Padding(
                padding: EdgeInsets.all(compact ? 22 : 32),
                child: Row(
                  children: [
                    Container(
                      width: avatarSize + 8,
                      height: avatarSize + 8,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.6),
                          width: 2,
                        ),
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          CircleAvatar(
                            radius: avatarSize / 2,
                            backgroundColor: Colors.white,
                            backgroundImage: avatarImage,
                            child: avatarImage == null
                                ? Icon(
                                    Icons.person_rounded,
                                    color: AppColors.primary,
                                    size: avatarSize * 0.62,
                                  )
                                : null,
                          ),
                          if (onChangeAvatar != null)
                            Positioned(
                              right: -3,
                              bottom: -3,
                              child: Material(
                                color: AppColors.accent,
                                shape: const CircleBorder(),
                                elevation: 3,
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: onChangeAvatar,
                                  child: const Padding(
                                    padding: EdgeInsets.all(8),
                                    child: Icon(
                                      Icons.camera_alt_rounded,
                                      size: 17,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(width: compact ? 16 : 24),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SELAMAT DATANG',
                            style: body(
                              10,
                              color: Colors.white.withValues(alpha: 0.8),
                              weight: FontWeight.w800,
                            ).copyWith(letterSpacing: 1.5),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            displayName,
                            style: heading(
                              compact ? 19 : 25,
                              color: Colors.white,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '@$username',
                            style: body(
                              compact ? 12 : 14,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Text(
                                  role,
                                  style: body(
                                    11,
                                    color: AppColors.primary,
                                    weight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Text(
                                description,
                                style: body(
                                  11,
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DecorationCircle extends StatelessWidget {
  const _DecorationCircle({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.07),
      ),
    );
  }
}

class _AccountInformation extends StatelessWidget {
  const _AccountInformation({
    required this.displayName,
    required this.username,
    required this.role,
  });

  final String displayName;
  final String username;
  final String role;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Informasi Akun', style: heading(17)),
                    const SizedBox(height: 3),
                    Text(
                      'Identitas akun kamu',
                      style: body(12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _AccountInfoRow(
            icon: Icons.badge_outlined,
            label: 'Nama Lengkap',
            value: displayName,
          ),
          const Divider(height: 28, color: AppColors.border),
          _AccountInfoRow(
            icon: Icons.alternate_email_rounded,
            label: 'Username',
            value: username,
          ),
          const Divider(height: 28, color: AppColors.border),
          _AccountInfoRow(
            icon: Icons.school_outlined,
            label: 'Jenis Pengguna',
            value: role,
          ),
        ],
      ),
    );
  }
}

class _AccountInfoRow extends StatelessWidget {
  const _AccountInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 21, color: AppColors.primary),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: body(12, color: AppColors.textSecondary)),
              const SizedBox(height: 5),
              Text(
                value,
                style: body(14, weight: FontWeight.w800),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AccountAction extends StatelessWidget {
  const _AccountAction({
    required this.isStudent,
    required this.onEditProfile,
    required this.onChangePassword,
    required this.onSignOut,
  });

  final bool isStudent;
  final VoidCallback onEditProfile;
  final VoidCallback onChangePassword;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Aksi Akun', style: heading(17)),
          const SizedBox(height: 5),
          Text(
            'Kelola informasi dan sesi akun Eduvora.',
            style: body(12, color: AppColors.textSecondary),
          ),
          if (isStudent) ...[
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onEditProfile,
                icon: const Icon(Icons.edit_outlined, size: 19),
                label: const Text('Edit Profil'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onChangePassword,
                icon: const Icon(Icons.lock_reset_rounded, size: 19),
                label: const Text('Ubah Password'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Pastikan kamu sudah menyelesaikan aktivitas sebelum keluar dari akun.',
                    style: body(12, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onSignOut,
              icon: const Icon(Icons.logout_rounded, size: 19),
              label: const Text('Keluar dari Akun'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: BorderSide(color: AppColors.error.withValues(alpha: 0.6)),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

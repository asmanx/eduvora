import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../auth/presentation/auth_scope.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = AuthScope.of(context).session;

    if (session == null) {
      return const Scaffold(
        backgroundColor: AppColors.bg,
        body: Center(child: Text('Sesi pengguna tidak ditemukan.')),
      );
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
                                  onSignOut: () async {
                                    await AuthScope.read(context).signOut();
                                  },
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
                                onSignOut: () async {
                                  await AuthScope.read(context).signOut();
                                },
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
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({
    required this.displayName,
    required this.username,
    required this.role,
    required this.description,
  });

  final String displayName;
  final String username;
  final String role;
  final String description;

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
                      child: CircleAvatar(
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.person_rounded,
                          color: AppColors.primary,
                          size: avatarSize * 0.62,
                        ),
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
  const _AccountAction({required this.onSignOut});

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
            'Kelola sesi penggunaan akun Eduvora.',
            style: body(12, color: AppColors.textSecondary),
          ),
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

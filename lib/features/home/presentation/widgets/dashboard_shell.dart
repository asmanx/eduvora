import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/brand_decor.dart';
import '../../../auth/data/models/auth_session.dart';
import '../../../auth/presentation/auth_scope.dart';

/// Kerangka dashboard bersama untuk siswa dan guru.
class DashboardShell extends StatelessWidget {
  const DashboardShell({
    super.key,
    required this.session,
    required this.tagline,
    required this.cards,
    this.topContent,
  });
  static const _gap = 18.0;

  final AuthSession session;
  final String tagline;
  final List<Widget> cards;
  final Widget? topContent;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          _Header(
            session: session,
            tagline: tagline,
            onSignOut: () => AuthScope.read(context).signOut(),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 30, 20, 40),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1000.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (topContent != null) ...[
                        topContent!,
                        const SizedBox(height: 28),
                      ],
                      Text('Ringkasan Aktivitas', style: heading(23)),
                      const SizedBox(height: 5),
                      Text(
                        'Semua aktivitas pembelajaranmu dalam satu tempat.',
                        style: body(14, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 22),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.maxWidth;

                          final columns = width >= 900
                              ? 3
                              : width >= 580
                              ? 2
                              : 1;

                          final cardWidth =
                              (width - _gap * (columns - 1)) / columns;

                          return Wrap(
                            spacing: _gap,
                            runSpacing: _gap,
                            children: [
                              for (final card in cards)
                                SizedBox(width: cardWidth, child: card),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 36),
                      Center(
                        child: Text(
                          'Eduvora • Belajar, Bertumbuh, Berkarya',
                          textAlign: TextAlign.center,
                          style: body(12, color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.session,
    required this.tagline,
    required this.onSignOut,
  });

  final AuthSession session;
  final String tagline;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        gradient: kBrandGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: Stack(
        children: [
          const Positioned(top: -55, right: -30, child: BrandBubble(180)),
          const Positioned(bottom: -55, left: -30, child: BrandBubble(140)),
          SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000.0),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 36),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const LogoPill(),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: onSignOut,
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              backgroundColor: Colors.white.withValues(
                                alpha: 0.15,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.logout_rounded, size: 17),
                            label: Text(
                              'Keluar',
                              style: body(
                                13,
                                color: Colors.white,
                                weight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Text(
                          session.role.label,
                          style: body(
                            12,
                            color: Colors.white,
                            weight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Halo, ${session.displayName}!',
                        style: heading(30, color: Colors.white),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 550),
                        child: Text(
                          tagline,
                          style: body(
                            14.5,
                            color: Colors.white.withValues(alpha: 0.92),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

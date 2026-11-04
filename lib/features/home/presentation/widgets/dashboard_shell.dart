import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/brand_decor.dart';
import '../../../../shared/widgets/secondary_button.dart';
import '../../../auth/data/models/auth_session.dart';
import '../../../auth/presentation/auth_scope.dart';
import 'summary_card.dart';

class DashboardItem {
  const DashboardItem({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color color;
}

/// Kerangka dashboard bersama: header gradasi, kartu ringkasan, tombol keluar.
/// Dashboard siswa dan guru hanya berbeda pada [tagline] dan [items].
class DashboardShell extends StatelessWidget {
  const DashboardShell({
    super.key,
    required this.session,
    required this.tagline,
    required this.items,
  });

  static const _maxWidth = 760.0;
  static const _gap = 16.0;

  final AuthSession session;
  final String tagline;
  final List<DashboardItem> items;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          _Header(session: session, tagline: tagline),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxWidth),
                  child: Column(
                    children: [
                      LayoutBuilder(
                        builder: (context, box) {
                          final columns = box.maxWidth >= 560 ? 3 : 1;
                          final cardWidth =
                              (box.maxWidth - _gap * (columns - 1)) / columns;
                          return Wrap(
                            spacing: _gap,
                            runSpacing: _gap,
                            children: [
                              for (final item in items)
                                SizedBox(
                                  width: cardWidth,
                                  child: SummaryCard(
                                    icon: item.icon,
                                    title: item.title,
                                    description: item.description,
                                    color: item.color,
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 28),
                      SizedBox(
                        width: 200,
                        child: SecondaryButton(
                          label: 'Keluar',
                          onPressed: () => AuthScope.read(context).signOut(),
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
  const _Header({required this.session, required this.tagline});

  final AuthSession session;
  final String tagline;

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
          const Positioned(top: -40, right: -30, child: BrandBubble(160)),
          const Positioned(bottom: -30, left: -20, child: BrandBubble(110)),
          SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: DashboardShell._maxWidth,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const LogoPill(),
                      const SizedBox(height: 24),
                      Text(
                        'Halo, ${session.displayName}!',
                        style: heading(28, color: Colors.white),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          session.role.label,
                          style: body(
                            12.5,
                            color: Colors.white,
                            weight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        tagline,
                        style: body(
                          14.5,
                          color: Colors.white.withValues(alpha: 0.9),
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

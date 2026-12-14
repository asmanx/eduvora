import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/brand_decor.dart';

const double _wideBreakpoint = 900;

/// Kerangka login & register (Desain A, konsep header melengkung).
///
/// - Lebar < 900: header gradasi melengkung + kartu form menumpuk.
/// - Lebar >= 900: panel brand di kiri, form di kanan.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.centerForm = false,
    this.showNarrowHeaderText = true,
  });

  final String title;
  final String subtitle;
  final Widget child;

  /// true: kartu form diletakkan di tengah sisa ruang (tanpa menumpuk di
  /// header). Cocok untuk form pendek seperti login.
  final bool centerForm;
  final bool showNarrowHeaderText;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= _wideBreakpoint) {
            return _WideLayout(title: title, subtitle: subtitle, child: child);
          }
          return _NarrowLayout(
            title: title,
            subtitle: subtitle,
            centerForm: centerForm,
            showHeaderText: showNarrowHeaderText,
            child: child,
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Layout mobile / tablet
// ---------------------------------------------------------------------------

class _NarrowLayout extends StatelessWidget {
  const _NarrowLayout({
    required this.title,
    required this.subtitle,
    required this.centerForm,
    required this.showHeaderText,
    required this.child,
  });

  final String title;
  final String subtitle;
  final bool centerForm;
  final bool showHeaderText;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    final card = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: AppCard(padding: const EdgeInsets.all(22), child: child),
    );

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            clipBehavior: Clip.hardEdge,
            decoration: const BoxDecoration(
              gradient: kBrandGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
            ),
            child: Stack(
              children: [
                const Positioned(top: -50, right: -40, child: BrandBubble(160)),
                const Positioned(
                  bottom: -30,
                  left: -30,
                  child: BrandBubble(100),
                ),
                Positioned(
                  top: media.padding.top + 90,
                  right: 36,
                  child: const BrandBubble(
                    26,
                    color: AppColors.accent,
                    alpha: 0.7,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    media.padding.top + 24,
                    24,
                    showHeaderText ? 36 : 64,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const LogoPill(),
                          if (showHeaderText) ...[
                            const SizedBox(height: 24),
                            Text(
                              title,
                              style: heading(28, color: Colors.white),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              subtitle,
                              style: body(
                                15,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ] else ...[
                            const SizedBox(height: 24),
                            const SizedBox(height: 76),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (centerForm)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  40,
                  20,
                  24 + media.padding.bottom,
                ),
                child: card,
              ),
            ),
          )
        else
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                24,
                20,
                24 + media.padding.bottom,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: card,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
// Layout web (lebar)
// ---------------------------------------------------------------------------

class _WideLayout extends StatelessWidget {
  const _WideLayout({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Expanded(flex: 5, child: _BrandPanel()),
        Expanded(
          flex: 5,
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.all(32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(title, style: heading(30)),
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        style: body(15, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 24),
                      AppCard(padding: const EdgeInsets.all(28), child: child),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  static const _features = <(IconData, String, String)>[
    (
      Icons.event_note_rounded,
      'Personal Learning Planner',
      'Rencanakan belajar mandiri, langkah demi langkah.',
    ),
    (
      Icons.route_rounded,
      'Learning Journey Tracker',
      'Pantau perkembangan belajarmu dari waktu ke waktu.',
    ),
    (
      Icons.groups_rounded,
      'Kolaborasi Kelompok',
      'Belajar dan mengerjakan tugas bersama teman.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.hardEdge,
      decoration: const BoxDecoration(gradient: kBrandGradient),
      child: Stack(
        children: [
          const Positioned(top: -90, right: -70, child: BrandBubble(280)),
          const Positioned(bottom: -80, left: -60, child: BrandBubble(220)),
          const Positioned(
            bottom: 140,
            right: 60,
            child: BrandBubble(36, color: AppColors.accent, alpha: 0.7),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(56),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const LogoPill(),
                  const SizedBox(height: 40),
                  Text(
                    'Belajar mandiri,\nterarah, dan bersama.',
                    style: heading(38, color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Satu tempat untuk materi, tugas, latihan, dan evaluasi.',
                    style: body(16, color: Colors.white.withValues(alpha: 0.9)),
                  ),
                  const SizedBox(height: 36),
                  for (final (icon, title, description) in _features)
                    _FeatureItem(
                      icon: icon,
                      title: title,
                      description: description,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: heading(16, color: Colors.white)),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: body(
                    13.5,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/brand_decor.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/secondary_button.dart';

const double _wideBreakpoint = 900;

/// Halaman pertama Eduvora (Desain A, senada dengan login/register).
///
/// - Lebar < 900: header gradasi melengkung + konten di bawahnya.
/// - Lebar >= 900: panel gradasi di kiri, konten di kanan.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= _wideBreakpoint) {
            return const _WideLayout();
          }
          return _NarrowLayout(compact: constraints.maxHeight < 700);
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Layout mobile / tablet
// ---------------------------------------------------------------------------

class _NarrowLayout extends StatelessWidget {
  const _NarrowLayout({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            clipBehavior: Clip.hardEdge,
            decoration: const BoxDecoration(
              gradient: kBrandGradient,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(36),
              ),
            ),
            child: Stack(
              children: [
                const Positioned(top: -50, right: -40, child: BrandBubble(160)),
                const Positioned(
                  bottom: -30,
                  left: -30,
                  child: BrandBubble(100),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    media.padding.top + 24,
                    24,
                    compact ? 32 : 44,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const LogoPill(),
                        SizedBox(height: compact ? 20 : 32),
                        _Illustration(compact: compact),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              26,
              compact ? 24 : 32,
              26,
              24 + media.padding.bottom,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: const _WelcomeContent(centered: true),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Layout web (lebar)
// ---------------------------------------------------------------------------

class _WideLayout extends StatelessWidget {
  const _WideLayout();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 5,
          child: Container(
            clipBehavior: Clip.hardEdge,
            decoration: const BoxDecoration(gradient: kBrandGradient),
            child: const Stack(
              children: [
                Positioned(top: -90, right: -70, child: BrandBubble(280)),
                Positioned(bottom: -80, left: -60, child: BrandBubble(220)),
                SafeArea(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        LogoPill(),
                        SizedBox(height: 40),
                        _Illustration(compact: false),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 5,
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: const _WelcomeContent(centered: false),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Konten dan ilustrasi
// ---------------------------------------------------------------------------

class _WelcomeContent extends StatelessWidget {
  const _WelcomeContent({required this.centered});

  final bool centered;

  @override
  Widget build(BuildContext context) {
    final align = centered ? TextAlign.center : TextAlign.start;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Learn Beyond\nBoundaries.',
          textAlign: align,
          style: heading(centered ? 34 : 42).copyWith(
            height: 1.2,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Satu ruang untuk belajar, berkembang, '
          'dan mencapai potensi terbaikmu bersama Eduvora.',
          textAlign: align,
          style: body(14.5, color: AppColors.textSecondary).copyWith(
            height: 1.7,
          ),
        ),
        const SizedBox(height: 28),
        PrimaryButton(
          label: 'Mulai Sekarang',
          onPressed: () => context.push(RouteNames.register),
        ),
        const SizedBox(height: 12),
        SecondaryButton(
          label: 'Masuk',
          onPressed: () => context.push(RouteNames.login),
        ),
      ],
    );
  }
}

class _Illustration extends StatelessWidget {
  const _Illustration({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tile = compact ? 110.0 : 136.0;

    return SizedBox(
      width: 260,
      height: compact ? 170 : 210,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned(
            top: 8,
            right: 8,
            child: BrandBubble(34, color: AppColors.accent, alpha: 1),
          ),
          const Positioned(
            bottom: 10,
            left: 8,
            child: BrandBubble(26, color: AppColors.highlight, alpha: 1),
          ),
          Container(
            width: tile,
            height: tile,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 25,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Icon(
              Icons.auto_stories_rounded,
              color: AppColors.primary,
              size: tile * 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
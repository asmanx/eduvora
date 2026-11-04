import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'app_logo.dart';

/// Gradasi ungu untuk header/panel brand.
const kBrandGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [AppColors.primary, Color(0xFF8A7FF2)],
);

/// Lingkaran dekoratif untuk latar bergradasi.
class BrandBubble extends StatelessWidget {
  const BrandBubble(
    this.size, {
    super.key,
    this.color = Colors.white,
    this.alpha = 0.10,
  });

  final double size;
  final Color color;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: alpha),
      ),
    );
  }
}

/// Logo Eduvora di dalam kapsul putih (dipakai di atas latar bergradasi).
class LogoPill extends StatelessWidget {
  const LogoPill({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
      ),
      child: const AppLogo(size: 20),
    );
  }
}

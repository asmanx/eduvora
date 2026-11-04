import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Gaya judul (Fredoka).
TextStyle heading(double size, {Color color = AppColors.textPrimary}) =>
    GoogleFonts.fredoka(
      fontSize: size,
      fontWeight: FontWeight.w600,
      color: color,
    );

/// Gaya teks biasa (Nunito).
TextStyle body(
  double size, {
  Color color = AppColors.textPrimary,
  FontWeight weight = FontWeight.w500,
}) =>
    GoogleFonts.nunito(fontSize: size, fontWeight: weight, color: color);
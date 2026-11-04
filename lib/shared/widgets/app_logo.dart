import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 24});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size * 1.5,
          height: size * 1.5,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(size * 0.45),
          ),
          child: Icon(Icons.school_rounded, color: Colors.white, size: size),
        ),
        SizedBox(width: size * 0.4),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: 'Edu', style: heading(size)),
              TextSpan(
                text: 'vora',
                style: heading(size, color: AppColors.primary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

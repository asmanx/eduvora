import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';

class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    super.key,
    required this.text,
    required this.action,
    required this.onTap,
  });

  final String text;
  final String action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('$text ', style: body(14, color: AppColors.textSecondary)),
        TextButton(
          onPressed: onTap,
          child: Text(
            action,
            style: body(14, color: AppColors.primary, weight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}

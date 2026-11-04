import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/secondary_button.dart';

/// Menampilkan kode gabung kelas dengan tombol salin.
class JoinCodeCard extends StatelessWidget {
  const JoinCodeCard({super.key, required this.code});

  final String code;

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: code));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Kode $code disalin.'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.success,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Kode gabung',
            textAlign: TextAlign.center,
            style: body(
              13,
              color: AppColors.textSecondary,
              weight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          SelectableText(
            code,
            textAlign: TextAlign.center,
            style: heading(
              32,
              color: AppColors.primary,
            ).copyWith(letterSpacing: 4),
          ),
          const SizedBox(height: 14),
          SecondaryButton(label: 'Salin kode', onPressed: () => _copy(context)),
        ],
      ),
    );
  }
}

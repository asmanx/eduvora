import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.validator,
    this.errorText,
    this.onChanged,
    this.isPassword = false,
    this.enabled = true,
    this.autocorrect = true,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.onFieldSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final String? Function(String?)? validator;

  /// Error dari luar (mis. dari server). Selama terisi, form dianggap tidak
  /// valid, jadi pemanggil harus menghapusnya saat pengguna mengubah isian.
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final bool isPassword;
  final bool enabled;
  final bool autocorrect;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _hidden = true;

  OutlineInputBorder _border(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: c, width: w),
  );

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      validator: widget.validator,
      forceErrorText: widget.errorText,
      onChanged: widget.onChanged,
      enabled: widget.enabled,
      autocorrect: widget.autocorrect,
      keyboardType: widget.keyboardType,
      obscureText: widget.isPassword && _hidden,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onFieldSubmitted,
      style: body(15),
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        labelStyle: body(14, color: AppColors.textSecondary),
        hintStyle: body(14, color: AppColors.textSecondary),
        errorStyle: body(12, color: AppColors.error),
        prefixIcon: Icon(widget.icon, color: AppColors.textSecondary),
        suffixIcon: widget.isPassword
            ? IconButton(
                tooltip: _hidden
                    ? 'Tampilkan password'
                    : 'Sembunyikan password',
                onPressed: widget.enabled
                    ? () => setState(() => _hidden = !_hidden)
                    : null,
                icon: Icon(
                  _hidden
                      ? Icons.visibility_rounded
                      : Icons.visibility_off_rounded,
                  color: AppColors.textSecondary,
                ),
              )
            : null,
        filled: true,
        fillColor: AppColors.surface,
        border: _border(AppColors.border),
        enabledBorder: _border(AppColors.border),
        disabledBorder: _border(AppColors.border),
        focusedBorder: _border(AppColors.primary, 1.6),
        errorBorder: _border(AppColors.error),
        focusedErrorBorder: _border(AppColors.error, 1.6),
      ),
    );
  }
}

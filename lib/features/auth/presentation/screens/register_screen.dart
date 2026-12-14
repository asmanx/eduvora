import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../auth_scope.dart';
import '../../data/models/user_role.dart';
import '../widgets/auth_footer_link.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/role_selector.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static const _fieldKeys = {'displayName', 'username', 'password'};

  final _formKey = GlobalKey<FormState>();
  final _displayName = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  UserRole _selectedRole = UserRole.student;

  /// Error dari server per kolom (kunci: displayName, username, password).
  final Map<String, String> _serverErrors = {};

  @override
  void dispose() {
    _displayName.dispose();
    _username.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _clearServerError(String key) {
    if (_serverErrors.containsKey(key)) {
      setState(() => _serverErrors.remove(key));
    }
  }

  /// Error yang bisa ditempelkan ke kolom. Selain itu jadi snackbar.
  Map<String, String> _fieldErrorsFrom(ApiException e) {
    final result = <String, String>{
      for (final entry in e.fields.entries)
        if (_fieldKeys.contains(entry.key)) entry.key: entry.value,
    };
    if (e.code == 'USERNAME_TAKEN') result['username'] = e.message;
    return result;
  }

  Future<void> _register() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    // Diambil sebelum await: layar ini akan hilang saat router pindah ke Home.
    final auth = AuthScope.read(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      await auth.register(
        displayName: _displayName.text.trim(),
        username: _username.text.trim(),
        password: _password.text,
        role: _selectedRole,
      );
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Selamat! Akun ${_selectedRole.label.toLowerCase()} berhasil dibuat.',
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.success,
          ),
        );
      // Router otomatis mengarahkan ke Home setelah status berubah.
    } catch (error) {
      final fieldErrors = error is ApiException
          ? _fieldErrorsFrom(error)
          : <String, String>{};
      if (fieldErrors.isNotEmpty) {
        if (mounted) {
          setState(() {
            _serverErrors
              ..clear()
              ..addAll(fieldErrors);
          });
        }
      } else {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(error.toString().replaceFirst('Exception: ', '')),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Buat akun Eduvora',
      subtitle: 'Mulai Perjalanan Belajarmu.',

      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RoleSelector(
              value: _selectedRole,
              enabled: !_loading,
              onChanged: (role) {
                setState(() => _selectedRole = role);
              },
            ),
            const SizedBox(height: 18),
            AppTextField(
              controller: _displayName,
              label: 'Nama Pengguna',
              hint: 'Nama yang tampil di aplikasi',
              icon: Icons.badge_rounded,
              keyboardType: TextInputType.name,
              enabled: !_loading,
              validator: Validators.displayName,
              errorText: _serverErrors['displayName'],
              onChanged: (_) => _clearServerError('displayName'),
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _username,
              label: 'Username',
              hint: 'Untuk login, 3-30 karakter',
              icon: Icons.person_rounded,
              autocorrect: false,
              enabled: !_loading,
              validator: Validators.username,
              errorText: _serverErrors['username'],
              onChanged: (_) => _clearServerError('username'),
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _password,
              label: 'Password',
              hint: 'Minimal 8 karakter',
              icon: Icons.lock_rounded,
              isPassword: true,
              enabled: !_loading,
              validator: Validators.password,
              errorText: _serverErrors['password'],
              onChanged: (_) => _clearServerError('password'),
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _confirm,
              label: 'Konfirmasi Password',
              hint: 'Masukkan ulang password',
              icon: Icons.lock_reset_rounded,
              isPassword: true,
              enabled: !_loading,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _register(),
              validator: (v) => Validators.confirmPassword(v, _password.text),
            ),
            const SizedBox(height: 22),
            PrimaryButton(
              label: 'Daftar',
              isLoading: _loading,
              onPressed: _register,
            ),
            const SizedBox(height: 14),
            AuthFooterLink(
              text: 'Sudah punya akun?',
              action: 'Masuk',
              onTap: _loading
                  ? null
                  : () => context.pushReplacement(RouteNames.login),
            ),
          ],
        ),
      ),
    );
  }
}

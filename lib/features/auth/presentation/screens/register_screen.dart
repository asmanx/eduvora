import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../data/models/auth_session.dart';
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
  final _formKey = GlobalKey<FormState>();
  final _displayName = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  UserRole _role = UserRole.student;
  bool _loading = false;

  @override
  void dispose() {
    _displayName.dispose();
    _username.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      // TODO: AuthRepository.register(
      //   displayName: _displayName.text.trim(),  // nama tampil, bebas
      //   username: _username.text.trim(),        // unik, dicek oleh backend
      //   password: _password.text,
      //   role: _role.apiValue,
      // ) lalu login otomatis dan simpan token.
      await Future<void>.delayed(const Duration(milliseconds: 800));

      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Selamat! Akun ${_role.label} berhasil dibuat.'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.success,
          ),
        );
      // PLACEHOLDER sebelum backend: sesi hanya di memori (token tidak
      // ditulis ke penyimpanan). Nanti diganti hasil AuthRepository.register.
      await AuthScope.read(context).signIn(
        AuthSession(
          token: 'simulasi',
          username: _username.text.trim(),
          displayName: _displayName.text.trim(),
          role: _role,
        ),
        persistToken: false,
      );
      // Router otomatis mengarahkan ke Home setelah status berubah.
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', '')),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Buat akun Eduvora',
      subtitle: 'Pilih peranmu dan mulai perjalanan belajar di Eduvora.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RoleSelector(
              value: _role,
              enabled: !_loading,
              onChanged: (r) => setState(() => _role = r),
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
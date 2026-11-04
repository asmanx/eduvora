import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../data/models/auth_session.dart';
import '../../data/models/user_role.dart';
import '../auth_scope.dart';
import '../widgets/auth_footer_link.dart';
import '../widgets/auth_scaffold.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      // TODO: panggil AuthRepository.login(username, password) saat backend siap.
      await Future<void>.delayed(const Duration(milliseconds: 800));

      if (!mounted) return;
      // PLACEHOLDER sebelum backend: peran dan nama belum berasal dari server,
      // dan sesi hanya di memori (token tidak ditulis ke penyimpanan).
      final username = _username.text.trim();
      await AuthScope.read(context).signIn(
        AuthSession(
          token: 'simulasi',
          username: username,
          displayName: username,
          role: UserRole.student,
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
      centerForm: true,
      title: 'Selamat datang!',
      subtitle: 'Masuk untuk melanjutkan pembelajaranmu.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: _username,
              label: 'Username',
              hint: 'Masukkan username',
              icon: Icons.person_rounded,
              autocorrect: false,
              enabled: !_loading,
              validator: (v) => Validators.required(v, field: 'Username'),
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _password,
              label: 'Password',
              hint: 'Masukkan password',
              icon: Icons.lock_rounded,
              isPassword: true,
              enabled: !_loading,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _login(),
              validator: (v) => Validators.required(v, field: 'Password'),
            ),
            const SizedBox(height: 22),
            PrimaryButton(label: 'Masuk', isLoading: _loading, onPressed: _login),
            const SizedBox(height: 14),
            AuthFooterLink(
              text: 'Belum punya akun?',
              action: 'Daftar',
              onTap: _loading
                  ? null
                  : () => context.pushReplacement(RouteNames.register),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../classes_scope.dart';
import '../widgets/class_page.dart';

class JoinClassScreen extends StatefulWidget {
  const JoinClassScreen({super.key});

  @override
  State<JoinClassScreen> createState() => _JoinClassScreenState();
}

class _JoinClassScreenState extends State<JoinClassScreen> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  String? _serverError;
  bool _loading = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  /// Error yang menempel di kolom kode. Selain itu jadi snackbar.
  String? _fieldError(ApiException e) {
    if (e.code == 'CLASS_NOT_FOUND' || e.code == 'ALREADY_JOINED') {
      return e.message;
    }
    return e.fields['joinCode'];
  }

  void _showSnack(
    ScaffoldMessengerState messenger,
    String message,
    Color color,
  ) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _submit() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final classes = ClassesScope.read(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      final joined = await classes.join(_code.text.trim());
      _showSnack(
        messenger,
        'Berhasil bergabung di kelas ${joined.name}.',
        const Color(0xFF22C55E),
      );
      if (mounted) popOrGoClasses(context);
    } on ApiException catch (e) {
      final fieldError = _fieldError(e);
      if (fieldError != null) {
        if (mounted) setState(() => _serverError = fieldError);
      } else {
        _showSnack(messenger, e.message, Colors.redAccent);
      }
    } catch (_) {
      _showSnack(messenger, 'Terjadi kesalahan. Coba lagi.', Colors.redAccent);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClassPage(
      title: 'Gabung Kelas',
      child: AppCard(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Masukkan kode kelas dari gurumu.', style: body(14.5)),
              const SizedBox(height: 16),
              AppTextField(
                controller: _code,
                label: 'Kode Kelas',
                hint: 'Contoh: AB3K7MNP',
                icon: Icons.vpn_key_rounded,
                autocorrect: false,
                enabled: !_loading,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                validator: (v) => Validators.required(v, field: 'Kode kelas'),
                errorText: _serverError,
                onChanged: (_) {
                  if (_serverError != null) setState(() => _serverError = null);
                },
              ),
              const SizedBox(height: 22),
              PrimaryButton(
                label: 'Gabung',
                isLoading: _loading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

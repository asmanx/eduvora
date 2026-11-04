import 'package:flutter/material.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../data/models/class_room.dart';
import '../classes_scope.dart';
import '../widgets/class_page.dart';
import '../widgets/join_code_card.dart';

class CreateClassScreen extends StatefulWidget {
  const CreateClassScreen({super.key});

  @override
  State<CreateClassScreen> createState() => _CreateClassScreenState();
}

class _CreateClassScreenState extends State<CreateClassScreen> {
  static const _fieldKeys = {'name', 'description'};

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final Map<String, String> _serverErrors = {};
  bool _loading = false;
  ClassRoom? _created;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  String? _validateName(String? v) {
    final length = (v ?? '').trim().length;
    return length < 2 || length > 60 ? 'Nama kelas harus 2-60 karakter.' : null;
  }

  String? _validateDescription(String? v) =>
      (v ?? '').trim().length > 200 ? 'Deskripsi maksimal 200 karakter.' : null;

  void _clearServerError(String key) {
    if (_serverErrors.containsKey(key)) {
      setState(() => _serverErrors.remove(key));
    }
  }

  void _showError(ScaffoldMessengerState messenger, String message) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.redAccent,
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
      final created = await classes.create(
        name: _name.text.trim(),
        description: _description.text.trim(),
      );
      if (!mounted) return;
      setState(() => _created = created);
    } on ApiException catch (e) {
      final fieldErrors = {
        for (final entry in e.fields.entries)
          if (_fieldKeys.contains(entry.key)) entry.key: entry.value,
      };
      if (fieldErrors.isNotEmpty) {
        if (mounted) {
          setState(() {
            _serverErrors
              ..clear()
              ..addAll(fieldErrors);
          });
        }
      } else {
        _showError(messenger, e.message);
      }
    } catch (_) {
      _showError(messenger, 'Terjadi kesalahan. Coba lagi.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final created = _created;
    if (created != null) return _success(context, created);

    return ClassPage(
      title: 'Buat Kelas',
      child: AppCard(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _name,
                label: 'Nama Kelas',
                hint: 'Contoh: Matematika 7A',
                icon: Icons.class_rounded,
                enabled: !_loading,
                validator: _validateName,
                errorText: _serverErrors['name'],
                onChanged: (_) => _clearServerError('name'),
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _description,
                label: 'Deskripsi (opsional)',
                hint: 'Tentang kelas ini',
                icon: Icons.notes_rounded,
                enabled: !_loading,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                validator: _validateDescription,
                errorText: _serverErrors['description'],
                onChanged: (_) => _clearServerError('description'),
              ),
              const SizedBox(height: 22),
              PrimaryButton(
                label: 'Buat Kelas',
                isLoading: _loading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _success(BuildContext context, ClassRoom created) {
    final code = created.joinCode;

    return ClassPage(
      title: 'Kelas Dibuat',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  size: 48,
                  color: AppColors.success,
                ),
                const SizedBox(height: 10),
                Text(
                  'Kelas berhasil dibuat',
                  textAlign: TextAlign.center,
                  style: heading(20),
                ),
                const SizedBox(height: 4),
                Text(
                  created.name,
                  textAlign: TextAlign.center,
                  style: body(14.5, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          if (code != null) ...[
            const SizedBox(height: 16),
            JoinCodeCard(code: code),
            const SizedBox(height: 10),
            Text(
              'Bagikan kode ini ke siswa agar mereka bisa bergabung.',
              textAlign: TextAlign.center,
              style: body(13.5, color: AppColors.textSecondary),
            ),
          ],
          const SizedBox(height: 22),
          PrimaryButton(
            label: 'Selesai',
            onPressed: () => popOrGoClasses(context),
          ),
        ],
      ),
    );
  }
}

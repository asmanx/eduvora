import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../classes_scope.dart';
import '../widgets/class_page.dart';

class CreateMaterialScreen extends StatefulWidget {
  const CreateMaterialScreen({super.key, required this.classId});

  final String classId;

  @override
  State<CreateMaterialScreen> createState() => _CreateMaterialScreenState();
}

class _CreateMaterialScreenState extends State<CreateMaterialScreen> {
  static const _maxAttachments = 10;
  static const _maxDocumentBytes = 20 * 1024 * 1024;
  static const _maxVideoBytes = 50 * 1024 * 1024;

  static const _allowedExtensions = {
    'pdf',
    'doc',
    'docx',
    'ppt',
    'pptx',
    'xls',
    'xlsx',
    'jpg',
    'jpeg',
    'png',
    'mp4',
    'webm',
  };

  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _body = TextEditingController();

  final List<TextEditingController> _linkNames = [];
  final List<TextEditingController> _linkUrls = [];

  List<({String name, Uint8List bytes})> _files = [];

  bool _loading = false;
  String? _createdMaterialId;

  bool get _hasCreatedMaterial => _createdMaterialId != null;

  @override
  void initState() {
    super.initState();
    _addLinkRow();
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();

    for (final controller in _linkNames) {
      controller.dispose();
    }

    for (final controller in _linkUrls) {
      controller.dispose();
    }

    super.dispose();
  }

  void _addLinkRow() {
    setState(() {
      _linkNames.add(TextEditingController());
      _linkUrls.add(TextEditingController());
    });
  }

  void _removeLinkRow(int index) {
    setState(() {
      _linkNames.removeAt(index).dispose();
      _linkUrls.removeAt(index).dispose();
    });
  }

  String? _validateTitle(String? value) {
    final length = (value ?? '').trim().length;

    if (length < 2 || length > 100) {
      return 'Judul harus terdiri dari 2-100 karakter.';
    }

    return null;
  }

  String? _validateBody(String? value) {
    if ((value ?? '').trim().length > 5000) {
      return 'Deskripsi maksimal 5000 karakter.';
    }

    return null;
  }

  String? _validateUrl(String? value) {
    final url = (value ?? '').trim();

    if (url.isEmpty) return null;

    if (url.length > 2048) {
      return 'Tautan maksimal 2048 karakter.';
    }

    final uri = Uri.tryParse(url);

    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.userInfo.isNotEmpty) {
      return 'Masukkan tautan HTTP atau HTTPS yang valid.';
    }

    return null;
  }

  List<Map<String, String>> _collectLinks() {
    final links = <Map<String, String>>[];

    for (var i = 0; i < _linkNames.length; i++) {
      final name = _linkNames[i].text.trim();
      final url = _linkUrls[i].text.trim();

      if (name.isEmpty && url.isEmpty) continue;

      links.add({'name': name, 'url': url});
    }

    return links;
  }

  String? _validateAttachmentCount(List<Map<String, String>> links) {
    final total = links.length + _files.length;

    if (total > _maxAttachments) {
      return 'Maksimal 10 lampiran untuk satu materi. Saat ini: $total.';
    }

    return null;
  }

  Future<void> _pickFiles() async {
    if (_loading || _hasCreatedMaterial) return;

    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: _allowedExtensions.toList(),
      );

      if (!mounted || result.isEmpty) return;

      final selected = <({String name, Uint8List bytes})>[];
      final errors = <String>[];

      for (final file in result) {
        final extension = file.extension?.toLowerCase() ?? '';

        if (!_allowedExtensions.contains(extension)) {
          errors.add('${file.name}: format tidak didukung.');
          continue;
        }

        final isVideo = extension == 'mp4' || extension == 'webm';
        final maxBytes = isVideo ? _maxVideoBytes : _maxDocumentBytes;

        final size = await file.length();

        if (size == null) {
          errors.add('${file.name}: ukuran file tidak dapat dibaca.');
          continue;
        }

        if (size > maxBytes) {
          final limitMb = isVideo ? 50 : 20;
          errors.add('${file.name}: ukuran maksimal $limitMb MB.');
          continue;
        }

        final bytes = await file.readAsBytes();

        if (bytes.isEmpty) {
          errors.add('${file.name}: isi file tidak dapat dibaca.');
          continue;
        }

        if (bytes.length > maxBytes) {
          final limitMb = isVideo ? 50 : 20;
          errors.add('${file.name}: ukuran maksimal $limitMb MB.');
          continue;
        }

        selected.add((name: file.name, bytes: bytes));
      }

      final combined = [..._files, ...selected];

      if (combined.length + _collectLinks().length > _maxAttachments) {
        _showMessage('Maksimal 10 lampiran untuk satu materi.');
        return;
      }

      setState(() => _files = combined);

      if (errors.isNotEmpty) {
        _showMessage(errors.join('\n'));
      }
    } catch (_) {
      if (mounted) {
        _showMessage('File gagal dipilih. Silakan coba lagi.');
      }
    }
  }

  void _removeFile(int index) {
    if (_loading || _hasCreatedMaterial) return;

    setState(() => _files.removeAt(index));
  }

  void _showMessage(String message) {
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  Future<void> _submit() async {
    if (_loading || _hasCreatedMaterial) return;
    if (!_formKey.currentState!.validate()) return;

    final links = _collectLinks();
    final attachmentError = _validateAttachmentCount(links);

    if (attachmentError != null) {
      _showMessage(attachmentError);
      return;
    }

    setState(() => _loading = true);

    try {
      final material = await ClassesScope.read(context).createMaterial(
        classId: widget.classId,
        title: _title.text.trim(),
        body: _body.text.trim(),
        links: links,
      );

      if (!mounted) return;

      setState(() => _createdMaterialId = material.id);

      await _uploadPendingFiles();
    } on ApiException catch (error) {
      _showMessage(error.message);
    } catch (_) {
      _showMessage('Materi gagal dibuat. Silakan coba lagi.');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _retryUpload() async {
    if (_loading || !_hasCreatedMaterial) return;

    setState(() => _loading = true);

    try {
      await _uploadPendingFiles();
    } on ApiException catch (error) {
      _showMessage(error.message);
    } catch (_) {
      _showMessage('Lampiran gagal diunggah. Silakan coba lagi.');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _uploadPendingFiles() async {
    final materialId = _createdMaterialId;

    if (materialId == null) return;

    if (_files.isNotEmpty) {
      await ClassesScope.read(context).uploadAttachments(
        classId: widget.classId,
        materialId: materialId,
        files: _files,
      );
    }

    if (!mounted) return;

    _showMessage('Materi berhasil diterbitkan.');
    Navigator.of(context).pop(true);
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }

    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final created = _hasCreatedMaterial;

    return ClassPage(
      title: created ? 'Unggah Lampiran' : 'Tambah Materi',
      child: AppCard(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!created) ...[
                Text('Informasi Materi', style: heading(17)),
                const SizedBox(height: 14),
                AppTextField(
                  controller: _title,
                  label: 'Judul Materi',
                  hint: 'Contoh: Pengantar Basis Data',
                  icon: Icons.menu_book_rounded,
                  enabled: !_loading,
                  validator: _validateTitle,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  controller: _body,
                  label: 'Deskripsi Materi',
                  hint: 'Tuliskan penjelasan atau instruksi untuk siswa',
                  icon: Icons.notes_rounded,
                  enabled: !_loading,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  validator: _validateBody,
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: Text('Tautan Referensi', style: heading(16)),
                    ),
                    TextButton.icon(
                      onPressed: _loading ? null : _addLinkRow,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Tambah tautan'),
                    ),
                  ],
                ),
                for (var i = 0; i < _linkNames.length; i++) ...[
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            AppTextField(
                              controller: _linkNames[i],
                              label: 'Nama tautan ${i + 1}',
                              hint: 'Contoh: Video pembelajaran',
                              icon: Icons.link_rounded,
                              enabled: !_loading,
                              validator: (value) {
                                final url = _linkUrls[i].text.trim();
                                final name = (value ?? '').trim();

                                if (url.isNotEmpty && name.isEmpty) {
                                  return 'Nama tautan wajib diisi.';
                                }

                                return null;
                              },
                            ),
                            const SizedBox(height: 8),
                            AppTextField(
                              controller: _linkUrls[i],
                              label: 'URL',
                              hint: 'https://contoh.com',
                              icon: Icons.language_rounded,
                              enabled: !_loading,
                              keyboardType: TextInputType.url,
                              autocorrect: false,
                              validator: (value) {
                                final url = (value ?? '').trim();
                                final name = _linkNames[i].text.trim();

                                if (name.isNotEmpty && url.isEmpty) {
                                  return 'URL wajib diisi.';
                                }

                                return _validateUrl(value);
                              },
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Hapus tautan',
                        onPressed: _loading ? null : () => _removeLinkRow(i),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.error,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 22),
                Text('Lampiran File', style: heading(16)),
                const SizedBox(height: 6),
                Text(
                  'PDF, DOC, DOCX, PPT, PPTX, XLS, XLSX, JPG, PNG, MP4, atau WEBM.',
                  style: body(12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _loading ? null : _pickFiles,
                  icon: const Icon(Icons.attach_file_rounded),
                  label: const Text('Pilih File'),
                ),
                if (_files.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  for (var i = 0; i < _files.length; i++)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.insert_drive_file_outlined,
                        color: AppColors.primary,
                      ),
                      title: Text(
                        _files[i].name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: body(13, weight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        _formatFileSize(_files[i].bytes.length),
                        style: body(11, color: AppColors.textSecondary),
                      ),
                      trailing: IconButton(
                        tooltip: 'Hapus file',
                        onPressed: _loading ? null : () => _removeFile(i),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.error,
                        ),
                      ),
                    ),
                ],
                const SizedBox(height: 22),
                PrimaryButton(
                  label: 'Terbitkan Materi',
                  isLoading: _loading,
                  onPressed: _submit,
                ),
              ] else ...[
                const Icon(
                  Icons.cloud_upload_outlined,
                  size: 44,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  'Materi berhasil dibuat.',
                  textAlign: TextAlign.center,
                  style: heading(18),
                ),
                const SizedBox(height: 8),
                Text(
                  'Lampiran file belum berhasil diunggah. Coba unggah kembali tanpa membuat materi baru.',
                  textAlign: TextAlign.center,
                  style: body(13, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                for (final file in _files)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.insert_drive_file_outlined),
                    title: Text(
                      file.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(_formatFileSize(file.bytes.length)),
                  ),
                PrimaryButton(
                  label: 'Coba Unggah Lampiran',
                  isLoading: _loading,
                  onPressed: _retryUpload,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

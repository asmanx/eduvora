import 'package:flutter/material.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../auth/presentation/auth_scope.dart';
import '../../data/models/material_note.dart';
import '../../data/repositories/material_notes_repository.dart';

class MaterialNotesScreen extends StatefulWidget {
  const MaterialNotesScreen({super.key, required this.repository});

  final MaterialNotesRepository repository;

  @override
  State<MaterialNotesScreen> createState() => _MaterialNotesScreenState();
}

class _MaterialNotesScreenState extends State<MaterialNotesScreen> {
  final _searchController = TextEditingController();

  static const _defaultSubjects = [
    'Basis Data',
    'Pemrograman Web',
    'UI/UX',
    'Analisis Sistem',
    'Lainnya',
  ];

  String _selectedSubject = 'Semua';
  String? _token;

  List<MaterialNote> _notes = [];

  bool _initialized = false;
  bool _isLoading = true;
  bool _isMutating = false;

  String? _errorMessage;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_initialized) return;
    _initialized = true;

    _token = AuthScope.read(context).session?.token;
    _loadNotes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String get _authToken {
    final token = _token;

    if (token == null || token.isEmpty) {
      throw const ApiException(
        code: 'UNAUTHORIZED',
        message: 'Sesi login tidak ditemukan. Silakan login kembali.',
      );
    }

    return token;
  }

  List<String> get _subjectOptions {
    final subjects = <String>{
      ..._defaultSubjects,
      ..._notes.map((note) => note.subject),
    };

    return subjects.toList()..sort();
  }

  List<MaterialNote> get _filteredNotes {
    final query = _searchController.text.trim().toLowerCase();

    final result = _notes.where((note) {
      final matchesSubject =
          _selectedSubject == 'Semua' || note.subject == _selectedSubject;

      final matchesSearch =
          query.isEmpty ||
          note.title.toLowerCase().contains(query) ||
          note.content.toLowerCase().contains(query) ||
          note.subject.toLowerCase().contains(query);

      return matchesSubject && matchesSearch;
    }).toList();

    result.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }

      return b.updatedAt.compareTo(a.updatedAt);
    });

    return result;
  }

  Future<void> _loadNotes() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final notes = await widget.repository.list(_authToken);

      if (!mounted) return;

      setState(() {
        _notes = notes;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = _errorText(error);
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _errorText(Object error) {
    if (error is ApiException) {
      return error.message;
    }

    return 'Terjadi kesalahan. Periksa koneksi dan coba lagi.';
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  void _replaceNote(MaterialNote updatedNote) {
    setState(() {
      _notes = _notes.map((note) {
        return note.id == updatedNote.id ? updatedNote : note;
      }).toList();
    });
  }

  Future<void> _showNoteDialog({MaterialNote? note}) async {
    if (_isLoading || _isMutating) return;

    final subjects = _subjectOptions;

    if (note != null && !subjects.contains(note.subject)) {
      subjects.add(note.subject);
    }

    final formResult = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) {
        return _MaterialNoteDialog(note: note, subjects: subjects);
      },
    );

    if (formResult == null || !mounted) return;

    setState(() => _isMutating = true);

    try {
      final MaterialNote savedNote;

      if (note == null) {
        savedNote = await widget.repository.create(
          _authToken,
          title: formResult['title']!,
          subject: formResult['subject']!,
          content: formResult['content']!,
        );

        if (!mounted) return;

        setState(() {
          _notes = [savedNote, ..._notes];
        });

        _showMessage('Catatan berhasil dibuat.');
      } else {
        savedNote = await widget.repository.update(
          _authToken,
          note.id,
          title: formResult['title'],
          subject: formResult['subject'],
          content: formResult['content'],
        );

        if (!mounted) return;

        _replaceNote(savedNote);
        _showMessage('Catatan berhasil diperbarui.');
      }
    } catch (error) {
      if (mounted) {
        _showMessage(_errorText(error));
      }
    } finally {
      if (mounted) {
        setState(() => _isMutating = false);
      }
    }
  }

  Future<void> _deleteNote(MaterialNote note) async {
    if (_isMutating) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.border),
          ),
          titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
          contentPadding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
          actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          title: Text('Hapus Catatan?', style: heading(19)),
          content: Text(
            'Catatan "${note.title}" akan dihapus.',
            style: body(13, color: AppColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(
                'Batal',
                style: body(
                  13,
                  color: AppColors.textSecondary,
                  weight: FontWeight.w700,
                ),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(
                'Hapus',
                style: body(13, color: Colors.white, weight: FontWeight.w800),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isMutating = true);

    try {
      await widget.repository.delete(_authToken, note.id);

      if (!mounted) return;

      setState(() {
        _notes.removeWhere((item) => item.id == note.id);
      });

      _showMessage('Catatan berhasil dihapus.');
    } catch (error) {
      _showMessage(_errorText(error));
    } finally {
      if (mounted) {
        setState(() => _isMutating = false);
      }
    }
  }

  Future<void> _togglePin(MaterialNote note) async {
    if (_isMutating) return;

    setState(() => _isMutating = true);

    try {
      final updatedNote = await widget.repository.update(
        _authToken,
        note.id,
        isPinned: !note.isPinned,
      );

      if (!mounted) return;

      _replaceNote(updatedNote);

      _showMessage(
        updatedNote.isPinned
            ? 'Catatan berhasil disematkan.'
            : 'Sematan catatan dilepas.',
      );
    } catch (error) {
      _showMessage(_errorText(error));
    } finally {
      if (mounted) {
        setState(() => _isMutating = false);
      }
    }
  }

  String _formatDate(DateTime date) {
    final difference = DateTime.now().difference(date);

    if (difference.isNegative || difference.inMinutes < 1) {
      return 'Baru saja';
    }

    if (difference.inHours < 1) {
      return '${difference.inMinutes} menit lalu';
    }

    if (difference.inDays < 1) {
      return '${difference.inHours} jam lalu';
    }

    if (difference.inDays == 1) {
      return 'Kemarin';
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final notes = _filteredNotes;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text('Catatan Materi', style: heading(20)),
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.textPrimary,
        actions: [
          if (_isMutating)
            const Padding(
              padding: EdgeInsets.only(right: 20),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isLoading || _isMutating ? null : () => _showNoteDialog(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'Buat Catatan',
          style: body(14.5, color: Colors.white, weight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Cari judul atau isi catatan...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.4,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _selectedSubject,
                  decoration: InputDecoration(
                    labelText: 'Filter mata pelajaran',
                    prefixIcon: const Icon(Icons.menu_book_rounded),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.4,
                      ),
                    ),
                  ),
                  items: ['Semua', ..._subjectOptions].map((subject) {
                    return DropdownMenuItem(
                      value: subject,
                      child: Text(subject),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedSubject = value);
                    }
                  },
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(child: Text('Daftar Catatan', style: heading(18))),
                    Text(
                      '${notes.length} catatan',
                      style: body(
                        13,
                        color: AppColors.textSecondary,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 50),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  )
                else if (_errorMessage != null)
                  _NotesError(message: _errorMessage!, onRetry: _loadNotes)
                else if (notes.isEmpty)
                  const _EmptyNotes()
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth >= 680 ? 2 : 1;
                      const spacing = 12.0;

                      final cardWidth =
                          (constraints.maxWidth - spacing * (columns - 1)) /
                          columns;

                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: notes.map((note) {
                          return SizedBox(
                            width: cardWidth,
                            child: _MaterialNoteCard(
                              note: note,
                              formattedDate: _formatDate(note.updatedAt),
                              onTap: _isMutating
                                  ? () {}
                                  : () => _showNoteDialog(note: note),
                              onTogglePin: () => _togglePin(note),
                              onDelete: () => _deleteNote(note),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MaterialNoteCard extends StatelessWidget {
  const _MaterialNoteCard({
    required this.note,
    required this.formattedDate,
    required this.onTap,
    required this.onTogglePin,
    required this.onDelete,
  });

  final MaterialNote note;
  final String formattedDate;
  final VoidCallback onTap;
  final VoidCallback onTogglePin;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: note.isPinned ? AppColors.primarySoft : AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        note.subject,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: body(
                          12,
                          color: AppColors.primary,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Opsi catatan',
                    onSelected: (value) {
                      if (value == 'pin') onTogglePin();
                      if (value == 'delete') onDelete();
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'pin',
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            note.isPinned
                                ? Icons.push_pin_outlined
                                : Icons.push_pin_rounded,
                          ),
                          title: Text(
                            note.isPinned ? 'Lepas sematan' : 'Sematkan',
                          ),
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.error,
                          ),
                          title: Text('Hapus'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                note.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: heading(17),
              ),
              const SizedBox(height: 8),
              Text(
                note.content,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: body(
                  13,
                  color: AppColors.textSecondary,
                ).copyWith(height: 1.5),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  if (note.isPinned) ...[
                    const Icon(
                      Icons.push_pin_rounded,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Disematkan',
                      style: body(
                        11,
                        color: AppColors.primary,
                        weight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                  ] else
                    const Spacer(),
                  Text(
                    formattedDate,
                    style: body(11, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyNotes extends StatelessWidget {
  const _EmptyNotes();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 38, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(
            Icons.note_alt_outlined,
            size: 42,
            color: AppColors.textSecondary,
          ),
          SizedBox(height: 12),
          Text('Catatan tidak ditemukan', style: heading(17)),
          SizedBox(height: 5),
          Text(
            'Coba ubah kata pencarian atau filter mata pelajaran.',
            textAlign: TextAlign.center,
            style: body(13, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _NotesError extends StatelessWidget {
  const _NotesError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            size: 40,
            color: AppColors.error,
          ),
          const SizedBox(height: 12),
          Text('Catatan gagal dimuat', style: heading(17)),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: body(13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}

class _MaterialNoteDialog extends StatefulWidget {
  const _MaterialNoteDialog({required this.note, required this.subjects});

  final MaterialNote? note;
  final List<String> subjects;

  @override
  State<_MaterialNoteDialog> createState() => _MaterialNoteDialogState();
}

class _MaterialNoteDialogState extends State<_MaterialNoteDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _contentController;

  late String _selectedSubject;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(text: widget.note?.title ?? '');

    _contentController = TextEditingController(
      text: widget.note?.content ?? '',
    );

    _selectedSubject = widget.note?.subject ?? 'Basis Data';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.of(context).pop({
      'title': _titleController.text.trim(),
      'subject': _selectedSubject,
      'content': _contentController.text.trim(),
    });
  }

  InputDecoration _fieldDecoration({
    required String label,
    String? hint,
    bool alignLabelWithHint = false,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      alignLabelWithHint: alignLabelWithHint,
      filled: true,
      fillColor: Colors.white,
      labelStyle: body(13, color: AppColors.textSecondary),
      hintStyle: body(13, color: AppColors.textSecondary),
      counterStyle: body(11, color: AppColors.textSecondary),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final note = widget.note;

    return AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.border),
      ),
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      contentPadding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
      actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      title: Text(
        note == null ? 'Buat Catatan' : 'Edit Catatan',
        style: heading(19),
      ),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleController,
                  autofocus: true,
                  maxLength: 100,
                  style: body(13),
                  decoration: _fieldDecoration(
                    label: 'Judul catatan',
                    hint: 'Contoh: Ringkasan Basis Data',
                  ),
                  validator: (value) {
                    final title = value?.trim() ?? '';

                    if (title.length < 2) {
                      return 'Judul minimal 2 karakter.';
                    }

                    if (title.length > 100) {
                      return 'Judul maksimal 100 karakter.';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _selectedSubject,
                  decoration: _fieldDecoration(label: 'Mata pelajaran'),
                  style: body(13),
                  items: widget.subjects.map((subject) {
                    return DropdownMenuItem(
                      value: subject,
                      child: Text(subject, style: body(13)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedSubject = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _contentController,
                  minLines: 5,
                  maxLines: 9,
                  maxLength: 10000,
                  style: body(13),
                  decoration: _fieldDecoration(
                    label: 'Isi catatan',
                    hint: 'Tuliskan ringkasan materi di sini...',
                    alignLabelWithHint: true,
                  ),
                  validator: (value) {
                    final content = value?.trim() ?? '';

                    if (content.isEmpty) {
                      return 'Isi catatan wajib diisi.';
                    }

                    if (content.length > 10000) {
                      return 'Isi catatan maksimal 10.000 karakter.';
                    }

                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'Batal',
            style: body(
              13,
              color: AppColors.textSecondary,
              weight: FontWeight.w700,
            ),
          ),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          ),
          onPressed: _submit,
          icon: const Icon(Icons.save_rounded, size: 18),
          label: Text(
            'Simpan',
            style: body(13, color: Colors.white, weight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}

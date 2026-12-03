import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';

BoxDecoration _plannerCardDecoration({double radius = 20}) {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: AppColors.border),
    boxShadow: [
      BoxShadow(
        color: AppColors.primary.withValues(alpha: 0.05),
        blurRadius: 14,
        offset: const Offset(0, 6),
      ),
    ],
  );
}

final GlobalKey<_StickyNotesSectionState> _stickyNotesKey =
    GlobalKey<_StickyNotesSectionState>();

class StickyNoteScreen extends StatelessWidget {
  const StickyNoteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        title: Text('Sticky Note', style: heading(20)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Ditangani oleh section Sticky Notes.
          _stickyNotesKey.currentState?._editNote();
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Catatan'),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
              children: [_StickyNotesSection(key: _stickyNotesKey)],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyActivities extends StatelessWidget {
  const _EmptyActivities({
    this.title = 'Belum ada agenda',
    this.message = 'Tambahkan aktivitas untuk mengatur kegiatan belajarmu.',
    this.icon = Icons.event_available_rounded,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: _plannerCardDecoration(radius: 18),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 30, color: AppColors.primarySoft),
          ),
          const SizedBox(height: 12),
          Text(title, style: heading(15)),
          const SizedBox(height: 5),
          Text(
            message,
            textAlign: TextAlign.center,
            style: body(12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _StickyNotesSection extends StatefulWidget {
  const _StickyNotesSection({super.key});

  @override
  State<_StickyNotesSection> createState() => _StickyNotesSectionState();
}

class _StickyNotesSectionState extends State<_StickyNotesSection> {
  final List<_StickyNote> _notes = [
    _StickyNote(
      title: 'Ide belajar',
      content: 'Pelajari kembali materi basis data sebelum latihan.',
      colorIndex: 0,
      pinned: true,
    ),
    _StickyNote(
      title: 'Catatan',
      content: 'Rangkum materi yang belum dipahami.',
      colorIndex: 1,
    ),
  ];

  static const _noteColors = [
    Color(0xFFFFF1C7),
    Color(0xFFE3F2FF),
    Color(0xFFE5F5E9),
    Color(0xFFF4E8FF),
    Color(0xFFFFE8E8),
  ];

  Future<void> _editNote({_StickyNote? note}) async {
    // Controller dikelola oleh dialog sendiri, jadi tidak ada risiko
    // "controller used after being disposed" saat animasi tutup dialog.
    final result = await showDialog<_StickyNote>(
      context: context,
      builder: (_) => _StickyNoteDialog(colors: _noteColors, note: note),
    );

    if (result == null || !mounted) return;

    setState(() {
      if (note == null) {
        _notes.add(result);
      } else {
        final index = _notes.indexOf(note);
        if (index != -1) _notes[index] = result;
      }
    });
  }

  void _deleteNote(_StickyNote note) {
    setState(() => _notes.remove(note));
  }

  void _togglePin(_StickyNote note) {
    setState(() => note.pinned = !note.pinned);
  }

  @override
  Widget build(BuildContext context) {
    // `List.sort` di Dart tidak stabil, jadi urutan catatan bisa acak.
    // Dipisah per status pin agar urutan asli tetap terjaga.
    final sortedNotes = [
      ..._notes.where((note) => note.pinned),
      ..._notes.where((note) => !note.pinned),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sticky Notes', style: heading(18)),
                  const SizedBox(height: 4),
                  Text(
                    'Simpan ide dan pengingat belajarmu.',
                    style: body(12.5, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (_notes.isEmpty)
          const _EmptyActivities(
            title: 'Belum ada catatan',
            message: 'Tambahkan catatan untuk menyimpan ide belajarmu.',
            icon: Icons.sticky_note_2_outlined,
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 560 ? 2 : 1;
              const gap = 12.0;
              final itemWidth =
                  (constraints.maxWidth - gap * (columns - 1)) / columns;

              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final note in sortedNotes)
                    SizedBox(
                      width: itemWidth,
                      child: _StickyNoteCard(
                        note: note,
                        color: _noteColors[note.colorIndex],
                        onTap: () => _editNote(note: note),
                        onPin: () => _togglePin(note),
                        onDelete: () => _deleteNote(note),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}

class _StickyNoteDialog extends StatefulWidget {
  const _StickyNoteDialog({required this.colors, this.note});

  final List<Color> colors;
  final _StickyNote? note;

  @override
  State<_StickyNoteDialog> createState() => _StickyNoteDialogState();
}

class _StickyNoteDialogState extends State<_StickyNoteDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late int _selectedColor;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController = TextEditingController(
      text: widget.note?.content ?? '',
    );
    _selectedColor = widget.note?.colorIndex ?? 0;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _save() {
    setState(() => _submitted = true);

    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty || content.isEmpty) return;

    Navigator.pop(
      context,
      _StickyNote(
        title: title,
        content: content,
        colorIndex: _selectedColor,
        pinned: widget.note?.pinned ?? false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titleError = _submitted && _titleController.text.trim().isEmpty
        ? 'Judul wajib diisi'
        : null;
    final contentError = _submitted && _contentController.text.trim().isEmpty
        ? 'Isi catatan wajib diisi'
        : null;

    return AlertDialog(
      title: Text(
        widget.note == null ? 'Catatan Baru' : 'Edit Catatan',
        style: heading(18),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              textInputAction: TextInputAction.next,
              onChanged: (_) {
                if (_submitted) setState(() {});
              },
              decoration: InputDecoration(
                labelText: 'Judul catatan',
                hintText: 'Contoh: Ide belajar',
                errorText: titleError,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _contentController,
              maxLines: 4,
              onChanged: (_) {
                if (_submitted) setState(() {});
              },
              decoration: InputDecoration(
                labelText: 'Isi catatan',
                hintText: 'Tuliskan sesuatu...',
                alignLabelWithHint: true,
                errorText: contentError,
              ),
            ),
            const SizedBox(height: 18),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Warna catatan', style: body(12)),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (var index = 0; index < widget.colors.length; index++)
                    GestureDetector(
                      onTap: () => setState(() => _selectedColor = index),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: widget.colors[index],
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _selectedColor == index
                                ? AppColors.primary
                                : AppColors.border,
                            width: _selectedColor == index ? 2 : 1,
                          ),
                        ),
                        child: _selectedColor == index
                            ? const Icon(
                                Icons.check_rounded,
                                size: 17,
                                color: AppColors.textPrimary,
                              )
                            : null,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _save, child: const Text('Simpan')),
      ],
    );
  }
}

class _StickyNoteCard extends StatelessWidget {
  const _StickyNoteCard({
    required this.note,
    required this.color,
    required this.onTap,
    required this.onPin,
    required this.onDelete,
  });

  final _StickyNote note;
  final Color color;
  final VoidCallback onTap;
  final VoidCallback onPin;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final iconColor = AppColors.textPrimary.withValues(alpha: 0.7);

    return Material(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.black.withValues(alpha: 0.05)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 8, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      note.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: body(
                        13,
                        color: AppColors.textPrimary,
                        weight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: note.pinned ? 'Lepas pin' : 'Pin catatan',
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    onPressed: onPin,
                    color: note.pinned ? AppColors.primary : iconColor,
                    icon: Icon(
                      note.pinned
                          ? Icons.push_pin_rounded
                          : Icons.push_pin_outlined,
                      size: 18,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Hapus catatan',
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    onPressed: onDelete,
                    color: iconColor,
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(
                  note.content,
                  maxLines: 6,
                  overflow: TextOverflow.ellipsis,
                  style: body(12, color: AppColors.textPrimary),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Ketuk untuk mengedit',
                style: body(10, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Model
// ---------------------------------------------------------------------------

class _StickyNote {
  _StickyNote({
    required this.title,
    required this.content,
    required this.colorIndex,
    this.pinned = false,
  });

  final String title;
  final String content;
  final int colorIndex;
  bool pinned;
}

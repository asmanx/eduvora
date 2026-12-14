import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';

const _monthNames = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

const _dayNames = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

const _plannerCategories = ['Belajar', 'Tugas', 'Latihan', 'Review'];

const _filters = ['Semua', 'Belum selesai', 'Selesai'];

String _formatTime(TimeOfDay time) {
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

String _formatDate(DateTime date) {
  return '${_dayNames[date.weekday - 1]}, ${date.day} '
      '${_monthNames[date.month - 1]} ${date.year}';
}

int _compareActivities(_PlannerActivity a, _PlannerActivity b) {
  final byTime = a.time.compareTo(b.time);
  return byTime != 0 ? byTime : a.title.compareTo(b.title);
}

/// Dekorasi kartu yang seragam dengan `AppCard` (radius, border, bayangan).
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

class PersonalActivitiesScreen extends StatefulWidget {
  const PersonalActivitiesScreen({super.key});

  @override
  State<PersonalActivitiesScreen> createState() =>
      _PersonalActivitiesScreenState();
}

class _PersonalActivitiesScreenState extends State<PersonalActivitiesScreen> {
  late DateTime _selectedDate;
  String _filter = 'Semua';

  final List<_PlannerActivity> _activities = [];

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);

    _activities.addAll([
      _PlannerActivity(
        title: 'Mempelajari materi baru',
        description: 'Memahami konsep dasar pembelajaran.',
        time: '08:00',
        category: 'Belajar',
        date: _selectedDate,
      ),
      _PlannerActivity(
        title: 'Mengerjakan latihan',
        description: 'Menyelesaikan latihan pemahaman.',
        time: '10:00',
        category: 'Latihan',
        date: _selectedDate,
      ),
      _PlannerActivity(
        title: 'Membaca kembali catatan',
        description: 'Mengulang materi yang sudah dipelajari.',
        time: '15:00',
        category: 'Review',
        date: _selectedDate,
        completed: true,
      ),
    ]);
  }

  List<_PlannerActivity> get _filteredPersonalActivities {
    return _activities.where((activity) {
      if (!DateUtils.isSameDay(activity.date, _selectedDate)) return false;
      if (_filter == 'Selesai') return activity.completed;
      if (_filter == 'Belum selesai') return !activity.completed;
      return true;
    }).toList()..sort(_compareActivities);
  }

  int get _completedCount => _activities
      .where(
        (activity) =>
            DateUtils.isSameDay(activity.date, _selectedDate) &&
            activity.completed,
      )
      .length;

  int get _totalCount => _activities
      .where((activity) => DateUtils.isSameDay(activity.date, _selectedDate))
      .length;

  Future<void> _addActivity() async {
    final data = await showDialog<_NewActivityData>(
      context: context,
      builder: (_) => _AddActivityDialog(dateLabel: _formatDate(_selectedDate)),
    );

    if (data == null || !mounted) return;

    setState(() {
      _activities.add(
        _PlannerActivity(
          title: data.title,
          description: data.description,
          time: _formatTime(data.time),
          category: data.category,
          date: _selectedDate,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final personalActivities = _filteredPersonalActivities;

    final emptyState = _filter == 'Semua'
        ? const _EmptyActivities()
        : const _EmptyActivities(
            title: 'Tidak ada hasil',
            message: 'Tidak ada aktivitas yang cocok dengan filter ini.',
            icon: Icons.filter_list_off_rounded,
          );

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        automaticallyImplyLeading: true,
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        title: Text('Personal Planner', style: heading(20)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addActivity,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Aktivitas'),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              children: [
                _PlannerOverview(
                  completed: _completedCount,
                  total: _totalCount,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    for (final item in _filters)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: ChoiceChip(
                            label: SizedBox(
                              width: double.infinity,
                              child: Text(item, textAlign: TextAlign.center),
                            ),
                            selected: _filter == item,
                            showCheckmark: false,
                            onSelected: (_) => setState(() => _filter = item),
                            backgroundColor: Colors.white,
                            selectedColor: AppColors.primary.withValues(
                              alpha: 0.13,
                            ),
                            labelStyle: body(
                              11.5,
                              color: _filter == item
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                              weight: FontWeight.w700,
                            ),
                            side: BorderSide(
                              color: _filter == item
                                  ? AppColors.primarySoft
                                  : AppColors.border,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                if (personalActivities.isEmpty)
                  emptyState
                else
                  for (final activity in personalActivities)
                    _ActivityCard(
                      activity: activity,
                      onChanged: (value) =>
                          setState(() => activity.completed = value),
                    ),
                const SizedBox(height: 20),
                const _PlannerTip(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: Text(title, style: heading(18))),
            if (trailing != null)
              Text(trailing!, style: body(12, color: AppColors.textSecondary)),
          ],
        ),
      ],
    );
  }
}

class _PlannerOverview extends StatelessWidget {
  const _PlannerOverview({required this.completed, required this.total});

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : completed / total;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFF887DEB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.17),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Progres belajarmu',
                  style: body(12, color: Colors.white.withValues(alpha: 0.9)),
                ),
                const SizedBox(height: 5),
                Text(
                  total == 0
                      ? 'Belum ada aktivitas pada tanggal ini'
                      : '$completed dari $total aktivitas selesai',
                  style: heading(15, color: Colors.white),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 7,
                    backgroundColor: const Color(0x55FFFFFF),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${(progress * 100).round()}%',
            style: heading(20, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _NewActivityData {
  const _NewActivityData({
    required this.title,
    required this.description,
    required this.category,
    required this.time,
  });

  final String title;
  final String description;
  final String category;
  final TimeOfDay time;
}

class _AddActivityDialog extends StatefulWidget {
  const _AddActivityDialog({required this.dateLabel});

  final String dateLabel;

  @override
  State<_AddActivityDialog> createState() => _AddActivityDialogState();
}

class _AddActivityDialogState extends State<_AddActivityDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _category = _plannerCategories.first;
  TimeOfDay _time = const TimeOfDay(hour: 13, minute: 0);

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null && mounted) setState(() => _time = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.pop(
      context,
      _NewActivityData(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _category,
        time: _time,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Tambah Aktivitas', style: heading(18)),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.event_rounded,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        widget.dateLabel,
                        style: body(
                          12,
                          color: AppColors.textSecondary,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _titleController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Nama aktivitas',
                    hintText: 'Contoh: Belajar matematika',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama aktivitas wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi (opsional)',
                    hintText: 'Tambahkan keterangan aktivitas',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final category in _plannerCategories)
                      DropdownMenuItem(value: category, child: Text(category)),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _category = value);
                  },
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _pickTime,
                    icon: const Icon(Icons.access_time_rounded),
                    label: Text('Waktu: ${_formatTime(_time)}'),
                  ),
                ),
              ],
            ),
          ),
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

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.activity, required this.onChanged});

  final _PlannerActivity activity;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final color = switch (activity.category) {
      'Tugas' => AppColors.accent,
      'Latihan' => AppColors.highlight,
      'Review' => const Color(0xFF8B70D6),
      _ => AppColors.primary,
    };

    final icon = switch (activity.category) {
      'Tugas' => Icons.assignment_rounded,
      'Latihan' => Icons.edit_note_rounded,
      'Review' => Icons.replay_rounded,
      _ => Icons.menu_book_rounded,
    };

    final done = activity.completed;

    return Opacity(
      opacity: done ? 0.72 : 1,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
        decoration: _plannerCardDecoration(radius: 18),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activity.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style:
                        body(
                          13.5,
                          weight: FontWeight.w800,
                          color: done
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                        ).copyWith(
                          decoration: done ? TextDecoration.lineThrough : null,
                        ),
                  ),
                  if (activity.description.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      activity.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: body(11.5, color: AppColors.textSecondary),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            size: 13,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            activity.time,
                            style: body(11, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          activity.category,
                          style: body(
                            10,
                            color: color,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Checkbox(
              value: done,
              activeColor: AppColors.success,
              visualDensity: VisualDensity.compact,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              side: BorderSide(
                color: AppColors.textSecondary.withValues(alpha: 0.5),
                width: 1.5,
              ),
              onChanged: (value) => onChanged(value ?? false),
            ),
          ],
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

class _PlannerTip extends StatelessWidget {
  const _PlannerTip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.highlight.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.highlight.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(
            Icons.lightbulb_outline_rounded,
            color: Color(0xFF269D96),
            size: 25,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Tips: Buat jadwal yang realistis dan sisihkan waktu untuk beristirahat.',
              style: body(12, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlannerActivity {
  _PlannerActivity({
    required this.title,
    required this.description,
    required this.time,
    required this.category,
    required this.date,

    this.completed = false,
  });

  final String title;
  final String description;
  final String time;
  final String category;
  final DateTime date;

  bool completed;
}

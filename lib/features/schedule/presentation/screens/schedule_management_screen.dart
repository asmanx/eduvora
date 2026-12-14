import 'package:flutter/material.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../auth/presentation/auth_scope.dart';
import '../../../classes/data/models/class_room.dart';
import '../../../classes/presentation/classes_controller.dart';
import '../../../classes/presentation/classes_scope.dart';
import '../../data/models/class_schedule.dart';
import '../../data/repositories/schedule_repository.dart';

class ScheduleManagementScreen extends StatefulWidget {
  const ScheduleManagementScreen({super.key, required this.repository});

  final ScheduleRepository repository;

  @override
  State<ScheduleManagementScreen> createState() =>
      _ScheduleManagementScreenState();
}

class _ScheduleManagementScreenState extends State<ScheduleManagementScreen> {
  late Future<List<ClassSchedule>> _future;

  String? get _token => AuthScope.read(context).session?.token;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<ClassSchedule>> _load() {
    final token = _token;
    if (token == null) {
      return Future.error(StateError('Sesi login tidak tersedia.'));
    }
    return widget.repository.list(token);
  }

  void _refresh() {
    setState(() {
      _future = _load();
    });
  }

  Future<void> _openForm({ClassSchedule? schedule}) async {
    final classesController = ClassesScope.read(context);

    if (classesController.status == LoadStatus.loading) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Daftar kelas sedang dimuat. Coba lagi sebentar.'),
        ),
      );
      return;
    }

    if (classesController.status == LoadStatus.idle ||
        classesController.status == LoadStatus.error) {
      await classesController.load();
      if (!mounted) return;
    }

    if (classesController.status != LoadStatus.loaded) {
      final message = classesController.error ?? 'Daftar kelas gagal dimuat.';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
      return;
    }

    final classes = classesController.classes;

    if (classes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belum ada kelas yang tersedia.')),
      );
      return;
    }
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _ScheduleFormDialog(
        classes: classes,
        schedule: schedule,
        onSubmit:
            ({
              required String classId,
              required int dayOfWeek,
              required String startTime,
              required String endTime,
              String? room,
            }) async {
              final token = _token;
              if (token == null) {
                throw StateError('Sesi login tidak tersedia.');
              }

              if (schedule == null) {
                await widget.repository.create(
                  token,
                  classId,
                  dayOfWeek: dayOfWeek,
                  startTime: startTime,
                  endTime: endTime,
                  room: room,
                );
              } else {
                await widget.repository.update(
                  token,
                  schedule.classId,
                  schedule.id,
                  dayOfWeek: dayOfWeek,
                  startTime: startTime,
                  endTime: endTime,
                  room: room,
                );
              }
            },
      ),
    );

    if (saved == true && mounted) {
      _refresh();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            schedule == null
                ? 'Jadwal berhasil ditambahkan.'
                : 'Jadwal berhasil diperbarui.',
          ),
        ),
      );
    }
  }

  Future<void> _changeStatus(ClassSchedule schedule) async {
    final token = _token;
    if (token == null) return;

    try {
      await widget.repository.updateStatus(
        token,
        schedule.classId,
        schedule.id,
        isActive: !schedule.isActive,
      );
      if (!mounted) return;
      _refresh();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            schedule.isActive
                ? 'Jadwal berhasil dinonaktifkan.'
                : 'Jadwal berhasil diaktifkan.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      _showError(error, 'Status jadwal gagal diperbarui.');
    }
  }

  Future<void> _delete(ClassSchedule schedule) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus jadwal?'),
        content: Text(
          'Jadwal ${schedule.subjectName} akan dihapus secara permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final token = _token;
    if (token == null) return;

    try {
      await widget.repository.delete(token, schedule.classId, schedule.id);
      if (!mounted) return;
      _refresh();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Jadwal berhasil dihapus.')));
    } catch (error) {
      if (!mounted) return;
      _showError(error, 'Jadwal gagal dihapus.');
    }
  }

  void _showError(Object error, String fallback) {
    final message = error is ApiException ? error.message : fallback;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  String _dayName(int day) {
    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    return days[day - 1];
  }

  @override
  Widget build(BuildContext context) {
    final classes = ClassesScope.of(context).classes;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        title: Text('Kelola Jadwal', style: heading(20)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Jadwal'),
      ),
      body: FutureBuilder<List<ClassSchedule>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Gagal memuat jadwal.',
                    style: body(14, color: AppColors.error),
                  ),
                  TextButton.icon(
                    onPressed: _refresh,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final schedules = snapshot.data ?? [];

          if (schedules.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.calendar_month_outlined,
                      size: 48,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(height: 12),
                    Text('Belum ada jadwal', style: heading(17)),
                    const SizedBox(height: 6),
                    Text(
                      'Tambahkan jadwal pelajaran untuk kelas yang Anda ampu.',
                      textAlign: TextAlign.center,
                      style: body(13, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            );
          }

          final sorted = [...schedules]
            ..sort((a, b) {
              final classCompare = a.subjectName.compareTo(b.subjectName);
              if (classCompare != 0) return classCompare;
              final dayCompare = a.dayOfWeek.compareTo(b.dayOfWeek);
              if (dayCompare != 0) return dayCompare;
              return a.startTime.compareTo(b.startTime);
            });

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            children: [
              Text(
                '${schedules.length} jadwal dari kelas yang Anda ampu',
                style: body(13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 14),
              ...sorted.map((schedule) {
                final classRoom = classes.where(
                  (item) => item.id == schedule.classId,
                );
                final className = classRoom.isEmpty
                    ? schedule.subjectName
                    : classRoom.first.name;

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(className, style: heading(15))),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: schedule.isActive
                                  ? AppColors.success.withValues(alpha: 0.12)
                                  : AppColors.error.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              schedule.isActive ? 'Aktif' : 'Nonaktif',
                              style: body(
                                10,
                                color: schedule.isActive
                                    ? AppColors.success
                                    : AppColors.error,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      Text(
                        '${_dayName(schedule.dayOfWeek)} • '
                        '${schedule.startTime}–${schedule.endTime}',
                        style: body(
                          13,
                          color: AppColors.primary,
                          weight: FontWeight.w700,
                        ),
                      ),
                      if (schedule.room != null &&
                          schedule.room!.trim().isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(
                          'Ruang: ${schedule.room}',
                          style: body(12, color: AppColors.textSecondary),
                        ),
                      ],
                      const Divider(height: 22),
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 4,
                        children: [
                          TextButton.icon(
                            onPressed: () => _openForm(schedule: schedule),
                            icon: const Icon(Icons.edit_outlined, size: 17),
                            label: const Text('Edit'),
                          ),
                          TextButton.icon(
                            onPressed: () => _changeStatus(schedule),
                            icon: Icon(
                              schedule.isActive
                                  ? Icons.pause_circle_outline
                                  : Icons.play_circle_outline,
                              size: 17,
                            ),
                            label: Text(
                              schedule.isActive ? 'Nonaktifkan' : 'Aktifkan',
                            ),
                          ),
                          IconButton(
                            tooltip: 'Hapus',
                            onPressed: () => _delete(schedule),
                            color: AppColors.error,
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

typedef _ScheduleSubmit = Future<void> Function({
  required String classId,
  required int dayOfWeek,
  required String startTime,
  required String endTime,
  String? room,
});

class _ScheduleFormDialog extends StatefulWidget {
  const _ScheduleFormDialog({
    required this.classes,
    required this.onSubmit,
    this.schedule,
  });

  final List<ClassRoom> classes;
  final ClassSchedule? schedule;
  final _ScheduleSubmit onSubmit;

  @override
  State<_ScheduleFormDialog> createState() => _ScheduleFormDialogState();
}

class _ScheduleFormDialogState extends State<_ScheduleFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late String? _classId;
  late int _dayOfWeek;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  late final TextEditingController _roomController;

  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final schedule = widget.schedule;
    _classId = schedule?.classId ?? widget.classes.first.id;
    _dayOfWeek = schedule?.dayOfWeek ?? 1;
    _startTime = TimeOfDay(
      hour: schedule?.startHour ?? 7,
      minute: schedule?.startMinute ?? 0,
    );
    _endTime = TimeOfDay(
      hour: schedule?.endHour ?? 8,
      minute: schedule?.endMinute ?? 30,
    );
    _roomController = TextEditingController(text: schedule?.room ?? '');
  }

  @override
  void dispose() {
    _roomController.dispose();
    super.dispose();
  }

  String _formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _pickTime({required bool start}) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: start ? _startTime : _endTime,
    );

    if (selected == null || !mounted) return;

    setState(() {
      if (start) {
        _startTime = selected;
      } else {
        _endTime = selected;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final start = _startTime.hour * 60 + _startTime.minute;
    final end = _endTime.hour * 60 + _endTime.minute;

    if (end <= start) {
      setState(() {
        _error = 'Jam selesai harus lebih besar dari jam mulai.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await widget.onSubmit(
        classId: _classId!,
        dayOfWeek: _dayOfWeek,
        startTime: _formatTime(_startTime),
        endTime: _formatTime(_endTime),
        room: _roomController.text.trim().isEmpty
            ? null
            : _roomController.text.trim(),
      );

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error is ApiException
            ? error.message
            : 'Jadwal gagal disimpan. Coba lagi.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];

    return AlertDialog(
      title: Text(widget.schedule == null ? 'Tambah Jadwal' : 'Edit Jadwal'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _classId,
                  decoration: const InputDecoration(
                    labelText: 'Kelas',
                    border: OutlineInputBorder(),
                  ),
                  items: widget.classes.map((item) {
                    return DropdownMenuItem(
                      value: item.id,
                      child: Text(item.name, overflow: TextOverflow.ellipsis),
                    );
                  }).toList(),
                  onChanged: _loading || widget.schedule != null
                      ? null
                      : (value) => setState(() => _classId = value),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<int>(
                  initialValue: _dayOfWeek,
                  decoration: const InputDecoration(
                    labelText: 'Hari',
                    border: OutlineInputBorder(),
                  ),
                  items: List.generate(7, (index) {
                    return DropdownMenuItem(
                      value: index + 1,
                      child: Text(days[index]),
                    );
                  }),
                  onChanged: _loading
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() => _dayOfWeek = value);
                          }
                        },
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _loading
                            ? null
                            : () => _pickTime(start: true),
                        child: Column(
                          children: [
                            const Text('Mulai'),
                            Text(_formatTime(_startTime), style: heading(16)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _loading
                            ? null
                            : () => _pickTime(start: false),
                        child: Column(
                          children: [
                            const Text('Selesai'),
                            Text(_formatTime(_endTime), style: heading(16)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _roomController,
                  enabled: !_loading,
                  maxLength: 100,
                  decoration: const InputDecoration(
                    labelText: 'Ruang Kelas (opsional)',
                    hintText: 'Contoh: Lab Komputer 2',
                    border: OutlineInputBorder(),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!, style: body(12, color: AppColors.error)),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _loading ? null : () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _loading ? null : _submit,
          child: _loading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(widget.schedule == null ? 'Tambah' : 'Simpan'),
        ),
      ],
    );
  }
}

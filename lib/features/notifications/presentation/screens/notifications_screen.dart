import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _selectedCategory = 'Semua';

  final List<_AppNotification> _notifications = [
    _AppNotification(
      title: 'Tugas baru tersedia',
      message:
          'Guru menambahkan tugas baru pada mata pelajaran Pemrograman Web.',
      category: 'Tugas',
      time: '10 menit lalu',
      icon: Icons.assignment_rounded,
      color: AppColors.primary,
    ),
    _AppNotification(
      title: 'Diskusi kelompok',
      message: 'Ada pesan baru di ruang diskusi Web Developer Team.',
      category: 'Kolaborasi',
      time: '1 jam lalu',
      icon: Icons.groups_rounded,
      color: AppColors.success,
    ),
    _AppNotification(
      title: 'Pengumuman kelas',
      message: 'Jadwal pembelajaran minggu depan telah diperbarui.',
      category: 'Kelas',
      time: '3 jam lalu',
      icon: Icons.campaign_rounded,
      color: const Color(0xFFE9A23B),
    ),
    _AppNotification(
      title: 'Materi pembelajaran baru',
      message: 'Materi baru telah ditambahkan ke kelas Basis Data.',
      category: 'Kelas',
      time: 'Kemarin',
      icon: Icons.menu_book_rounded,
      color: const Color(0xFF4E9BD8),
      isRead: true,
    ),
    _AppNotification(
      title: 'Informasi evaluasi',
      message: 'Terdapat pembaruan informasi evaluasi pembelajaran.',
      category: 'Pengumuman',
      time: '2 hari lalu',
      icon: Icons.assessment_rounded,
      color: const Color(0xFF9B75CF),
      isRead: true,
    ),
  ];

  static const _categories = [
    'Semua',
    'Tugas',
    'Kelas',
    'Kolaborasi',
    'Pengumuman',
  ];

  int get _unreadCount =>
      _notifications.where((notification) => !notification.isRead).length;

  List<_AppNotification> get _filteredNotifications {
    if (_selectedCategory == 'Semua') return _notifications;

    return _notifications
        .where((notification) => notification.category == _selectedCategory)
        .toList();
  }

  void _markAllAsRead() {
    setState(() {
      for (final notification in _notifications) {
        notification.isRead = true;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Semua notifikasi sudah dibaca.')),
    );
  }

  void _openNotification(_AppNotification notification) {
    setState(() => notification.isRead = true);

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(notification.title, style: heading(17)),
        content: Text(
          notification.message,
          style: body(13, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifications = _filteredNotifications;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.textPrimary,
        title: Text('Pusat Notifikasi', style: heading(20)),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
              children: [
                _NotificationOverview(
                  unreadCount: _unreadCount,
                  totalCount: _notifications.length,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(child: Text('Notifikasi', style: heading(18))),
                    TextButton(
                      onPressed: _unreadCount == 0 ? null : _markAllAsRead,
                      child: const Text('Tandai semua dibaca'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final category in _categories) ...[
                        ChoiceChip(
                          label: Text(category),
                          selected: _selectedCategory == category,
                          onSelected: (_) {
                            setState(() => _selectedCategory = category);
                          },
                          selectedColor: AppColors.primarySoft,
                          backgroundColor: Colors.white,
                          side: BorderSide(color: AppColors.border),
                          labelStyle: body(
                            12,
                            color: _selectedCategory == category
                                ? AppColors.primary
                                : AppColors.textSecondary,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (notifications.isEmpty)
                  const _EmptyNotifications()
                else
                  ...notifications.map(
                    (notification) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _NotificationCard(
                        notification: notification,
                        onTap: () => _openNotification(notification),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                const _DemoNotice(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationOverview extends StatelessWidget {
  const _NotificationOverview({
    required this.unreadCount,
    required this.totalCount,
  });

  final int unreadCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFF887DEB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.notifications_active_rounded,
              color: Colors.white,
              size: 25,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$unreadCount belum dibaca',
                  style: heading(19, color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  'Dari $totalCount notifikasi yang tersedia',
                  style: body(12, color: Colors.white.withValues(alpha: 0.9)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.notification, required this.onTap});

  final _AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: notification.isRead
          ? Colors.white
          : AppColors.primary.withValues(alpha: 0.045),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: notification.isRead
                  ? AppColors.border
                  : AppColors.primarySoft,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: notification.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  notification.icon,
                  color: notification.color,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: body(
                              13,
                              color: AppColors.textPrimary,
                              weight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      notification.message,
                      style: body(12, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 9),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      children: [
                        Text(
                          notification.category,
                          style: body(
                            10.5,
                            color: notification.color,
                            weight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          notification.time,
                          style: body(10.5, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyNotifications extends StatelessWidget {
  const _EmptyNotifications();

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
            Icons.notifications_none_rounded,
            size: 42,
            color: AppColors.textSecondary.withValues(alpha: 0.6),
          ),
          const SizedBox(height: 12),
          Text('Belum ada notifikasi', style: heading(15)),
          const SizedBox(height: 5),
          Text(
            'Notifikasi dalam kategori ini akan muncul di sini.',
            textAlign: TextAlign.center,
            style: body(12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _DemoNotice extends StatelessWidget {
  const _DemoNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.primary,
            size: 19,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Notifikasi saat ini menggunakan data demo. '
              'Notifikasi sesuai peran guru dan siswa akan '
              'diintegrasikan melalui backend.',
              style: body(11, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _AppNotification {
  _AppNotification({
    required this.title,
    required this.message,
    required this.category,
    required this.time,
    required this.icon,
    required this.color,
    this.isRead = false,
  });

  final String title;
  final String message;
  final String category;
  final String time;
  final IconData icon;
  final Color color;
  bool isRead;
}

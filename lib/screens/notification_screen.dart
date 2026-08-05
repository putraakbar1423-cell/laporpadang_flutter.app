import 'package:flutter/material.dart';
import 'package:laporpadang1/core/theme/app_colors.dart';
import 'package:laporpadang1/core/widgets/minang_pattern.dart';
import 'package:laporpadang1/models/notification_model.dart';
import 'package:laporpadang1/services/api_service.dart';
import 'package:timeago/timeago.dart' as timeago;

/// Screen untuk menampilkan notifikasi pengguna (DYNAMIC)
class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final ApiService _api = ApiService();
  List<NotificationModel> _notifications = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    timeago.setLocaleMessages('id', timeago.IdMessages());
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final notifications = await _api.getNotifications();
      setState(() {
        _notifications = notifications;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _markAllAsRead() async {
    try {
      await _api.markAllNotificationsAsRead();
      setState(() {
        _notifications = _notifications
            .map((n) => n.copyWith(isRead: true))
            .toList();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Semua notifikasi ditandai sudah dibaca'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal: $e')),
        );
      }
    }
  }

  Future<void> _markAsRead(NotificationModel notification) async {
    if (notification.isRead) return;

    try {
      await _api.markNotificationAsRead(notification.id);
      setState(() {
        final index = _notifications.indexWhere((n) => n.id == notification.id);
        if (index != -1) {
          _notifications[index] = notification.copyWith(isRead: true);
        }
      });
    } catch (e) {
      // Silent fail
    }
  }

  Map<String, List<NotificationModel>> _groupNotifications() {
    final now = DateTime.now();
    final today = <NotificationModel>[];
    final yesterday = <NotificationModel>[];
    final older = <NotificationModel>[];

    for (final notif in _notifications) {
      final diff = now.difference(notif.createdAt);
      if (diff.inHours < 24) {
        today.add(notif);
      } else if (diff.inDays == 1) {
        yesterday.add(notif);
      } else {
        older.add(notif);
      }
    }

    return {
      'today': today,
      'yesterday': yesterday,
      'older': older,
    };
  }

  IconData _getIconForTitle(String title) {
    if (title.contains('Selesai')) return Icons.check_circle;
    if (title.contains('Proses')) return Icons.pending;
    if (title.contains('Verifikasi')) return Icons.verified;
    if (title.contains('Ditolak')) return Icons.cancel;
    if (title.contains('Catatan') || title.contains('Komentar')) return Icons.comment;
    if (title.contains('Sistem')) return Icons.info;
    if (title.contains('Pengumuman')) return Icons.announcement;
    return Icons.notifications;
  }

  Color _getColorForTitle(String title) {
    if (title.contains('Selesai')) return AppColors.success;
    if (title.contains('Proses')) return AppColors.info;
    if (title.contains('Verifikasi')) return AppColors.primaryGreen;
    if (title.contains('Ditolak')) return AppColors.error;
    if (title.contains('Catatan') || title.contains('Komentar')) return AppColors.warning;
    if (title.contains('Sistem')) return AppColors.warning;
    if (title.contains('Pengumuman')) return AppColors.error;
    return AppColors.info;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: Stack(
        children: [
          const MinangPattern(opacity: 0.02, color: AppColors.primaryGreen),
          CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                pinned: true,
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
                expandedHeight: 120,
                flexibleSpace: FlexibleSpaceBar(
                  title: const Text(
                    'Notifikasi',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: AppColors.primaryGradient,
                    ),
                  ),
                ),
                actions: [
                  if (_notifications.any((n) => !n.isRead))
                    IconButton(
                      icon: const Icon(Icons.done_all),
                      tooltip: 'Tandai semua sudah dibaca',
                      onPressed: _markAllAsRead,
                    ),
                ],
              ),

              // Content
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: _loading
                    ? SliverToBoxAdapter(
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(40),
                            child: Column(
                              children: const [
                                CircularProgressIndicator(),
                                SizedBox(height: 16),
                                Text('Memuat notifikasi...'),
                              ],
                            ),
                          ),
                        ),
                      )
                    : _error != null
                        ? SliverToBoxAdapter(
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.all(40),
                                child: Column(
                                  children: [
                                    const Icon(Icons.error_outline,
                                        size: 64, color: AppColors.error),
                                    const SizedBox(height: 16),
                                    Text('Gagal memuat notifikasi'),
                                    const SizedBox(height: 8),
                                    Text(_error!,
                                        style: const TextStyle(fontSize: 12)),
                                    const SizedBox(height: 16),
                                    ElevatedButton.icon(
                                      onPressed: _loadNotifications,
                                      icon: const Icon(Icons.refresh),
                                      label: const Text('Coba Lagi'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : _notifications.isEmpty
                            ? SliverToBoxAdapter(
                                child: Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(40),
                                    child: Column(
                                      children: const [
                                        Icon(Icons.notifications_none,
                                            size: 80, color: AppColors.gray),
                                        SizedBox(height: 16),
                                        Text(
                                          'Belum ada notifikasi',
                                          style: TextStyle(
                                              fontSize: 16,
                                              color: AppColors.darkGray),
                                        ),
                                        SizedBox(height: 8),
                                        Text(
                                          'Notifikasi akan muncul saat ada update laporan Anda',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              fontSize: 13, color: AppColors.gray),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )
                            : _buildNotificationList(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationList() {
    final grouped = _groupNotifications();

    return SliverList(
      delegate: SliverChildListDelegate([
        // Today Section
        if (grouped['today']!.isNotEmpty) ...[
          _buildSectionHeader('Hari Ini'),
          const SizedBox(height: 12),
          ...grouped['today']!.map((n) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildNotificationCard(n),
              )),
          const SizedBox(height: 12),
        ],

        // Yesterday Section
        if (grouped['yesterday']!.isNotEmpty) ...[
          _buildSectionHeader('Kemarin'),
          const SizedBox(height: 12),
          ...grouped['yesterday']!.map((n) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildNotificationCard(n),
              )),
          const SizedBox(height: 12),
        ],

        // Older Section
        if (grouped['older']!.isNotEmpty) ...[
          _buildSectionHeader('Sebelumnya'),
          const SizedBox(height: 12),
          ...grouped['older']!.map((n) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildNotificationCard(n),
              )),
        ],

        const SizedBox(height: 100),
      ]),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppColors.darkGray,
      ),
    );
  }

  Widget _buildNotificationCard(NotificationModel notification) {
    final icon = _getIconForTitle(notification.title);
    final iconColor = _getColorForTitle(notification.title);
    final timeAgo = timeago.format(notification.createdAt, locale: 'id');

    return Container(
      decoration: BoxDecoration(
        color: notification.isRead
            ? Colors.white
            : AppColors.primaryGreen.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: notification.isRead
              ? Colors.grey[200]!
              : AppColors.primaryGreen.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _markAsRead(notification),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: iconColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: notification.isRead
                                    ? FontWeight.w600
                                    : FontWeight.bold,
                                color: AppColors.black,
                              ),
                            ),
                          ),
                          if (!notification.isRead)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.primaryGreen,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        notification.message,
                        style: TextStyle(
                          fontSize: 13,
                          color: notification.isRead
                              ? AppColors.gray
                              : AppColors.darkGray,
                          height: 1.4,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time,
                            size: 14,
                            color: AppColors.gray,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            timeAgo,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.gray,
                            ),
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
      ),
    );
  }
}

import 'dart:async';
import 'package:laporpadang1/services/api_service.dart';
import 'package:laporpadang1/services/notification_service.dart';
import 'package:laporpadang1/models/notification_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service untuk polling notifikasi baru dan trigger push notification
class NotificationPollingService {
  static final NotificationPollingService _instance =
      NotificationPollingService._internal();
  factory NotificationPollingService() => _instance;
  NotificationPollingService._internal();

  final ApiService _api = ApiService();
  final NotificationService _notificationService = NotificationService();

  Timer? _timer;
  List<int> _shownNotificationIds = [];
  bool _isPolling = false;

  /// Start polling untuk notifikasi baru setiap 30 detik
  Future<void> startPolling() async {
    if (_isPolling) return;

    _isPolling = true;
    await _loadShownNotifications();

    // Check immediately
    await _checkNewNotifications();

    // Poll every 30 seconds
    _timer = Timer.periodic(const Duration(seconds: 30), (timer) async {
      await _checkNewNotifications();
    });

    print('📡 Notification polling started (every 30s)');
  }

  /// Stop polling
  void stopPolling() {
    _timer?.cancel();
    _timer = null;
    _isPolling = false;
    print('🛑 Notification polling stopped');
  }

  /// Check for new notifications
  Future<void> _checkNewNotifications() async {
    try {
      // Check if notifications are enabled
      final enabled = await _notificationService.areNotificationsEnabled();
      if (!enabled) return;

      final notifications = await _api.getNotifications();

      for (final notification in notifications) {
        // Only show unread notifications that we haven't shown yet
        if (!notification.isRead &&
            !_shownNotificationIds.contains(notification.id)) {
          // Trigger push notification
          await _showPushNotification(notification);

          // Mark as shown
          _shownNotificationIds.add(notification.id);
          await _saveShownNotifications();
        }
      }
    } catch (e) {
      // Silent fail - don't disrupt user experience
      print('⚠️ Error checking notifications: $e');
    }
  }

  /// Show push notification
  Future<void> _showPushNotification(NotificationModel notification) async {
    await _notificationService.showNotification(
      title: notification.title,
      body: notification.message,
      payload: 'notification:${notification.id}',
    );

    print('📩 Push notification sent: ${notification.title}');
  }

  /// Load shown notification IDs from storage
  Future<void> _loadShownNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList('shown_notification_ids') ?? [];
    _shownNotificationIds = ids.map((e) => int.parse(e)).toList();
  }

  /// Save shown notification IDs to storage
  Future<void> _saveShownNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = _shownNotificationIds.map((e) => e.toString()).toList();
    await prefs.setStringList('shown_notification_ids', ids);
  }

  /// Clear shown notifications (for testing or reset)
  Future<void> clearShownNotifications() async {
    _shownNotificationIds.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('shown_notification_ids');
    print('🗑️ Cleared shown notifications');
  }

  /// Check if polling is active
  bool get isPolling => _isPolling;
}

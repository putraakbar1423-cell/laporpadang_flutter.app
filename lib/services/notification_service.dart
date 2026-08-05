import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  /// Initialize notification service
  Future<void> initialize() async {
    if (_initialized) return;

    // Initialize timezone
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

    // Android settings
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS settings (if needed in future)
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    // Initialize
    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request permissions for Android 13+
    await _requestPermissions();

    _initialized = true;
    print('✅ NotificationService initialized');
  }

  /// Request notification permissions
  Future<void> _requestPermissions() async {
    final androidPlugin =
        _notifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
    }
  }

  /// Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    print('Notification tapped: ${response.payload}');
    // TODO: Navigate to specific report detail if needed
    // You can use payload to store report_id and navigate
  }

  /// Show notification like WhatsApp
  Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!_initialized) {
      await initialize();
    }

    const androidDetails = AndroidNotificationDetails(
      'laporpadang_channel', // Channel ID
      'LaporPadang Notifications', // Channel name
      channelDescription: 'Notifikasi untuk update status laporan',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      enableLights: true,
      color: Color(0xFFFF6B35), // Orange color like app theme
      ledColor: Color(0xFFFF6B35),
      ledOnMs: 1000,
      ledOffMs: 500,
      playSound: true,
      icon: '@mipmap/ic_launcher',
      styleInformation: BigTextStyleInformation(
        body,
        contentTitle: title,
        summaryText: 'LaporPadang',
      ),
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    // Show notification with unique ID based on timestamp
    final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    await _notifications.show(
      id,
      title,
      body,
      notificationDetails,
      payload: payload,
    );

    print('📩 Notification sent: $title');
  }

  /// Show notification for report status update
  Future<void> showReportStatusNotification({
    required int reportId,
    required String status,
    required String? adminNote,
  }) async {
    String title;
    String body;

    switch (status.toLowerCase()) {
      case 'pending':
        title = '📝 Laporan Diterima';
        body = 'Laporan #$reportId Anda sedang menunggu verifikasi';
        break;
      case 'verified':
        title = '✅ Laporan Diverifikasi';
        body = 'Laporan #$reportId telah diverifikasi oleh admin';
        break;
      case 'in_progress':
        title = '🔧 Laporan Sedang Ditangani';
        body = 'Laporan #$reportId sedang dalam proses penanganan';
        break;
      case 'resolved':
        title = '🎉 Laporan Selesai';
        body = 'Laporan #$reportId telah selesai ditangani';
        break;
      case 'rejected':
        title = '❌ Laporan Ditolak';
        body = adminNote ?? 'Laporan #$reportId telah ditolak';
        break;
      default:
        title = '📢 Update Laporan';
        body = 'Status laporan #$reportId telah diperbarui';
    }

    if (adminNote != null && status.toLowerCase() != 'rejected') {
      body += '\n\n💬 Catatan Admin: $adminNote';
    }

    await showNotification(
      title: title,
      body: body,
      payload: 'report:$reportId',
    );
  }

  /// Check if notifications are enabled
  Future<bool> areNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('notifications_enabled') ?? true;
  }

  /// Enable/disable notifications
  Future<void> setNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', enabled);
  }

  /// Cancel all notifications
  Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }

  /// Cancel specific notification
  Future<void> cancel(int id) async {
    await _notifications.cancel(id);
  }
}

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/violation.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {},
    );

    // Create notification channel for Android
    const androidChannel = AndroidNotificationChannel(
      'violation_channel',
      'Pelanggaran',
      description: 'Notifikasi untuk pelanggaran keamanan',
      importance: Importance.high,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);

    // Request permission for Android 13+
    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  Future<void> showViolationNotification(Violation violation) async {
    const androidDetails = AndroidNotificationDetails(
      'violation_channel',
      'Pelanggaran',
      channelDescription: 'Notifikasi untuk pelanggaran keamanan',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      violation.timestamp.millisecondsSinceEpoch % 100000,
      'Pelanggaran Terdeteksi!',
      'Anda keluar aplikasi selama ${violation.duration.inSeconds} detik. '
      'Ini melanggar aturan keamanan.',
      details,
    );
  }

  Future<void> showAutoStopNotification() async {
    const androidDetails = AndroidNotificationDetails(
      'violation_channel',
      'Pelanggaran',
      channelDescription: 'Notifikasi untuk pelanggaran keamanan',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      999,
      'Mode Dihentikan Otomatis',
      'Mode keamanan dihentikan karena mencapai 3 kali pelanggaran.',
      details,
    );
  }
}


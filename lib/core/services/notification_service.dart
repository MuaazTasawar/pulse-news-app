// lib/core/services/notification_service.dart

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

class NotificationService {
  static final NotificationService _instance =
  NotificationService._internal();

  factory NotificationService() => _instance;

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();

    const androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
    );

    // Android 13+ permission
    await _plugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    // Create channels (required for Android 8+)
    await _createNotificationChannels();

    _initialized = true;
  }

  Future<void> _createNotificationChannels() async {
    const breakingChannel = AndroidNotificationChannel(
      'breaking_news',
      'Breaking News',
      description: 'Urgent breaking news alerts',
      importance: Importance.max,
    );

    const stockChannel = AndroidNotificationChannel(
      'stock_alerts',
      'Stock Alerts',
      description: 'Stock and commodity price alerts',
      importance: Importance.high,
    );

    const dailyChannel = AndroidNotificationChannel(
      'daily_digest',
      'Daily Digest',
      description: 'Daily morning news summary',
      importance: Importance.defaultImportance,
    );

    final androidPlugin =
    _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.createNotificationChannel(breakingChannel);
    await androidPlugin?.createNotificationChannel(stockChannel);
    await androidPlugin?.createNotificationChannel(dailyChannel);
  }

  // ── Breaking News ─────────────────────────────────────────────
  Future<void> showBreakingNews(String title, String body) async {
    await init();

    await _plugin.show(
      0,
      '🔴 BREAKING: $title',
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'breaking_news',
          'Breaking News',
          channelDescription: 'Urgent breaking news alerts',
          importance: Importance.max,
          priority: Priority.high,
          color: const Color(0xFF00D4FF),
          styleInformation: BigTextStyleInformation(body),
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }

  // ── Stock Alert ───────────────────────────────────────────────
  Future<void> showStockAlert(
      String symbol, String name, double price, String condition) async {
    await init();

    final directionIcon = condition == 'above' ? '📈' : '📉';

    await _plugin.show(
      symbol.hashCode,
      '$directionIcon $name Price Alert',
      '$symbol hit \$${price.toStringAsFixed(2)} ($condition target)',
      NotificationDetails(
        android: AndroidNotificationDetails(
          'stock_alerts',
          'Stock Alerts',
          channelDescription: 'Stock and commodity price alerts',
          importance: Importance.high,
          priority: Priority.high,
          color: const Color(0xFF00D4FF),
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }

  // ── Daily Digest ───────────────────────────────────────────────
  Future<void> scheduleDailyDigest() async {
    await init();

    await _plugin.zonedSchedule(
      999,
      '🌐 Your Daily PULSE Digest',
      'Top stories from around the world are ready.',
      _nextMorning(),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_digest',
          'Daily Digest',
          channelDescription: 'Daily morning news summary',
          importance: Importance.defaultImportance,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelDailyDigest() async {
    await _plugin.cancel(999);
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  tz.TZDateTime _nextMorning() {
    final now = tz.TZDateTime.now(tz.local);
    var morning =
    tz.TZDateTime(tz.local, now.year, now.month, now.day, 8);

    if (morning.isBefore(now)) {
      morning = morning.add(const Duration(days: 1));
    }

    return morning;
  }
}
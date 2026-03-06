import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final NotificationService instance = NotificationService._init();
  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  NotificationService._init();

  Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _initialized = true;
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Bildirime tıklandığında yapılacak işlemler
  }

  // İzin iste
  Future<bool> requestPermission() async {
    final android = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    
    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      return granted ?? false;
    }
    return true;
  }

  // Yatış saati hatırlatıcısı ayarla
  Future<void> scheduleBedtimeReminder(int hour, int minute) async {
    await _cancelNotification(1);

    final now = DateTime.now();
    var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);
    
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _notifications.zonedSchedule(
      1,
      '🌙 Yatma Zamanı!',
      'Düzenli uyku için yatağınıza gitme zamanı geldi.',
      tz.TZDateTime.from(scheduledDate, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'bedtime_reminder',
          'Yatma Hatırlatıcısı',
          channelDescription: 'Yatma saati hatırlatmaları',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'bedtime',
    );

    // Tercihi kaydet
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('bedtime_hour', hour);
    await prefs.setInt('bedtime_minute', minute);
    await prefs.setBool('bedtime_enabled', true);
  }

  // Kalkış saati hatırlatıcısı ayarla
  Future<void> scheduleWakeupReminder(int hour, int minute) async {
    await _cancelNotification(2);

    final now = DateTime.now();
    var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);
    
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _notifications.zonedSchedule(
      2,
      '☀️ Günaydın!',
      'Yeni bir güne başlama zamanı. Uyku kaydınızı eklemeyi unutmayın!',
      tz.TZDateTime.from(scheduledDate, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'wakeup_reminder',
          'Uyanma Hatırlatıcısı',
          channelDescription: 'Uyanma saati hatırlatmaları',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'wakeup',
    );

    // Tercihi kaydet
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('wakeup_hour', hour);
    await prefs.setInt('wakeup_minute', minute);
    await prefs.setBool('wakeup_enabled', true);
  }

  // Haftalık rapor bildirimi
  Future<void> scheduleWeeklyReport() async {
    await _cancelNotification(3);

    final now = DateTime.now();
    // Pazar günü saat 10:00'da
    var nextSunday = now.add(Duration(days: (7 - now.weekday) % 7));
    nextSunday = DateTime(nextSunday.year, nextSunday.month, nextSunday.day, 10, 0);
    
    if (nextSunday.isBefore(now)) {
      nextSunday = nextSunday.add(const Duration(days: 7));
    }

    await _notifications.zonedSchedule(
      3,
      '📊 Haftalık Uyku Raporu',
      'Geçen haftanın uyku analiziniz hazır. Detayları görmek için tıklayın.',
      tz.TZDateTime.from(nextSunday, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'weekly_report',
          'Haftalık Rapor',
          channelDescription: 'Haftalık uyku raporu bildirimleri',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      payload: 'weekly_report',
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('weekly_report_enabled', true);
  }

  // Bildirimi iptal et
  Future<void> _cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  // Tüm bildirimleri iptal et
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('bedtime_enabled', false);
    await prefs.setBool('wakeup_enabled', false);
    await prefs.setBool('weekly_report_enabled', false);
  }

  // Yatma hatırlatıcısını iptal et
  Future<void> cancelBedtimeReminder() async {
    await _cancelNotification(1);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('bedtime_enabled', false);
  }

  // Uyanma hatırlatıcısını iptal et
  Future<void> cancelWakeupReminder() async {
    await _cancelNotification(2);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('wakeup_enabled', false);
  }

  // Haftalık rapor bildirimini iptal et
  Future<void> cancelWeeklyReport() async {
    await _cancelNotification(3);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('weekly_report_enabled', false);
  }

  // Kayıtlı tercihleri al
  Future<Map<String, dynamic>> getPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'bedtime_enabled': prefs.getBool('bedtime_enabled') ?? false,
      'bedtime_hour': prefs.getInt('bedtime_hour') ?? 23,
      'bedtime_minute': prefs.getInt('bedtime_minute') ?? 0,
      'wakeup_enabled': prefs.getBool('wakeup_enabled') ?? false,
      'wakeup_hour': prefs.getInt('wakeup_hour') ?? 7,
      'wakeup_minute': prefs.getInt('wakeup_minute') ?? 0,
      'weekly_report_enabled': prefs.getBool('weekly_report_enabled') ?? false,
    };
  }
}

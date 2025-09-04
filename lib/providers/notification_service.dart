import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _fln = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    
    // Use system local timezone - exactly as shown on device
    tz.setLocalLocation(tz.local);
    print('Using device system timezone: ${tz.local.name}');
    print('Device time: ${DateTime.now()}');

    const DarwinInitializationSettings iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const InitializationSettings initSettings = InitializationSettings(iOS: iosInit, macOS: iosInit);
    await _fln.initialize(initSettings);

    print('Notification service initialized successfully');

    _initialized = true;
  }

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
  }) async {
    await initialize();
    
    final now = DateTime.now();
    print('Device time now: $now');
    print('You want reminder at: $scheduledAt');
    
    // Use exactly the time you selected - no adjustments
    final tz.TZDateTime time = tz.TZDateTime.from(scheduledAt, tz.local);
    final currentTZTime = tz.TZDateTime.now(tz.local);
    
    print('Reminder will fire at: $time');
    print('Current device time: $currentTZTime');
    print('Time until reminder: ${time.difference(currentTZTime)}');

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(iOS: iosDetails, macOS: iosDetails);

    try {
      await _fln.zonedSchedule(
        id,
        title,
        body,
        time,
        details,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        androidAllowWhileIdle: true,
        payload: 'show_$id',
      );
      print('✅ Notification scheduled successfully with id: $id');
    } catch (e) {
      print('❌ Error scheduling notification: $e');
      rethrow;
    }
  }

  Future<void> cancelNotification(int id) async {
    await initialize();
    await _fln.cancel(id);
  }
}



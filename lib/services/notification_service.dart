import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
  FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    // 1. تهيئة النطاقات الزمنية
    tz_data.initializeTimeZones();

    // ضبط التوقيت المحلي (الجزائر)
    try {
      tz.setLocalLocation(tz.getLocation('Africa/Algiers'));
    } catch (e) {
      tz.setLocalLocation(tz.getLocation('GMT'));
    }

    // 2. إعدادات الأندرويد (أيقونة التطبيق)
    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    // 3. تهيئة المكتبة
    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse details) {
        // هنا يمكنك تحديد ماذا يحدث عند الضغط على الإشعار
        print("Notification clicked: ${details.payload}");
      },
    );

    // 4. إنشاء القناة برمجياً للأندرويد (حل مشكلة عدم ظهور الإشعارات)
    if (Platform.isAndroid) {
      final androidPlugin = _notificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

      if (androidPlugin != null) {
        // إنشاء القناة
        await androidPlugin.createNotificationChannel(const AndroidNotificationChannel(
          'baby_care_urgent_v2', // الـ ID المستخدم في الجدولة
          'Urgent Baby Care Reminders',
          description: 'Main channel for baby care alerts',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        ));

        // طلب الأذونات للأندرويد 13 فما فوق
        await androidPlugin.requestNotificationsPermission();

        try {
          await androidPlugin.requestExactAlarmsPermission();
        } catch (e) {
          print("Exact Alarm Permission Error: $e");
        }
      }
    }
  }

  // دالة لجدولة إشعار في وقت محدد
  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    final scheduledTime = tz.TZDateTime.from(scheduledDate, tz.local);

    // التحقق من أن الوقت ليس في الماضي
    if (scheduledTime.isBefore(tz.TZDateTime.now(tz.local))) {
      print("⚠️ Error: Target time $scheduledTime is in the past!");
      return;
    }

    try {
      await _notificationsPlugin.zonedSchedule(
        id,
        title, // يمكنك تغييره ليكون ديناميكياً أو "Reminder Notification"
        body,
        scheduledTime,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'baby_care_urgent_v2',
            'Urgent Baby Care Reminders',
            channelDescription: 'Main channel for baby care alerts',
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
            enableVibration: true,
            fullScreenIntent: true,
            category: AndroidNotificationCategory.reminder,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
      );
      print("✅ Notification scheduled successfully for: $scheduledTime");
    } catch (e) {
      print("❌ Scheduling Error: $e");
    }
  }

  // دالة لإرسال إشعار فوري (للتأكد من عمل النظام)
  static Future<void> showInstantNotification(String title, String body) async {
    await _notificationsPlugin.show(
      DateTime.now().millisecond,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'baby_care_urgent_v2',
          'Urgent Baby Care Reminders',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }
  static Future<void> showTest() async {
    await _notificationsPlugin.show(
      999,
      "Testing...",
      "If you see this, permissions are OK!",
      const NotificationDetails(
        android: AndroidNotificationDetails('baby_care_urgent_v2', 'Test'),
      ),
    );
  }
}

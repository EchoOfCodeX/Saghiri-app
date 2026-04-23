import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:babycare/services/notification_service.dart'; // استدعاء خدمتك القديمة

class FCMService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static Future<void> init() async {

    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('✅ User granted Firebase permission');


      String? token = await _messaging.getToken();
      print(" FCM Device Token: $token");


      // 3. التعامل مع التنبيهات والتطبيق مـفـتـوح (Foreground)
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print("📥 Received a message while app is open!");

        if (message.notification != null) {
          // هنا نستخدم خدمتك القديمة لإظهار التنبيه فوراً
          NotificationService.showInstantNotification(
            message.notification!.title ?? "Alert",
            message.notification!.body ?? "",
          );
        }
      });


      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    }
  }
}


Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print("🌙 Handling a background message: ${message.messageId}");
}
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:notification_demo2/services/notifiation_services.dart';

class FirebaseServices {
  static Future<void> init() async {
    await Firebase.initializeApp();

    /// Forground Notification....
    FirebaseMessaging.onMessage.listen((RemoteMessage msg) {
      NotificationServices.showLocalNoti(
        notiId: DateTime.now().microsecondsSinceEpoch.remainder(100000),
        title: "Testing FG Noti", //msg.notification?.title ?? "No Title",
        body: msg.notification?.body ?? "No Body",
      );
    });

    FirebaseMessaging.onBackgroundMessage(backgroundHandler);

    /// Trigger when user tap on notification
    FirebaseMessaging.onMessageOpenedApp.listen((msg) {
      print("👆 Notification tapped (background)}");

      // Handle navigation or action here
    });

    /// Terminated Notification.....
    FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? msg) {
      if (msg != null) {
        NotificationServices.showLocalNoti(
          notiId: DateTime.now().microsecondsSinceEpoch.remainder(100000),
          title: "Testing TM Noti", //msg.notification?.title ?? "No Title",
          body: msg.notification?.body ?? "No Body",
        );
      }
    });
  }
}

Future<void> backgroundHandler(RemoteMessage msg) async {
  NotificationServices.showLocalNoti(
    notiId: DateTime.now().microsecondsSinceEpoch.remainder(100000),
    title: "Testing TM Noti", //msg.notification?.title ?? "No Title",
    body: msg.notification?.body ?? "No Body",
  );
}

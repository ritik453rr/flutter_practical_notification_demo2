import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:notification_demo2/common/app_storage.dart';
import 'package:notification_demo2/services/firebase_services.dart';
import 'package:notification_demo2/services/notifiation_services.dart';
import 'package:notification_demo2/routing/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppStorage.initLocalStorage();
  await NotificationServices.initLocalNoti();
  await FirebaseServices.init();
  var accessToken = await NotificationServices.getAccessToken();

  // var fcmToken = await FirebaseMessaging.instance.getToken();
  // print("token:$fcmToken");
  print("Access token:$accessToken");
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: AppRouter.pages,
    );
  }
}

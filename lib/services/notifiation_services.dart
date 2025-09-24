import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;
import 'package:notification_demo2/common/app_storage.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationServices {
  //// Local Notifications Start....
  static final localNotiPlugin = FlutterLocalNotificationsPlugin();
  static const String firebaseScope =
      'https://www.googleapis.com/auth/cloud-platform';

  static Future<void> initLocalNoti() async {
    tz.initializeTimeZones();
    if (AppStorage.isLocalNotiInit()) {
      return;
    }

    await requestNotificationPermissions();
    // for Android
    const initSettingsAndroid = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    // for iOS
    const initSettingsIos = DarwinInitializationSettings();
    // for both platforms
    const initSettings = InitializationSettings(
      android: initSettingsAndroid,
      iOS: initSettingsIos,
    );
    // initialize the plugin with the settings
    await localNotiPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {},
    );
    // Added notification channel creation (required for Android 8.0+)
    await createNotificationChannel();
    // set notification init to true
    AppStorage.setLocalNoti(true);
  }

  // notification channel creation (required for Android 8.0+)
  static Future<void> createNotificationChannel() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'channelId',
      'channelName',
      description: 'description',
      importance: Importance.max,
      playSound: true, // Added sound option
    );

    await localNotiPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  /// Show notification with title and body
  static Future<void> showLocalNoti({
    required int notiId,
    required String title,
    required String body,
  }) async {
    await localNotiPlugin.show(notiId, title, body, notificationDetails());
  }

  /// Notification details for Android and iOS
  static NotificationDetails notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'channelId',
        'channelName',
        channelDescription: 'description',
        importance: Importance.max,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }

  /// Schedule notification at specific time
  static Future<void> scheduleLocalNoti({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    // String? payload,
  }) async {
    final scheduledTime = tz.TZDateTime.from(scheduledDate, tz.local);
    if (scheduledTime.isBefore(tz.TZDateTime.now(tz.local))) {
      throw Exception('Cannot schedule notification in the past');
    }
    await localNotiPlugin.zonedSchedule(
      id,
      title,
      body,
      scheduledTime,
      notificationDetails(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: "Custom_payload",
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // static Future<void> cancelNotification(int id) async {
  //   await localNotiPlugin.cancel(id);
  // }

  // static Future<void> cancelAllNotifications() async {
  //   await localNotiPlugin.cancelAll();
  // }

  //  Request notification permissions for iOS and Android.
  static Future<void> requestNotificationPermissions() async {
    // for iOS
    await localNotiPlugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    // for Android
    await localNotiPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  /// Push notification start....
  /// This method is used to send a push notification using the FCM API.
  static Future<void> sendPushNotification({
    String? fcmToken,
    String? title,
    String? body,
  }) async {
    final accessToken = await getAccessToken();
    const url =
        'https://fcm.googleapis.com/v1/projects/notifications-practical/messages:send';
    final Map<String, dynamic> notification = {
      "message": {
        "token": fcmToken,
        "notification": {"title": title, "body": body},
      },
    };
    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: json.encode(notification),
    );
    if (response.statusCode == 200) {
      debugPrint('Notification sent successfully');
    } else {
      debugPrint('Error sending notification: ${response.statusCode}');
      debugPrint('Error response body: ${response.body}');
    }
  }

  /// Method to get the access token using the service account JSON.
  static Future<String> getAccessToken() async {
    final serviceAccountJson = {
      "type": "service_account",
      "project_id": "notification-demo2-49674",
      "private_key_id": "005c0c1eb4245cd76be71a5afc3314bb7ff83e76",
      "private_key":
          "-----BEGIN PRIVATE KEY-----\nMIIEvgIBADANBgkqhkiG9w0BAQEFAASCBKgwggSkAgEAAoIBAQCzWRwUPuT/hpMO\nBuRei1uU3NNBuxJk81CNIearLbD3LjrA6KtvbhgXO8uF24nywgmDFEMlMlq8ZFWQ\ngIFbMUNpr7qrQjT0poIVDhrixGQiatRJ9gE3MwVzBjgZhRokMnjqOMxKPa+PlpmY\nWqQhCXRjMBqcfh7c97SnWAkPj4LHSsBpAHwRAFkCJkffW5nwBTQglyq+DzMyDdOy\nLcgi4sZaNZrAy6Mn8fSDoO4oLx+nOMbSkgsj6B1j8SmzDHZA+Z2YcFxyCzGj4wDQ\nk0ZTa0a4komjCybUcFD3vNpAIzTsWiEWYedeLXErMxA6mVmrsBNluLMyqJwuGygz\ndmXtqlXDAgMBAAECggEAGbUiMzy4sm/l0FLolSzAmdv1ZCyefF3sI+7CE7Ne9G9p\n+JDhUf2j8mCd0bggU+3AU0uqPEC1hN+U7DufTyUGlrWbukSpNpBPgRkefXbNK6nI\neDmM/w6PL2eqzu2nS5z4fApcLiAddCWQKqiDckDasAULK3dgkSfoezxBQDu/8TTl\n64Cf3SqJFN8k4uiRhMJoePf18VrlYMm/Mm/L8OUdcvXkUs/4GAyZvfZikZH3uk29\nJWbC82PPRZjBhIeTzflcu5G0lJAwuZ7BI4wk6o0qCpl2+CyjRHqQbvfTXwDBaU2X\n3cgh3fiTpBUgLCCniU8X5qZ8AvWDANzfXs7rVF2MEQKBgQDyvQwFTLTDCNaVJ/Va\nmREKNXaaYJQHruNsVwpOaFJQsw0UZxQBAkUpjl+39jctTABb/8ztn2qct3+H7dpR\nfqMkLUOyW8x9Kgc1RIwILR3IxOuMR9Bqc9Y72OmT1UkIWvW4D2bLt3Oj0ne4nJ7F\n0JxV+sLgY+ZmRvcwyGXZfpPy3wKBgQC9JXtETYXJxIvgOZEvHbpNeKjL2LB0LF3M\n484BND2NJEKmtLqpLXMwX15NQEnGT4RM3sNckr/QiVfgTffe9AM6qRPqgIEp02vF\nYUNYyFZqEI1ik/pGL0gH45LX6uBEYlQw6AX2sgzgBevJ0iuHwdM64/I1Tzwib2ar\n8MCWzxj9nQKBgGne2mdVVWHbcPwNOY4SRMRXHSuoA+h19utB61TXW0+nSIUlkCwA\neXnuhwENenNfOqjloNPjO/SudAktTJNO0Iju1R/tufq9YfdxtkG6q8rtWG8Ow3Aq\npb3klbvMwtXKFnH5BbTEhsNlAKKcbQOKQSWfAXAtIkhpm1bDkOiTtKOxAoGBAK/R\ngnaoNP+ronXoLQuF76KJ0SXDI6qpfvuwmdJGtBxZo1cA0i3mIJfLXoYihzE+wvUN\ncL3Bb2mx8SyAbTMi0Uma1vd5QhcV/qy3z3lcp+7pufLzKIZK9wLWSK5KFvOaDzZy\nxvBc61jmSBoPMgV8ZxPrxT5Gi9hagy66mNrWYR2FAoGBAIa7qtUoXqH5Ks5khIUN\nQQr6doJs0WGBSlJQwOcPzdjOKA+ahtxC64S5aQvJvblAGqOoYxsOwbqs3+ecKLjJ\nlUHeIJudR+vpjNhG+zMZUXsnAnrn7wSvHXJDnEUb9T+Vd0EaTYKbtJwvtAL47s8f\nfjwXeK/Ihk3W6Mb4JUuT2baT\n-----END PRIVATE KEY-----\n",
      "client_email":
          "firebase-adminsdk-fbsvc@notification-demo2-49674.iam.gserviceaccount.com",
      "client_id": "103565471613666444332",
      "auth_uri": "https://accounts.google.com/o/oauth2/auth",
      "token_uri": "https://oauth2.googleapis.com/token",
      "auth_provider_x509_cert_url":
          "https://www.googleapis.com/oauth2/v1/certs",
      "client_x509_cert_url":
          "https://www.googleapis.com/robot/v1/metadata/x509/firebase-adminsdk-fbsvc%40notification-demo2-49674.iam.gserviceaccount.com",
      "universe_domain": "googleapis.com",
    };
    try {
      final client = await clientViaServiceAccount(
        ServiceAccountCredentials.fromJson(serviceAccountJson),
        [firebaseScope],
      );
      final accessToken = client.credentials.accessToken.data;
      debugPrint("Access Token is = $accessToken");
      return accessToken;
    } catch (e) {
      debugPrint("Error fetching access token: $e");
      rethrow;
    }
  }
}

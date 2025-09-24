import 'package:shared_preferences/shared_preferences.dart';

class AppStorage {
  /// Keys
  static const notiInitialized = "notiInitailized";

  static late SharedPreferences prefs;

  static Future<void> initLocalStorage() async {
    prefs = await SharedPreferences.getInstance();
  }

  static bool isLocalNotiInit() {
    return prefs.getBool(notiInitialized) ?? false;
  }

  static void setLocalNoti(bool value) {
    prefs.setBool(notiInitialized, value);
  }
}

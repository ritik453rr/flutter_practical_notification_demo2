import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:notification_demo2/common/common_ui.dart';
import 'package:notification_demo2/dialogs/notification_dialog.dart';
import 'package:notification_demo2/services/notifiation_services.dart';
import 'package:permission_handler/permission_handler.dart';

class HomeProvider extends ChangeNotifier {
  /// variables.....
  var scheduleTime = DateTime.now();
  void onTapLocalNoti({required BuildContext context}) async {
    final Permission notiPermission = Permission.notification;
    if (await notiPermission.status.isGranted) {
      NotificationServices.showLocalNoti(
        notiId: DateTime.now().microsecondsSinceEpoch.remainder(100000),
        title: "Test Notification",
        body: "Testing Body Message",
      );
    } else if (await notiPermission.status.isPermanentlyDenied) {
      if (!context.mounted) return;
      notiDialog(context: context);
    } else {
      notiPermission.request();
    }
  }

  void scheduleNotification({required BuildContext context}) async {
    Navigator.pop(context);
    final Permission notiPermission = Permission.notification;
    if (await notiPermission.status.isGranted) {
      try {
        await NotificationServices.scheduleLocalNoti(
          id: DateTime.now().microsecondsSinceEpoch.remainder(100000),
          title: "Scheduled Notification",
          body: "Test Notification Schedule",
          scheduledDate:
              scheduleTime, //DateTime.now().add(const Duration(seconds: 3 ),
        );
        CommonUi.toast(toastMsg: "Notification Scheduled for $scheduleTime");
      } catch (e) {
        CommonUi.toast(toastMsg: "$e");
      }
    } else if (await notiPermission.status.isPermanentlyDenied) {
      if (!context.mounted) return;
      notiDialog(context: context);
    } else {
      await notiPermission.request();
      if (await notiPermission.status.isGranted) {
        await NotificationServices.scheduleLocalNoti(
          id: DateTime.now().microsecondsSinceEpoch.remainder(100000),
          title: "Scheduled Notification",
          body: "Test Notification Schedule",
          scheduledDate:
              scheduleTime, //DateTime.now().add(const Duration(seconds: 3 ),
        );
        CommonUi.toast(toastMsg: "Notification Scheduled for $scheduleTime");
      }
    }
  }

  void onTapFloating(BuildContext context) {
    scheduleTime = DateTime.now();
    showModalBottomSheet(
      useSafeArea: true,
      context: context,
      elevation: 0,
      constraints: BoxConstraints(minWidth: double.infinity),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: IntrinsicHeight(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      onPressed: () {
                        scheduleNotification(context: context);
                      },
                      child: Text("Done"),
                    ),
                  ),
                  SizedBox(
                    height: 214,
                    child: CupertinoDatePicker(
                      mode: CupertinoDatePickerMode.dateAndTime,
                      minimumDate: DateTime.now(),
                      initialDateTime: DateTime.now(),
                      onDateTimeChanged: (DateTime newDateTime) {
                        scheduleTime = newDateTime;
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

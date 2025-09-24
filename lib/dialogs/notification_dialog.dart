import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

Future notiDialog({required BuildContext context}){
  return showDialog(
        context: context,
        builder: (ctx) {
          return AlertDialog.adaptive(
            title: Text("Permisson Required"),
            content: Text(
              "Please enable notification permission from your device settinngs",
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  openAppSettings();
                },
                child: Text("Open Setting"),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text("Cancel"),
              ),
            ],
          );
        },
      );
      
}
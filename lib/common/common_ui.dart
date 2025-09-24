import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

class CommonUi{
  static Future toast({required String toastMsg}) {
    return Fluttertoast.showToast(
      msg: toastMsg.toString(),
      backgroundColor: Colors.grey[800],
      toastLength: Toast.LENGTH_SHORT,
      textColor: Colors.white,
      fontSize: 16,
    );
  }

}
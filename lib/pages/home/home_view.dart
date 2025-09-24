import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:notification_demo2/pages/home/home_provider.dart';
import 'package:provider/provider.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final homeProvider = context.read<HomeProvider>();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        surfaceTintColor: Colors.blue,
        actionsPadding: EdgeInsets.only(right: 20),
        actions: [
          ElevatedButton(
            onPressed: () {
              homeProvider.onTapLocalNoti(context: context);
            },
            child: Text("Local Notification"),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          homeProvider.onTapFloating(context);
        },
        child: Icon(Icons.add),
      ),
          );
  }
}

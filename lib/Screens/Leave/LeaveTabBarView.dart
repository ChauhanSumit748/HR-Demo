import 'package:flutter/material.dart';
import 'package:hr_demo/Screens/Leave/ApplyLeaveScreen.dart';

class LeaveTabBarView extends StatelessWidget {
  const LeaveTabBarView({super.key});

  @override
  Widget build(BuildContext context) {
    var tabs = ['apply leave', 'total leave list'];
    return DefaultTabController(
        length: tabs.length,
        child: Scaffold(
            appBar: PreferredSize(
              preferredSize: const Size.fromHeight(80.0),
              child: AppBar(
                title: const Text('Leave'),
                bottom: const TabBar(
                  tabs: [
                    Tab(icon: Icon(Icons.directions_car)),
                    Tab(icon: Icon(Icons.directions_transit)),
                  ],
                ),
              ),
            ),
            body: const TabBarView(
              children: [
                ApplyLeaveScreen(),
                Icon(Icons.directions_transit),
              ],
            )));
  }
}

import 'package:flutter/material.dart';
import 'package:hr_demo/Screens/Work/LeaveApproveRejectScreen.dart';
import 'package:hr_demo/Services/MyIsarCollections/MyWorkList/MyWorkListCollection.dart';

class WorkItemDetails extends StatelessWidget {
  final MyWorkListCollection myWork;

  const WorkItemDetails({super.key, required this.myWork});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: myWork.screenID == 'leave'
            ? LeaveApproveRejectScreen(myWork: myWork)
            : const Text('Work item details Screen!'),
      ),
    );
  }
}

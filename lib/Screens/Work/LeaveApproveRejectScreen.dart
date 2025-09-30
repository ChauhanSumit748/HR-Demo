import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hr_demo/Controllers/Work/LeaveApproveRejectController.dart';
import 'package:hr_demo/Services/MyIsarCollections/MyWorkList/MyWorkListCollection.dart';
import 'package:hr_demo/Utils/MyWidgets/ShowLoadingScreen.dart';
import 'package:hr_demo/main.dart';
import 'package:intl/intl.dart';
import 'package:sizer/sizer.dart';

class LeaveApproveRejectScreen extends StatelessWidget {
  final MyWorkListCollection myWork;

  const LeaveApproveRejectScreen({super.key, required this.myWork});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LeaveApproveRejectController>(
      init: LeaveApproveRejectController(myWork: myWork),
      builder: (controller) => Scaffold(
        appBar: AppBar(
          title: Text(
            'Leave Approval',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18.sp,
            ),
          ),
          backgroundColor: Colors.lightBlueAccent,
        ),
        body: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(seconds: 1),
            child: controller.isLoading
                ? const ShowLoadingScreen()
                : controller.leaveData != null
                ? SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(2.w),
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Field')),
                    DataColumn(label: Text('Value')),
                  ],
                  rows: [
                    DataRow(
                      cells: [
                        const DataCell(Text('Employee Name')),
                        DataCell(Text(controller.employeeName ?? "")),
                      ],
                    ),
                    DataRow(
                      cells: [
                        const DataCell(Text('Employee Code')),
                        DataCell(Text(controller.employeeCode ?? "")),
                      ],
                    ),
                    DataRow(
                      cells: [
                        const DataCell(Text('Reason for leave')),
                        DataCell(
                            Text(controller.leaveData?['myLeaveReason'] ?? "")),
                      ],
                    ),
                    DataRow(
                      cells: [
                        const DataCell(Text('Leave start')),
                        DataCell(
                          Text(
                            DateFormat.yMMMEd().format(
                              DateTime.parse(
                                controller.leaveData!['myLeaveFromDate'],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    DataRow(
                      cells: [
                        const DataCell(Text('Leave end')),
                        DataCell(
                          Text(
                            DateFormat.yMMMEd().format(
                              DateTime.parse(
                                controller.leaveData!['myLeaveToDate'],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    DataRow(
                      cells: [
                        const DataCell(Text('Total Days Leave')),
                        DataCell(
                          Text(controller.leaveData!['myLeaveNoOfDays']),
                        ),
                      ],
                    ),
                    DataRow(
                      cells: [
                        const DataCell(Text('Leave Type')),
                        DataCell(
                          Text(controller.leaveData!['myLeaveType']),
                        ),
                      ],
                    ),
                    DataRow(
                      cells: [
                        const DataCell(Text('Leave Work Location')),
                        DataCell(
                          Text(controller.leaveData!['myLeaveWorkLocation']),
                        ),
                      ],
                    ),
                    DataRow(
                      cells: [
                        const DataCell(Text('Leave Status')),
                        DataCell(
                          Text(controller.leaveData!['myLeaveStatus']),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )
                : const Center(
              child: Text('No leave data found for this employee'), // Display an error message
            ),
          ),
        ),
        persistentFooterAlignment: AlignmentDirectional.center,
        persistentFooterButtons: myWork.approvalEmpId ==
            firebaseAuth.currentUser?.uid &&
            !controller.isLoading
            ? footerOfLeaveApproveScreen(controller: controller).children
            : [],
      ),
    );
  }

  Row footerOfLeaveApproveScreen(
      {required LeaveApproveRejectController controller}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        ElevatedButton(
          onPressed: controller.leaveApproveButtonHandler,
          child: const Text('Approve'),
        ),
        ElevatedButton(
          onPressed: controller.leaveRejectButtonHandler,
          child: const Text('Reject'),
        )
      ],
    );
  }
}

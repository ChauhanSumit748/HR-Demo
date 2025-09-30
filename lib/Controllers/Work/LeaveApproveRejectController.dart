import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:hr_demo/Services/Apis/Leave/LeaveConnect.dart';
import 'package:hr_demo/Services/Apis/Work/LeaveApproveRejectConnect.dart';
import 'package:hr_demo/Services/MyIsarCollections/MyWorkList/MyWorkListCollection.dart';
import 'package:hr_demo/main.dart';

class LeaveApproveRejectController extends GetxController {
  bool isLoading = true;
  final MyWorkListCollection myWork;
  String? employeeName;
  String? employeeCode;
  Map<String, dynamic>? leaveData;

  LeaveApproveRejectController({required this.myWork});

  leaveApproveButtonHandler() async {
    isLoading = true;
    update();
    //debugPrint("Before approveRejectLeaveApi - leaveID: ${myWork.workID}, changeStatusTo: 'approve', leaveAppliedBy: ${myWork.myWorkCreatedBy}, managerID: ${myWork.approvalEmpId}");
    await LeaveConnect().approveRejectLeaveApi(
      leaveID: myWork.workID,
      changeStatusTo: 'approve',
      leaveAppliedBy: myWork.myWorkCreatedBy,
      managerID: myWork.approvalEmpId,
    );
    isLoading = false;
    update();
   // debugPrint("After approveRejectLeaveApi");
    Navigator.of(navigatorKey.currentContext!).pop();
  }

  leaveRejectButtonHandler() async {
    isLoading = true;
    update();
   // debugPrint("Before approveRejectLeaveApi - leaveID: ${myWork.workID}, changeStatusTo: 'reject', leaveAppliedBy: ${myWork.myWorkCreatedBy}, managerID: ${myWork.approvalEmpId}");
    await LeaveConnect().approveRejectLeaveApi(
      leaveID: myWork.workID,
      changeStatusTo: 'reject',
      leaveAppliedBy: myWork.myWorkCreatedBy,
      managerID: myWork.approvalEmpId,
    );
    isLoading = false;
    update();
    //debugPrint("After approveRejectLeaveApi");
    Navigator.of(navigatorKey.currentContext!).pop();
  }
  Future<void> fetchEmployeeInfo(String employeeUid) async {
    try {
      final userDoc = await FirebaseFirestore.instance.collection('employeesList').doc(employeeUid).get();
      if (userDoc.exists) {
        final userData = userDoc.data();
        final firstName = userData; 'userFirstName';
        final middleName = userData; 'userMiddleName';
        final lastName = userData; 'userLastName';
        employeeName = '$firstName $middleName $lastName';
        employeeCode = userData.toString() ?? ""; 'userEmployeeCode';
        update();
      }
    } catch (e) {
      debugPrint('Error fetching employee info: $e');
    }
  }

  @override
  Future<void> onInit() async {
    super.onInit();
    try {
      leaveData = await LeaveApproveRejectConnect().getUserLeaveDetailsApi(
        myWork: myWork,
      );
      if (leaveData != null) {
        debugPrint('leaveData | ${leaveData!['myLeaveNoOfDays']}');
        debugPrint('leaveData | ${leaveData!['myLeaveFromDate']}');
        debugPrint('leaveData | ${leaveData!['myLeaveToDate']}');
        await fetchEmployeeInfo(myWork.myWorkCreatedBy);
      } else {
        debugPrint('No leave data found for the employee');
      }
    } catch (e) {
      debugPrint('Error fetching leave data: $e');
    } finally {
      isLoading = false;
      update();
    }
  }

}

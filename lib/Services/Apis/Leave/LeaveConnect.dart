import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:hr_demo/Services/MyIsarCollections/Leave/LeaveCollection.dart';
import 'package:hr_demo/Services/MyIsarCollections/MyWorkList/MyWorkListCollection.dart';
import 'package:hr_demo/main.dart';
import 'package:isar/isar.dart';
import '../../../Utils/Utils.dart';
import '../Work/MyWorklistConnect.dart';

class LeaveConnect extends GetConnect {

  Future<void> applyLeaveApi({required Map<String, String> leaveEntry}) async {
    try {
      Response res = await post(
        '${Utils.apiUrl2}/applyLeave',
        json.encode({
          'leaveEntry': leaveEntry,
        }), // Convert leaveEntry to JSON string
        headers: await Utils().getHeaders(),
      );

      debugPrint('applyLeave | RES | ${res.statusCode}');
      debugPrint('applyLeave | RES | ${res.body}');
      debugPrint('applyLeave | REQ HEADERS | ${await Utils().getHeaders()}');

      if (res.statusCode == 200) {
        // var responseBody = json.decode(res.body);
        Utils().showSnackBar(message: res.body['message']);
        if (res.body['message'].contains('success')) {
          await isar.writeTxn(() async {
            await isar.leaveCollections.put(LeaveCollection(
              leaveID: res.body['leaveID'],
              myLeaveWorkLocation: leaveEntry['myLeaveWorkLocation'].toString(),
              myLeaveManagerUID: leaveEntry['myLeaveManagerUID'].toString(),
              myLeaveType: leaveEntry['myLeaveType'].toString(),
              myLeaveFromDate: leaveEntry['myLeaveFromDate'].toString(),
              myLeaveToDate: leaveEntry['myLeaveToDate'].toString(),
              myLeaveNoOfDays: leaveEntry['myLeaveNoOfDays'].toString(),
              myLeaveReason: leaveEntry['myLeaveReason'].toString(),
              myLeaveStatus: LeaveStatus().applied,
            ));
          });
          await MyWorklistConnect().myWorklistApi(
            workType: 'leave',
            approvalEmpId: leaveEntry['myLeaveManagerUID'].toString(),
            workID: res.body['leaveID'],
          );
        }
      } else {
        throw Exception('Failed to apply leave: ${res.body}');
      }
    } catch (error) {
      debugPrint('Error applying leave: $error');
      Utils().showSnackBar(message: 'Failed to apply leave. Please try again.');
    }
  }


  approveRejectLeaveApi(
      {required String leaveID,
        required String changeStatusTo,
        required String leaveAppliedBy,
        required String managerID}) async {
    try {
      debugPrint('approveRejectLeaveApi | Requesting approval/rejection of leave...');

      Response res = await post(
        '${Utils.apiUrl}/approveRejectLeave',
        {
          'managerID': managerID,
          'leaveID': leaveID,
          'changeStatusTo': changeStatusTo.toLowerCase(),
          'leaveAppliedBy': leaveAppliedBy
        },
        headers: await Utils().getHeaders(),
      );

      debugPrint('approveRejectLeaveApi | Response Status Code: ${res.statusCode}');
      debugPrint('approveRejectLeaveApi | Response Body: ${res.body}');

      if (res.statusCode != 200) {
        debugPrint('approveRejectLeaveApi | Request failed with status code ${res.statusCode}');
        return throw res.body.toString();
      }

      LeaveCollection? leaveCollection = await isar.leaveCollections
          .filter()
          .leaveIDEqualTo(leaveID)
          .build()
          .findFirst();

      MyWorkListCollection? myWorkListCollection = await isar
          .myWorkListCollections
          .filter()
          .workIDEqualTo(leaveID)
          .build()
          .findFirst();

      if (leaveCollection != null) {
        leaveCollection.myLeaveStatus = changeStatusTo.toLowerCase() == 'approve'
            ? LeaveStatus().approved
            : changeStatusTo.toLowerCase() == 'reject'
            ? LeaveStatus().rejected
            : LeaveStatus().applied;

        await isar.writeTxn(() async {
          await isar.leaveCollections.put(leaveCollection);
        });

        if (myWorkListCollection != null) {
          await isar.writeTxn(() async {
            await isar.myWorkListCollections.put(myWorkListCollection);
          });
        }
      }

      debugPrint('approveRejectLeaveApi | Leave approval/rejection completed successfully.');
    } catch (e) {
      debugPrint('approveRejectLeaveApi | An error occurred: $e');
    }
  }


  getAllLeavesByUserApi() async {
    Response res = await post('${Utils.apiUrl}/getAllLeavesByUser', {},
        headers: await Utils().getHeaders());
    debugPrint('applyLeave | RES | ${res.statusCode}');
    debugPrint('applyLeave | RES | ${res.body}');
    if (res.statusCode != 200) {
      return throw res.body.toString();
    }
    List<LeaveCollection> leavesList = [];
    for (var leave in res.body['leaveEntries']) {
      leavesList.add(LeaveCollection(
        leaveID: leave['leaveID'],
        myLeaveWorkLocation: leave['myLeaveWorkLocation'],
        myLeaveManagerUID: leave['myLeaveManagerUID'],
        myLeaveType: leave['myLeaveType'],
        myLeaveFromDate: leave['myLeaveFromDate'],
        myLeaveToDate: leave['myLeaveToDate'],
        myLeaveNoOfDays: leave['myLeaveNoOfDays'],
        myLeaveReason: leave['myLeaveReason'],
        myLeaveStatus: leave['myLeaveStatus'],
      ));
    }
    await isar.writeTxn(() async {
      await isar.leaveCollections.putAll(leavesList);
    });
  }
}

import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:hr_demo/Services/MyIsarCollections/MyWorkList/MyWorkListCollection.dart';

import '../../../Utils/Utils.dart';

class LeaveApproveRejectConnect extends GetConnect {
  
  getUserLeaveDetailsApi({required MyWorkListCollection myWork}) async {
    Response res = await post(
        '${Utils.apiUrl}/getUserLeaveDetails',
        {
         // 'leaveAppliedBy': myWork.myWorkCreatedBy,
          'leaveID': myWork.workID,
        },
        headers: await Utils().getHeaders());

    debugPrint('getUserLeaveDetailsApi | res | ${res.statusCode}');
    debugPrint('getUserLeaveDetailsApi | res | ${res.body}');
    if (res.statusCode == 200) {
      // var body = jsonDecode(res.body);
      if (res.body['message'] == "No employee found!") {
        return null; // Return null to indicate no data found
      }
      return res.body['leaveData'];
    }
  }
}

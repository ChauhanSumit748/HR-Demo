import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../Utils/Utils.dart';

class AttendanceConnect extends GetConnect {
  applyAttendanceRegulariseApi(
      {required Map<String, dynamic> applyAttendanceRegulariseData}) async {
    Response res = await post('${Utils.apiUrl}/applyAttendanceRegularise',
        applyAttendanceRegulariseData,
        headers: await Utils().getHeaders());

    debugPrint('applyAttendanceRegulariseApi | ${res.statusCode}');
    debugPrint('applyAttendanceRegulariseApi | ${res.body}');

    if (res.statusCode == 200) {
      Utils().showSnackBar(message: res.body['message']);
    }
  }
}

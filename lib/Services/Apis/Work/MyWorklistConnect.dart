import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:hr_demo/Services/MyIsarCollections/MyWorkList/MyWorkListCollection.dart';
import 'package:intl/intl.dart';

import '../../../Utils/Utils.dart';
import '../../../main.dart';

class MyWorklistConnect extends GetConnect {
  myWorklistApi(
      {required String workType,
      required String approvalEmpId,
      required String workID}) async {
    String dateInserted =
            DateFormat("yyyy-MM-dd").format(DateTime.now()).toString(),
        screenName = 'MyWorklistConnect.dart';
    Response res = await post(
        '${Utils.apiUrl}/myWorklist',
        {
          'screenID': workType,
          'screenName': screenName,
          'approvalEmpId': approvalEmpId,
          'workID': workID,
          'dateInserted': dateInserted,
          'myWorkCreatedBy': firebaseAuth.currentUser!.uid
        },
        headers: await Utils().getHeaders());

    debugPrint('myWorklist Api | RES | ${res.statusCode}');
    debugPrint('myWorklist Api | RES | ${res.body}');

    res.statusCode != 200
        ? throw res.body.toString()
        : await isar.writeTxn(() async {
            await isar.myWorkListCollections.put(MyWorkListCollection(
                myWorkListID: res.body['myWorkListID'],
                approvalEmpId: approvalEmpId,
                dateInserted: dateInserted,
                workID: workID,
                screenName: screenName,
                screenID: workType,
                myWorkCreatedBy: firebaseAuth.currentUser!.uid));
          });
  }

  getMyWorklistApi() async {
    Response res = await post('${Utils.apiUrl}/getMyWorklist', {},
        headers: await Utils().getHeaders());

    debugPrint('getMyWorklist Api Api | RES | ${res.statusCode}');
    // debugPrint('getMyWorklist Api Api | RES | ${res.body['myWorklist'][0]}');
    if (res.statusCode != 200) {
      return throw res.body.toString();
    }
    List<MyWorkListCollection> myWorkListCollectionList = [];
    for (var e in res.body['myWorklist']) {
      // debugPrint('e | $e');
      myWorkListCollectionList.add(MyWorkListCollection(
          myWorkListID: e['myWorkListID'],
          approvalEmpId: e['approvalEmpId'],
          dateInserted: e['dateInserted'],
          workID: e['workID'],
          screenName: e['screenName'],
          screenID: e['screenID'],
          myWorkCreatedBy: e['myWorkCreatedBy']));
    }
    await isar.writeTxn(() async {
      await isar.myWorkListCollections.putAll(myWorkListCollectionList);
    });
  }
}

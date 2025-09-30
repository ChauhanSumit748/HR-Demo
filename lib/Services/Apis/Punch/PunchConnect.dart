import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:hr_demo/Services/MyIsarCollections/Punch/PunchInOutHistory/PunchInOutHistoryCollection.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../Utils/Utils.dart';
import '../../../main.dart';

class PunchConnect extends GetConnect {
  userPunchInOutApi({required String punchType,
    required double latitude,
    required double longitude}) async {
    try {
      // final Position currentPosition = await Geolocator.getCurrentPosition(
      //   desiredAccuracy: LocationAccuracy.best,
      // );

      debugPrint('userPunchInOutApi setting latitude | $latitude');
      debugPrint('userPunchInOutApi setting longitude | $longitude');

      Response res = await post(
        '${Utils.apiUrl}/userPunchInOut',
        {
          'punchType': punchType,
          // 'latitude': currentPosition.latitude,
          'latitude': latitude,
          // 'longitude': currentPosition.longitude,
          'longitude': longitude,
        },
        headers: await Utils().getHeaders(),
      );

      debugPrint('userPunchInOut | ${res.statusCode}');
      debugPrint('userPunchInOut | ${res.body}');
      if (res.statusCode != 200) {
        throw res.body.toString();
      }
      getUserPunchInOutHistoryApi();
      Utils().showSnackBar(message: res.body['message']);
    } catch (e) {
      debugPrint('Error getting location: $e');
      // Handle the error appropriately
    }
  }

  Future<void> getAllConfigsApi() async {
    try {
      Response res = await post(
        '${Utils.apiUrl}/getAllConfigs',
        null, // Set the request body to null since there's no data to send
        headers: await Utils().getHeaders(),
      );

      debugPrint('getAllConfigsApi | ${res.statusCode}');
      debugPrint('getAllConfigsApi | ${res.body}');

      if (res.statusCode == 200) {
        // Handle the successful response here
        // You can parse and use the data from res.body as needed
      } else {
        throw 'Failed to fetch configs'; // Customize the error message as needed
      }
    } catch (e) {
      debugPrint('Error fetching configs: $e');
      // Handle the error appropriately
      rethrow;
    }
  }

  Future<void> getUserPunchInOutHistoryApi() async {
    try {
      final userUID = firebaseAuth.currentUser?.uid;
      if (userUID == null) {
        debugPrint('getUserPunchInOutHistoryApi | User not logged in');
        return;
      }

      final response = await http.post(
        Uri.parse('${Utils.apiUrl}/getUserPunchInOutHistory'),
        headers: {
          'Content-Type': 'application/json',
          ...await Utils().getHeaders(),
        },
        body: jsonEncode({
          'userUID': userUID,
        }),
      );

      debugPrint('getUserPunchInOutHistoryApi | ${response.statusCode}');
      debugPrint('getUserPunchInOutHistoryApi | ${response.body}');

      if (response.statusCode == 200) {
        List<PunchInOutHistoryCollection> punchInOutHistoryList = [];
        for (var history in jsonDecode(response.body)['punchInHistory']) {
          punchInOutHistoryList.add(PunchInOutHistoryCollection(
            punchInOutID: history['punchHistoryID'],
            clientIP: history['clientIP'] ?? "",
            punchTypeInOrOut: 'in',
            punchInOutTime: DateTime.parse(history['punchInTime']).toLocal(),
            latitude: history['latitude'] ?? 0,
            longitude: history['longitude'] ?? 0,
          ));
        }
        for (var history in jsonDecode(response.body)['punchOutHistory']) {
          punchInOutHistoryList.add(PunchInOutHistoryCollection(
            punchInOutID: history['punchHistoryID'],
            clientIP: history['clientIP'] ?? '',
            punchTypeInOrOut: 'out',
            punchInOutTime: DateTime.parse(history['punchOutTime']).toLocal(),
            latitude: history['latitude'] ?? 0,
            longitude: history['longitude'] ?? 0,
          ));
        }
        await isar.writeTxn(() async {
          await isar.punchInOutHistoryCollections.putAll(punchInOutHistoryList);
        });
        return;
      }
      throw response.body.toString();
    } catch (e) {
      debugPrint('getUserPunchInOutHistoryApi | catch | $e');
    }
  }
}

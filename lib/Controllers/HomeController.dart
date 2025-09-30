import 'dart:io';
import 'dart:math';
import 'dart:convert';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'package:hr_demo/Services/Apis/Auth/AuthConnect.dart';
import 'package:hr_demo/Services/Apis/Punch/PunchConnect.dart';
import 'package:hr_demo/Services/MyIsarCollections/Punch/PunchInOutHistory/PunchInOutHistoryCollection.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:isar/isar.dart';
import 'package:location/location.dart';
import 'package:path_provider/path_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

import '../Utils/Utils.dart';
import '../main.dart';

class HomeController extends GetxController {
  bool isLoading = false;

  // PunchCollection? punch;
  // double? currentLatitude;
  // double? currentLongitude;

  // DateTime? punchInTime;
  // DateTime? punchOutTime;
  String workingHoursStatus = '';
  DateTime? selectedDate;
  List<PunchInOutHistoryCollection> punchesHistory = [];
  Location location = Location();

  // Add this field to store the last punch-in data
  DateTime? lastPunchInTime;

  String? selectedLogType;

  bool isMyRequestsSelected = true; // Add this line to track selected tab

  void setSelectedLogType(String? value) {
    selectedLogType = value;
    update();
  }

  void clearFilters() {
    selectedLogType = null;
    update();
  }

  void applyFilters() {
    update();
  }

  void toggleRequestTab(bool isMyRequests) {
    isMyRequestsSelected = isMyRequests;
    update();
  }

  Future<File> addWatermark(File imageFile, String watermarkText) async {
    final img.Image? image = img.decodeImage(imageFile.readAsBytesSync());
    if (image == null) return imageFile;

    final img.Image watermark = img.drawString(
      image,
      watermarkText,
      font: img.arial24,
      x: 10,
      y: 10,
      // color: img.getColor(255, 255, 0, 0),
    );

    final Directory directory = await getApplicationDocumentsDirectory();
    final String watermarkPath = '${directory.path}/watermarked_image.jpg';
    final File watermarkedImageFile = File(watermarkPath)
      ..writeAsBytesSync(img.encodeJpg(watermark));

    return watermarkedImageFile;
  }

  Future<void> captureSelfieWithLocation() async {
    try {
      isLoading = true;
      update();

      final XFile? imageFile = await ImagePicker().pickImage(
        source: ImageSource.camera,
      );

      if (imageFile == null) {
        isLoading = false;
        update();
        debugPrint('User canceled taking a picture');
        return;
      }

      if (await location.hasPermission() == PermissionStatus.denied) {
        if (await location.requestPermission() != PermissionStatus.granted) {
          Utils().showSnackBar(
              message: 'Approve location permission to go forward!');
          isLoading = false;
          update();
          return;
        }
      }

      Position currentPosition = await Geolocator.getCurrentPosition();
      debugPrint(
          'Latitude: ${currentPosition.latitude}, Longitude: ${currentPosition.longitude}');

      final Directory directory = await getApplicationDocumentsDirectory();
      final String customPath = '${directory.path}/my_images';

      final Directory imageDirectory = Directory(customPath);
      if (!imageDirectory.existsSync()) {
        imageDirectory.createSync(recursive: true);
      }

      final String fileName =
          'image_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String imagePath = '$customPath/$fileName';

      File(imageFile.path).copySync(imagePath);

      final String watermarkText =
          'Lat: ${currentPosition.latitude}, Long: ${currentPosition.longitude}';
      final File watermarkedImage =
          await addWatermark(File(imagePath), watermarkText);

      // Compress the image using flutter_image_compress (optional but recommended)
      final compressedImageBytes = await FlutterImageCompress.compressWithList(
        watermarkedImage.readAsBytesSync(),
        quality: 85, // Adjust image quality as needed
      );

      watermarkedImage.writeAsBytesSync(compressedImageBytes);

      debugPrint('Image saved to: $imagePath');

      // Create a reference with custom metadata
      final Reference storageReference =
          storage.ref().child('images').child(fileName);

      final SettableMetadata metadata = SettableMetadata(
        customMetadata: {
          'latitude': currentPosition.latitude.toString(),
          'longitude': currentPosition.longitude.toString(),
        },
      );

      // Upload the image with custom metadata
      await storageReference.putFile(watermarkedImage, metadata);

      final String imageUrl = await storageReference.getDownloadURL();
      debugPrint('Image uploaded to Firebase Storage: $imageUrl');

      isLoading = false;
      update();

      // Show success dialog with better UI
      Get.dialog(
        AlertDialog(
          title: const Text('Success'),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 50),
              SizedBox(height: 10),
              Text('Face attendance captured successfully!'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Get.back();
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } catch (e) {
      isLoading = false;
      update();
      debugPrint('captureSelfieWithLocation | catch | $e');
    }
  }

  Future<void> getAllConfigsApi() async {
    try {
      isLoading = true;
      update();

      final String apiUrl =
          '${Utils.apiUrl}/getAllConfigs'; // Define the API URL
      debugPrint('Calling API: $apiUrl'); // Log the API URL

      await PunchConnect().getAllConfigsApi();

      isLoading = false;
      update();
    } catch (e) {
      isLoading = false;
      update();
      debugPrint('getAllConfigsApi | catch | $e');
    }
  }

  // Update the method to get last punch-in from Firebase
  Future<DateTime?> getLastPunchInFromFirebase() async {
    try {
      final response = await http.post(
        Uri.parse('${Utils.apiUrl}/getUserPunchInOutHistory'),
        headers: {
          'Content-Type': 'application/json',
          ...await Utils().getHeaders(),
        },
        body: jsonEncode({
          'userUID': firebaseAuth.currentUser?.uid,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['punchInHistory'] != null &&
            data['punchInHistory'].isNotEmpty) {
          // Sort punch-in times to get the most recent one
          List punchInHistory = data['punchInHistory'];
          punchInHistory.sort((a, b) {
            DateTime timeA = DateTime.parse(a['punchInTime']);
            DateTime timeB = DateTime.parse(b['punchInTime']);
            return timeB.compareTo(timeA); // Sort in descending order
          });

          // Get the most recent punch-in time
          String lastPunchInTimeStr = punchInHistory.first['punchInTime'];
          return DateTime.parse(lastPunchInTimeStr).toLocal();
        }
      }
      return null;
    } catch (e) {
      debugPrint('Error getting last punch-in: $e');
      return null;
    }
  }

  // Add this method for initial loading
  Future<void> loadPunchHistory() async {
    try {
      isLoading = true;
      update();

      // Get punch history first
      await PunchConnect().getUserPunchInOutHistoryApi();

      // Then get the last punch-in time
      lastPunchInTime = await getLastPunchInFromFirebase();

      // Get the updated punch history from Isar
      punchesHistory =
          await isar.punchInOutHistoryCollections.where().findAll();
    } catch (e) {
      debugPrint('Error loading punch history: $e');
      Utils().showSnackBar(message: 'Failed to load punch history');
    } finally {
      isLoading = false;
      update();
    }
  }

  // Update the refresh method to reuse loadPunchHistory
  Future<void> refreshPunchData() async {
    return loadPunchHistory();
  }

  @override
  Future<void> onInit() async {
    super.onInit();
    isLoading = true;
    update();

    try {
      // Get user data
      await AuthConnect().getAllUsersApi(shouldShowSnackBar: false);

      // Load punch history
      await loadPunchHistory();
    } catch (e) {
      print("Error in onInit: $e");
    } finally {
      isLoading = false;
      selectedDate = DateTime.now();
      update();
    }
  }

  Duration countTotalDurationPerDay(DateTime date) {
    List<PunchInOutHistoryCollection> currentList = punchesHistory
        .where((element) =>
            element.punchInOutTime.toLocal().day == date.toLocal().day &&
            element.punchInOutTime.toLocal().month == date.toLocal().month &&
            element.punchInOutTime.toLocal().year == date.toLocal().year)
        .toList();
    List<PunchInOutHistoryCollection> currentInList = currentList
        .where((element) => element.punchTypeInOrOut == 'in')
        .toList();
    List<PunchInOutHistoryCollection> currentOutList = currentList
        .where((element) => element.punchTypeInOrOut == 'out')
        .toList();
    final durationList = List.generate(
        min(currentInList.length, currentOutList.length),
        (index) => currentOutList[index]
            .punchInOutTime
            .toLocal()
            .difference(currentInList[index].punchInOutTime.toLocal()));
    if (durationList.isEmpty) {
      return const Duration(hours: 0, days: 0, minutes: 0);
    }
    return durationList.reduce((a, b) => a + b);
  }

  // Function to show working hours and status when a date is selected
  Future<void> showWorkingHoursAndStatus(
      DateTime date, BuildContext context) async {
    selectedDate = date;
    update();
    try {
      final workingHours = countTotalDurationPerDay(date).inHours;
      if (workingHours >= 8) {
        workingHoursStatus = 'Present';
      } else if (workingHours > 0 && workingHours < 8) {
        workingHoursStatus = 'Half Day';
      } else {
        workingHoursStatus = 'Absent';
      }
    } catch (e) {
      Utils().showSnackBar(message: e.toString());
    }

    // if (punches.isNotEmpty) {
    // final punchInTime = punch!.punchInTime?.toLocal();
    // final punchOutTime = punch!.punchOutTime?.toLocal();
    //
    // if (punchInTime != null && punchOutTime != null) {
    //   final duration = punchOutTime.difference(punchInTime);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Working Hours on ${DateFormat.yMMMMd().format(date)}'),
          content: Text('Working Hours: $workingHoursStatus'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  // Update punchInButtonClickHandler
  Future<void> punchInButtonClickHandler() async {
    try {
      isLoading = true;
      update();

      if (await location.hasPermission() == PermissionStatus.denied) {
        if (await location.requestPermission() != PermissionStatus.granted) {
          Utils().showSnackBar(
              message: 'Approve location permission to go forward and punch!');
          isLoading = false;
          return;
        }
      }

      Position currentPosition = await Geolocator.getCurrentPosition();

      await PunchConnect().userPunchInOutApi(
        punchType: 'in',
        latitude: currentPosition.latitude,
        longitude: currentPosition.longitude,
      );

      // Refresh all punch data
      await refreshPunchData();

      isLoading = false;
      update();
    } catch (e) {
      isLoading = false;
      update();
      debugPrint('punchInButtonClickHandler | catch | $e');
    }
  }

  // Similarly update punchOutButtonClickHandler
  Future<void> punchOutButtonClickHandler() async {
    try {
      isLoading = true;
      update();

      if (await location.hasPermission() == PermissionStatus.denied) {
        if (await location.requestPermission() != PermissionStatus.granted) {
          Utils().showSnackBar(
              message: 'Approve location permission to go forward and punch!');
          isLoading = false;
          return;
        }
      }

      Position currentPosition = await Geolocator.getCurrentPosition();

      await PunchConnect().userPunchInOutApi(
        punchType: 'out',
        latitude: currentPosition.latitude,
        longitude: currentPosition.longitude,
      );

      // Refresh all punch data
      await refreshPunchData();

      isLoading = false;
      update();
    } catch (e) {
      isLoading = false;
      update();
      debugPrint('punchOutButtonClickHandler | catch | $e');
    }
  }

  // Future<void> calculateAndSaveWorkingHours(DateTime punchTime) async {
  //   // try {
  //   //   final punchInTime = punch!.punchInTime?.toLocal();
  //   //   final punchOutTime = punch!.punchOutTime?.toLocal();
  //   //
  //   //   if (punchInTime != null && punchOutTime != null) {
  //   //     final duration = punchOutTime.difference(punchInTime);
  //   //     final workingHours = duration.inHours;
  //   //
  //   //     // Update the workingHours field in the existing PunchCollection
  //   //     final updatedPunch = punch!.workingHours = workingHours;
  //   //     await isar.writeTxn((isar) {
  //   //       isar.punchCollections.put(updatedPunch);
  //   //     } as Future Function());
  //   //   }
  //   // } catch (e) {
  //   //   debugPrint('calculateAndSaveWorkingHours | catch | $e');
  //   // }
  // }
}

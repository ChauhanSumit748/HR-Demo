import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:hr_demo/Screens/HomeScreen.dart';
import 'package:hr_demo/Services/Apis/Attendance/AttendanceConnect.dart';
import 'package:hr_demo/Utils/Utils.dart';
import 'package:hr_demo/main.dart';
import 'package:isar/isar.dart';
import '../../Services/MyIsarCollections/User/UserCollection.dart';

class ApplyAttendanceRegulariseController extends GetxController {
  bool isLoading = false;
  List<String> attendanceRegulariseTypes = [
    'Work From Home',
    'On Duty'
  ];
  List<UserCollection> managerList = [];
  late UserCollection selectedManager, currentUser;
  String? selectedAttendanceRegularise;
  final DateTime dateForAttendanceRegularise;
  DateTime? selectedInDate, selectedOutDate;
  final TextEditingController inTimeController = TextEditingController(),
      outTimeController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  bool isHalfDay = false;
  bool includeHolidays = false;
  String? selectedShift;
  final TextEditingController explanationController = TextEditingController();
  final List<String> shiftTypes = ['Morning', 'Evening', 'Night', 'General'];
  DateTime? halfDayDate;

  ApplyAttendanceRegulariseController(
      {required this.dateForAttendanceRegularise});

  submitAttendanceRegulariseBtnHandler() async {
    if (!formKey.currentState!.validate()) {
      Utils().showSnackBar(message: 'All data needs to be filled!');
      return;
    }
    if (selectedAttendanceRegularise == null) {
      Utils().showSnackBar(message: 'Please select a reason');
      return;
    }
    try {
      isLoading = true;
      update();
      await AttendanceConnect().applyAttendanceRegulariseApi(
        applyAttendanceRegulariseData: {
          'managerID': selectedManager.userUID,
          'selectedAttendanceRegularise': selectedAttendanceRegularise,
          'selectedInDate': selectedInDate.toString(),
          'selectedOutDate': selectedOutDate.toString(),
          'inTimeAttendance': inTimeController.text,
          'outTimeAttendance': outTimeController.text,
          'appliedBy': firebaseAuth.currentUser!.uid,
          'isHalfDay': isHalfDay.toString(),
          'halfDayDate': halfDayDate?.toString() ?? '',
          'includeHolidays': includeHolidays.toString(),
          'shift': selectedShift ?? '',
          'explanation': explanationController.text,
        },
      );
      isLoading = false;
      update();
      
      // Show success message and navigate to home screen
      Utils().showSnackBar(message: 'Attendance regularization submitted successfully');
      Navigator.push(
        navigatorKey.currentContext!,
        MaterialPageRoute(
          builder: (context) => const HomeScreen(),
        ),
      );
    } catch (e) {
      isLoading = false;
      update();
      Utils().showSnackBar(message: 'Failed to submit attendance regularization');
    }
  }

  selectInDate() async {
    selectedInDate = await showDatePicker(
        context: navigatorKey.currentContext!,
        initialDate: DateTime.now(),
        firstDate: DateTime(2022),
        lastDate: DateTime.now());
    update();
  }

  selectOutDate() async {
    selectedOutDate = await showDatePicker(
        context: navigatorKey.currentContext!,
        initialDate: DateTime.now(),
        firstDate: DateTime(2022),
        lastDate: DateTime(2101));
    update();
  }

  changeSelectedAttendanceRegularise(String? newValue) {
    selectedAttendanceRegularise = newValue;
    update();
  }

  changeSelectedManager({required UserCollection newSelectedManager}) async {
    selectedManager = newSelectedManager;
    update();
  }

  setHalfDay(bool value) async {
    isHalfDay = value;
    if (value) {
      halfDayDate = await showDatePicker(
        context: navigatorKey.currentContext!,
        initialDate: DateTime.now(),
        firstDate: DateTime(2022),
        lastDate: DateTime.now(),
      );
    } else {
      halfDayDate = null;
    }
    update();
  }

  setIncludeHolidays(bool value) {
    includeHolidays = value;
    update();
  }

  setSelectedShift(String? value) {
    selectedShift = value;
    update();
  }

  @override
  Future<void> onInit() async {
    managerList = await isar.userCollections
        .filter()
        .userUIDIsNotEmpty()
        .userIsManagerEqualTo(true)
        .not()
        .userUIDEqualTo(firebaseAuth.currentUser!.uid)
        .findAll();
    debugPrint('managerList | $managerList');
    selectedManager = managerList[0];
    currentUser = (await isar.userCollections
        .filter()
        .userUIDEqualTo(firebaseAuth.currentUser!.uid)
        .build()
        .findFirst())!;
    super.onInit();
  }

  @override
  void dispose() {
    inTimeController.dispose();
    outTimeController.dispose();
    explanationController.dispose();
    super.dispose();
  }
}

class TimeInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final newText = newValue.text;
    if (newText.isEmpty) {
      return newValue;
    }

    final buffer = StringBuffer();
    final parts = newText.split(':');
    for (int i = 0; i < parts.length; i++) {
      if (i > 1) break;
      buffer.write(parts[i]);
      if (i == 0 && parts[i].length == 2) {
        buffer.write(':');
      }
    }

    final newTextValue = TextEditingValue(
      text: buffer.toString(),
      selection: TextSelection.collapsed(offset: buffer.length),
    );

    return newTextValue;
  }
}
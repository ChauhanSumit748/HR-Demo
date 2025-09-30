import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hr_demo/Services/Apis/Leave/LeaveConnect.dart';
import 'package:hr_demo/Services/MyIsarCollections/Leave/LeaveCollection.dart';
import 'package:hr_demo/Services/MyIsarCollections/User/UserCollection.dart';
import 'package:hr_demo/main.dart';
import 'package:isar/isar.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

import '../../Utils/Utils.dart';

class ApplyLeaveController extends GetxController {
  static final formKey = GlobalKey<FormState>();
  final myWorkLocationController = TextEditingController();
  final myNoOfDaysController = TextEditingController();
  final myReasonController = TextEditingController();
  List<String> leaveTypesList = ['PL', 'Sick'];
  String selectedLeaveType = 'PL';
  List<UserCollection> managerList = [];
  UserCollection? selectedManager;
  late UserCollection currentUser;
  DateTime selectedFromDate = DateTime.now();
  DateTime selectedToDate = DateTime.now();
  bool isLoading = false;
  bool isHalfDay = false;
  List<File> attachments = [];

  @override
  void onInit() {
    super.onInit();
    _initializeData();
  }

  Future<void> _initializeData() async {
    try {
      isLoading = true;
      update();
      
      myNoOfDaysController.text = '1';
      if (kDebugMode) {
        myWorkLocationController.text = 'WFH';
        myReasonController.text = 'Feeling not well!';
      }

      managerList = await isar.userCollections
          .filter()
          .userUIDIsNotEmpty()
          .userIsManagerEqualTo(true)
          .not()
          .userUIDEqualTo(firebaseAuth.currentUser!.uid)
          .findAll();

      if (managerList.isNotEmpty) {
        selectedManager = managerList[0];
      }

      currentUser = (await isar.userCollections
          .filter()
          .userEmailEqualTo(firebaseAuth.currentUser!.email.toString())
          .build()
          .findFirst())!;

    } catch (e) {
      debugPrint('Error initializing data: $e');
    } finally {
      isLoading = false;
      update();
    }
  }

  saveLeaveData() {
    // if (formKey.currentState!.validate()) {
    //   var leaveEntry = {
    //     'myLeaveWorkLocation': myWorkLocationController.text.trim(),
    //     'myLeaveManagerUID':selectedManager.userUID,
    //     'myLeaveType': selectedLeaveType.trim(),
    //     'myLeaveFromDate': selectedFromDate.toString().trim(),
    //     'myLeaveToDate': selectedToDate.toString().trim(),
    //     'myLeaveNoOfDays': myNoOfDaysController.text.trim(),
    //     'myLeaveReason': myReasonController.text.trim(),
    //   };
    //   debugPrint('leaveEntry | $leaveEntry');
    //   Utils().showSnackBar(message: 'Save button pressed!');
    // }
  }

  void submitLeaveData() async {
    if (!formKey.currentState!.validate()) {
      Utils().showSnackBar(message: 'Not having valid data!');
      return;
    }
    if (selectedManager == null) {
      Utils().showSnackBar(message: 'Please select a manager!');
      return;
    }
    try {
      isLoading = true;
      update();
      await LeaveConnect().applyLeaveApi(leaveEntry: {
        'myLeaveWorkLocation': myWorkLocationController.text.trim(),
        'myLeaveManagerUID': selectedManager!.userUID,
        'myLeaveType': selectedLeaveType.trim(),
        'myLeaveFromDate': selectedFromDate.toString().trim(),
        'myLeaveToDate': selectedToDate.toString().trim(),
        'myLeaveNoOfDays': myNoOfDaysController.text.trim(),
        'myLeaveReason': myReasonController.text.trim(),
        'myLeaveStatus': LeaveStatus().applied
      });
      isLoading = false;
      update();
    } catch (e) {
      isLoading = false;
      update();
      debugPrint('catch submit leave | $e');
    }
  }


  closeLeaveScreen() {
    Utils().showSnackBar(message: 'close button is clicked!');
  }

  changeSelectedLeaveType({required String newSelectedLeaveType}) {
    selectedLeaveType = newSelectedLeaveType;
    update();
  }

  changeSelectedManager({required UserCollection? newSelectedManager}) {
    selectedManager = newSelectedManager;
    update();
  }

  Future<void> selectFromDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: selectedFromDate,
        firstDate: DateTime.now(),
        lastDate: DateTime(2101));
    if (picked != null && picked != selectedFromDate) {
      selectedFromDate = picked;
      myNoOfDaysController.text =
          (selectedToDate.difference(selectedFromDate).inDays + 1).toString();
      update();
    }
  }

  Future<void> selectToDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: selectedToDate,
        firstDate: DateTime.now(),
        lastDate: DateTime(2101));
    if (picked != null && picked != selectedToDate) {
      selectedToDate = picked;
      myNoOfDaysController.text =
          (selectedToDate.difference(selectedFromDate).inDays + 1).toString();
      update();
    }
  }

  void setHalfDay(bool value) {
    isHalfDay = value;
    if (isHalfDay) {
      myNoOfDaysController.text = '0.5';
    } else {
      myNoOfDaysController.text = 
          (selectedToDate.difference(selectedFromDate).inDays + 1).toString();
    }
    update();
  }

  Future<void> addAttachment() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: false,
      );
      
      if (result != null && result.files.isNotEmpty) {
        final file = File(result.files.first.path!);
        attachments.add(file);
        update();
      }
    } catch (e) {
      debugPrint('Error picking file: $e');
      Utils().showSnackBar(message: 'Error selecting file');
    }
  }

  void removeAttachment(int index) {
    attachments.removeAt(index);
    update();
  }

  @override
  void dispose() {
    myWorkLocationController.dispose();
    myNoOfDaysController.dispose();
    myReasonController.dispose();
    super.dispose();
  }
}
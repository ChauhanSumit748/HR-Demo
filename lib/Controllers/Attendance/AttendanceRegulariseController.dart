import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:hr_demo/main.dart';
import 'package:month_year_picker/month_year_picker.dart';

class AttendanceRegulariseController extends GetxController {
  bool isLoading = false;
  DateTime? selectMonthForAttendance = DateTime.now();
  List<String> status = [
    'Pending to submit',
    'Submitted',
    'Approved',
    'Rejected',
    'Finalized'
  ];
  String selectedStatus = 'Pending to submit';
  final List<DateTime> dates = [];
  ScrollController scrollController = ScrollController();
  DateTime? focusedDay;

  @override
  void onInit() {
    super.onInit();
    getDatesForCurrentMonth();
    focusedDay = DateTime.now();
  }

  void updateFocusedDay(DateTime newFocusedDay) {
    focusedDay = newFocusedDay;
    update();
  }

  changeSelectedStatus({required String updatedStatus}) {
    selectedStatus = updatedStatus;
    update();
  }

  searchAttendanceForMonth() {}

  selectMonth() async {
    selectMonthForAttendance = await showMonthYearPicker(
      context: navigatorKey.currentContext!,
      initialDate: DateTime.now(),
      firstDate: DateTime(2019),
      lastDate: DateTime.now(),
    );
    getDatesForCurrentMonth();
    update();
  }

  List<DateTime>? getDatesForCurrentMonth() {
    if (selectMonthForAttendance != null) {
      final firstDayOfMonth = DateTime(
          selectMonthForAttendance!.year, selectMonthForAttendance!.month, 1);
      var lastDayOfMonth = DateTime(selectMonthForAttendance!.year,
          selectMonthForAttendance!.month + 1, 0);

      lastDayOfMonth = DateTime.now().subtract(const Duration(days: 1));

      dates.clear();
      for (var day = lastDayOfMonth;
          day.isAfter(firstDayOfMonth) ||
              day.isAtSameMomentAs(firstDayOfMonth);
          day = day.subtract(const Duration(days: 1))) {
        dates.add(day);
      }
    }
    return null;
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }
}

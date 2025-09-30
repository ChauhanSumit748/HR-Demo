import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hr_demo/Controllers/Attendance/ApplyAttendanceRegulariseController.dart';
import 'package:hr_demo/Utils/MyWidgets/MyWidgets.dart';
import 'package:hr_demo/Utils/MyWidgets/ShowLoadingScreen.dart';
import 'package:intl/intl.dart';
import 'package:sizer/sizer.dart';

import '../../Services/MyIsarCollections/User/UserCollection.dart';

class ApplyAttendanceRegulariseScreen extends StatelessWidget {
  final DateTime dateForAttendanceRegularise;

  const ApplyAttendanceRegulariseScreen({
    Key? key,
    required this.dateForAttendanceRegularise,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Color(0xFF4facfe),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Attendance Request',
          style: GoogleFonts.workSans(
            fontSize: 16.sp,
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: GetBuilder<ApplyAttendanceRegulariseController>(
        init: ApplyAttendanceRegulariseController(
          dateForAttendanceRegularise: dateForAttendanceRegularise,
        ),
        builder: (controller) => controller.isLoading
            ? const ShowLoadingScreen()
            : SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(4.w),
            child: Form(
              key: controller.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDateSection(controller),
                  SizedBox(height: 2.h),
                  _buildCheckboxes(controller),
                  SizedBox(height: 2.h),
                  _buildShiftSection(controller),
                  SizedBox(height: 2.h),
                  _buildReasonSection(controller),
                  SizedBox(height: 2.h),
                  _buildExplanationSection(controller),
                  SizedBox(height: 3.h),
                  _buildSubmitButton(controller),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDateSection(ApplyAttendanceRegulariseController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDateField(
          'From Date',
          controller.selectedInDate ?? dateForAttendanceRegularise,
          controller.selectInDate,
          true,
        ),
        SizedBox(height: 2.h),
        _buildDateField(
          'To Date',
          controller.selectedOutDate ?? dateForAttendanceRegularise,
          controller.selectOutDate,
          true,
        ),
      ],
    );
  }

  Widget _buildDateField(
      String label, DateTime date, Function() onTap, bool required) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: GoogleFonts.workSans(fontSize: 12.sp),
            ),
            if (required)
              Text(
                ' *',
                style:
                GoogleFonts.workSans(color: Colors.red, fontSize: 12.sp),
              ),
          ],
        ),
        SizedBox(height: 1.h),
        InkWell(
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('MM/dd/yyyy').format(date),
                  style: GoogleFonts.workSans(fontSize: 12.sp),
                ),
                Icon(Icons.calendar_today, size: 16.sp),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCheckboxes(ApplyAttendanceRegulariseController controller) {
    return Column(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCheckboxTile(
              'Half Day',
              controller.isHalfDay,
                  (value) => controller.setHalfDay(value ?? false),
            ),
            if (controller.isHalfDay && controller.halfDayDate != null)
              Padding(
                padding: EdgeInsets.only(left: 8.w),
                child: Text(
                  'Half Day Date: ${DateFormat('MM/dd/yyyy').format(controller.halfDayDate!)}',
                  style: GoogleFonts.workSans(
                      fontSize: 11.sp, color: Colors.grey[600]),
                ),
              ),
          ],
        ),
        _buildCheckboxTile(
          'Include Holidays',
          controller.includeHolidays,
              (value) => controller.setIncludeHolidays(value ?? false),
        ),
      ],
    );
  }

  Widget _buildCheckboxTile(String title, bool value, Function(bool?) onChanged) {
    return Row(
      children: [
        Checkbox(
          value: value,
          onChanged: onChanged,
          activeColor: Color(0xFF4facfe),
          side: BorderSide(color: Colors.grey[400]!),
        ),
        Text(title, style: GoogleFonts.workSans(fontSize: 12.sp)),
      ],
    );
  }

  Widget _buildShiftSection(ApplyAttendanceRegulariseController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Shift', style: GoogleFonts.workSans(fontSize: 12.sp)),
        SizedBox(height: 1.h),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 5,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: DropdownButtonFormField<String>(
            value: controller.selectedShift,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 4.w),
            ),
            hint: Text('Select Shift Type'),
            items: controller.shiftTypes.map((String shift) {
              return DropdownMenuItem(
                value: shift,
                child: Text(shift),
              );
            }).toList(),
            onChanged: (value) => controller.setSelectedShift(value),
          ),
        ),
      ],
    );
  }

  Widget _buildReasonSection(ApplyAttendanceRegulariseController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Reason', style: GoogleFonts.workSans(fontSize: 12.sp)),
            Text(' *',
                style: GoogleFonts.workSans(color: Colors.red, fontSize: 12.sp)),
          ],
        ),
        SizedBox(height: 1.h),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 5,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: DropdownButtonFormField<String>(
            value: controller.selectedAttendanceRegularise,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 4.w),
            ),
            hint: Text('Select Reason'),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please select a reason';
              }
              return null;
            },
            items: controller.attendanceRegulariseTypes.map((String reason) {
              return DropdownMenuItem(
                value: reason,
                child: Text(reason),
              );
            }).toList(),
            onChanged: controller.changeSelectedAttendanceRegularise,
          ),
        ),
      ],
    );
  }

  Widget _buildExplanationSection(ApplyAttendanceRegulariseController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Explanation', style: GoogleFonts.workSans(fontSize: 12.sp)),
        SizedBox(height: 1.h),
        TextFormField(
          controller: controller.explanationController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Enter Explanation',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(ApplyAttendanceRegulariseController controller) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: controller.submitAttendanceRegulariseBtnHandler,
        style: ElevatedButton.styleFrom(
          backgroundColor: Color(0xFF4facfe),
          padding: EdgeInsets.symmetric(vertical: 2.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Text(
          'Save',
          style: GoogleFonts.workSans(
            fontSize: 14.sp,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
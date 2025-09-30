import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hr_demo/Controllers/Leave/ApplyLeaveController.dart';
import 'package:hr_demo/Utils/MyWidgets/ShowLoadingScreen.dart';
import 'package:hr_demo/main.dart';
import 'package:intl/intl.dart';
import 'package:sizer/sizer.dart';
import 'dart:io';
import 'package:google_fonts/google_fonts.dart';

import '../../Services/MyIsarCollections/User/UserCollection.dart';

class ApplyLeaveScreen extends StatelessWidget {
  const ApplyLeaveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = const Color(0xFF4facfe);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: GetBuilder<ApplyLeaveController>(
          init: ApplyLeaveController(),
          builder: (controller) {
            if (controller.isLoading) {
              return const ShowLoadingScreen();
            }

            return Form(
              key: ApplyLeaveController.formKey,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildHeader(context, primaryColor),
                    _buildFormContent(context, controller, primaryColor),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Color primaryColor) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.5.h),
      decoration: BoxDecoration(
        color: primaryColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => Get.back(),
          ),
          SizedBox(width: 2.w),
          Text(
            'Leave Application',
            style: GoogleFonts.workSans(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormContent(BuildContext context, ApplyLeaveController controller, Color primaryColor) {
    return Padding(
      padding: EdgeInsets.all(5.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLeaveTypeDropdown(controller, primaryColor),
          SizedBox(height: 4.h),

          Text(
            'Dates & Reason',
            style: GoogleFonts.workSans(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 2.h),
          _buildDateField(
            label: 'From Date',
            isRequired: true,
            value: DateFormat('MM/dd/yyyy').format(controller.selectedFromDate),
            onTap: () => controller.selectFromDate(context),
            primaryColor: primaryColor,
          ),
          SizedBox(height: 2.h),
          _buildDateField(
            label: 'To Date',
            isRequired: true,
            value: DateFormat('MM/dd/yyyy').format(controller.selectedToDate),
            onTap: () => controller.selectToDate(context),
            primaryColor: primaryColor,
          ),
          SizedBox(height: 1.h),
          _buildHalfDayCheckbox(controller, primaryColor),
          SizedBox(height: 2.h),
          _buildReasonField(controller),
          SizedBox(height: 4.h),

          Text(
            'Approval',
            style: GoogleFonts.workSans(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 2.h),
          _buildApproverDropdown(controller, primaryColor),
          SizedBox(height: 4.h),

          Text(
            'Attachments',
            style: GoogleFonts.workSans(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 2.h),
          _buildAttachmentSection(controller, primaryColor),
          SizedBox(height: 4.h),

          _buildSaveButton(controller, primaryColor),
        ],
      ),
    );
  }

  Widget _buildDateField({
    required String label,
    required bool isRequired,
    required String value,
    required VoidCallback onTap,
    required Color primaryColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(label, isRequired),
        InkWell(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  value,
                  style: GoogleFonts.workSans(fontSize: 12.sp, color: Colors.black87),
                ),
                Icon(Icons.calendar_today, size: 18.sp, color: primaryColor),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, bool isRequired) {
    return Padding(
      padding: EdgeInsets.only(bottom: 0.5.h),
      child: Row(
        children: [
          Text(
            title,
            style: GoogleFonts.workSans(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
          if (isRequired)
            Text(
              ' *',
              style: GoogleFonts.workSans(
                color: Colors.red,
                fontSize: 12.sp,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHalfDayCheckbox(ApplyLeaveController controller, Color primaryColor) {
    return Row(
      children: [
        SizedBox(
          width: 24,
          height: 24,
          child: Checkbox(
            value: controller.isHalfDay,
            onChanged: (value) => controller.setHalfDay(value ?? false),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            activeColor: primaryColor,
          ),
        ),
        SizedBox(width: 2.w),
        Text(
          'Half Day',
          style: GoogleFonts.workSans(
            fontSize: 12.sp,
            color: Colors.grey[700],
          ),
        ),
      ],
    );
  }

  Widget _buildReasonField(ApplyLeaveController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Reason', false),
        TextFormField(
          controller: controller.myReasonController,
          style: GoogleFonts.workSans(fontSize: 12.sp),
          decoration: InputDecoration(
            hintText: 'Enter Reason',
            hintStyle: GoogleFonts.workSans(),
            filled: true,
            fillColor: Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Color(0xFF4facfe), width: 2.0),
            ),
          ),
          maxLines: 3,
        ),
      ],
    );
  }

  Widget _buildSaveButton(ApplyLeaveController controller, Color primaryColor) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: controller.saveLeaveData,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          padding: EdgeInsets.symmetric(vertical: 1.5.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Text(
          'Save',
          style: GoogleFonts.workSans(
            fontSize: 14.sp,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildLeaveTypeDropdown(ApplyLeaveController controller, Color primaryColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Leave Type', true),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: DropdownButtonFormField<String>(
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 4.w),
            ),
            value: controller.selectedLeaveType,
            icon: Icon(Icons.arrow_drop_down, color: primaryColor),
            style: GoogleFonts.workSans(
              color: Colors.black87,
              fontSize: 12.sp,
            ),
            onChanged: (String? newSelectedLeaveType) =>
                controller.changeSelectedLeaveType(
                  newSelectedLeaveType: newSelectedLeaveType.toString(),
                ),
            items: controller.leaveTypesList.map<DropdownMenuItem<String>>((
                String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value, style: GoogleFonts.workSans()),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildApproverDropdown(ApplyLeaveController controller, Color primaryColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Leave Approver', true),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: DropdownButtonFormField<UserCollection>(
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 4.w),
            ),
            value: controller.selectedManager,
            icon: Icon(Icons.arrow_drop_down, color: primaryColor),
            style: GoogleFonts.workSans(
              color: Colors.black87,
              fontSize: 12.sp,
            ),
            onChanged: (UserCollection? newSelectedManager) =>
                controller.changeSelectedManager(
                  newSelectedManager: newSelectedManager,
                ),
            items: controller.managerList
                .map<DropdownMenuItem<UserCollection>>((value) {
              return DropdownMenuItem<UserCollection>(
                value: value,
                child: Text(
                  '${value.userFirstName} ${value.userLastName}',
                  style: GoogleFonts.workSans(),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildAttachmentSection(ApplyLeaveController controller, Color primaryColor) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 3.h, horizontal: 4.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.upload_file,
            size: 24.sp,
            color: primaryColor,
          ),
          SizedBox(height: 1.h),
          GestureDetector(
            onTap: controller.addAttachment,
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'Upload ',
                    style: GoogleFonts.workSans(
                      color: Colors.grey[600],
                      fontSize: 12.sp,
                    ),
                  ),
                  TextSpan(
                    text: 'images or documents',
                    style: GoogleFonts.workSans(
                      color: primaryColor,
                      fontSize: 12.sp,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (controller.attachments.isNotEmpty)
            SizedBox(
              height: 2.h,
            ),
          if (controller.attachments.isNotEmpty)
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.attachments.length,
              itemBuilder: (context, index) {
                final file = controller.attachments[index];
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 0.5.h),
                  child: Row(
                    children: [
                      Icon(Icons.insert_drive_file, color: primaryColor),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: Text(
                          file.path.split('/').last,
                          style: GoogleFonts.workSans(fontSize: 12.sp),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: Colors.grey[600]),
                        onPressed: () => controller.removeAttachment(index),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
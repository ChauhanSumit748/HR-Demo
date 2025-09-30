import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hr_demo/Controllers/HomeController.dart';
import 'package:hr_demo/Controllers/Shift/ShiftRequestController.dart';
import 'package:hr_demo/Screens/Profile/ProfileScreen.dart';
import 'package:hr_demo/Services/MyIsarCollections/User/UserCollection.dart';
import 'package:hr_demo/main.dart';
import 'package:intl/intl.dart';
import 'package:isar/isar.dart';
import 'package:sizer/sizer.dart';
import 'package:hr_demo/Controllers/Attendance/AttendanceRegulariseController.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:google_fonts/google_fonts.dart';

class AttendanceRegulariseScreen extends StatelessWidget {
  const AttendanceRegulariseScreen({Key? key}) : super(key: key);

  final Color primaryBlue = const Color(0xFF4facfe);

  @override
  Widget build(BuildContext context) {
    final shiftController = Get.put(ShiftRequestController());

    return GetBuilder<AttendanceRegulariseController>(
      init: AttendanceRegulariseController(),
      builder: (controller) => Scaffold(
        backgroundColor: Colors.grey[50], // Lighter background for better contrast
        appBar: AppBar(
          title: Text(
            'Attendance',
            style: GoogleFonts.workSans(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor: primaryBlue,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined, color: Colors.white),
              onPressed: () {
                // Handle notifications
              },
            ),
            GetBuilder<HomeController>(builder: (homeController) {
              final user = isar.userCollections
                  .filter()
                  .userEmailEqualTo(firebaseAuth.currentUser?.email ?? '')
                  .findFirstSync();

              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                ),
                child: Container(
                  margin: const EdgeInsets.only(right: 16),
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Text(
                      user?.userFirstName?.substring(0, 1).toUpperCase() ?? 'U',
                      style: GoogleFonts.workSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: primaryBlue,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
        body: SingleChildScrollView(
          controller: controller.scrollController,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Calendar Section
              Padding(
                padding: EdgeInsets.all(4.w),
                child: Text(
                  'Attendance Calendar',
                  style: GoogleFonts.workSans(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
              Card(
                margin: EdgeInsets.symmetric(horizontal: 4.w),
                elevation: 4, // Added elevation for a modern card look
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    TableCalendar(
                      firstDay: DateTime.utc(2024, 1, 1),
                      lastDay: DateTime.utc(2025, 12, 31),
                      focusedDay: controller.focusedDay ?? DateTime.now(),
                      currentDay: DateTime.now(),
                      calendarFormat: CalendarFormat.month,
                      headerStyle: HeaderStyle(
                        titleCentered: true,
                        formatButtonVisible: false,
                        leftChevronIcon: Icon(Icons.chevron_left, color: Colors.black, size: 24.sp),
                        rightChevronIcon: Icon(Icons.chevron_right, color: Colors.black, size: 24.sp),
                        titleTextStyle: GoogleFonts.workSans(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      calendarStyle: CalendarStyle(
                        outsideDaysVisible: false,
                        defaultTextStyle: GoogleFonts.workSans(fontSize: 12.sp, color: Colors.black87),
                        weekendTextStyle: GoogleFonts.workSans(fontSize: 12.sp, color: Colors.red),
                        selectedTextStyle: GoogleFonts.workSans(fontSize: 12.sp, color: Colors.white),
                        todayTextStyle: GoogleFonts.workSans(fontSize: 12.sp, color: Colors.white),
                        todayDecoration: BoxDecoration(
                          color: primaryBlue,
                          shape: BoxShape.circle,
                        ),
                        defaultDecoration: const BoxDecoration(
                          shape: BoxShape.circle,
                        ),
                        weekendDecoration: const BoxDecoration(
                          shape: BoxShape.circle,
                        ),
                      ),
                      onDaySelected: (selectedDay, focusedDay) {
                        controller.updateFocusedDay(focusedDay);
                      },
                    ),
                    Padding(
                      padding: EdgeInsets.all(4.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatusIndicator('Present', Colors.green, '0'),
                          _buildStatusIndicator('Half Day', Colors.orange, '0'),
                          _buildStatusIndicator('Absent', Colors.red, '0'),
                          _buildStatusIndicator('On Leave', primaryBlue, '0'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Recent Attendance Requests Section
              Padding(
                padding: EdgeInsets.all(4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recent Attendance Requests',
                      style: GoogleFonts.workSans(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Center(
                      child: Text(
                        controller.dates.isEmpty ? 'You have no requests' : '${controller.dates.length} requests',
                        style: GoogleFonts.workSans(
                          fontSize: 12.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Request Attendance Button
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => controller.selectMonth(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue, // Updated to new color
                      padding: EdgeInsets.symmetric(vertical: 1.5.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12), // Smoother corners
                      ),
                    ),
                    child: Text(
                      'Request Attendance',
                      style: GoogleFonts.workSans(
                        fontSize: 12.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),

              // Upcoming Shifts Section
              GetBuilder<ShiftRequestController>(
                builder: (shiftController) => Padding(
                  padding: EdgeInsets.all(4.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Upcoming Shifts',
                        style: GoogleFonts.workSans(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Center(
                        child: shiftController.isLoading
                            ? const CircularProgressIndicator()
                            : Text(
                          'You have no upcoming shifts',
                          style: GoogleFonts.workSans(
                            fontSize: 12.sp,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Request Shift Button
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => shiftController.requestShift(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue, // Updated to new color
                      padding: EdgeInsets.symmetric(vertical: 1.5.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12), // Smoother corners
                      ),
                    ),
                    child: Text(
                      'Request a Shift',
                      style: GoogleFonts.workSans(
                        fontSize: 12.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),

              // Recent Shift Requests Section
              GetBuilder<ShiftRequestController>(
                builder: (shiftController) => Padding(
                  padding: EdgeInsets.all(4.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Recent Shift Requests',
                        style: GoogleFonts.workSans(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Center(
                        child: shiftController.isLoading
                            ? const CircularProgressIndicator()
                            : Text(
                          'You have no requests',
                          style: GoogleFonts.workSans(
                            fontSize: 12.sp,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIndicator(String label, Color color, String count) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.workSans(
                fontSize: 10.sp,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          count,
          style: GoogleFonts.workSans(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hr_demo/Controllers/Profile/ProfileController.dart';
import 'package:hr_demo/main.dart';
import 'package:sizer/sizer.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../Utils/Utils.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  final Color primaryBlue = const Color(0xFF4facfe);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: primaryBlue,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Profile',
          style: GoogleFonts.workSans(
            fontSize: 16.sp,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: GetBuilder<ProfileController>(
        init: ProfileController(),
        builder: (controller) {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            child: controller.isLoading || bottomNavController.isLoading
                ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(primaryBlue),
              ),
            )
                : _buildProfileContent(context, controller),
          );
        },
      ),
    );
  }

  Widget _buildProfileContent(BuildContext context, ProfileController controller) {
    String initials = _getInitials();
    return Column(
      children: [
        Container(
          color: Colors.white,
          padding: EdgeInsets.all(4.w),
          child: Column(
            children: [
              CircleAvatar(
                radius: 12.w,
                backgroundColor: primaryBlue,
                child: Text(
                  initials,
                  style: GoogleFonts.workSans(
                    fontSize: 20.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                _getFullName().toUpperCase(),
                style: GoogleFonts.workSans(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 2.h),
        _buildMenuOption(
          Icons.person_outline,
          'Employee Details',
          onTap: () => _showEmployeeDetails(context),
        ),
        _buildMenuOption(
          Icons.business_outlined,
          'Company Information',
          onTap: () => _showCompanyInformation(context),
        ),
        _buildMenuOption(
          Icons.contact_phone_outlined,
          'Contact Information',
          onTap: () => _showContactInformation(context),
        ),
        _buildMenuOption(
          Icons.attach_money_outlined,
          'Salary Information',
          onTap: () => _showSalaryInformation(context),
        ),
        const Spacer(),
        Padding(
          padding: EdgeInsets.all(4.w),
          child: TextButton.icon(
            onPressed: () => _showLogoutConfirmation(context),
            icon: const Icon(Icons.logout, color: Colors.red),
            label: Text(
              'Log Out',
              style: GoogleFonts.workSans(
                color: Colors.red,
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
            style: TextButton.styleFrom(
              backgroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: 2.h),
              minimumSize: Size(double.infinity, 5.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Colors.red),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuOption(IconData icon, String title, {required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        color: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        margin: const EdgeInsets.only(bottom: 1),
        child: Row(
          children: [
            Icon(icon, size: 20.sp, color: primaryBlue),
            SizedBox(width: 4.w),
            Text(
              title,
              style: GoogleFonts.workSans(
                fontSize: 14.sp,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Icon(Icons.chevron_right, size: 20.sp, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  void _showEmployeeDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 70.h,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              width: 10.w,
              height: 0.5.h,
              margin: EdgeInsets.symmetric(vertical: 2.h),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            Text(
              'Employee Details',
              style: GoogleFonts.workSans(fontSize: 16.sp, fontWeight: FontWeight.bold),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.all(4.w),
                children: [
                  _buildDetailItem('Full Name', _getFullName()),
                  _buildDetailItem('Employee Number', '-'),
                  _buildDetailItem('Gender', 'Male'),
                  _buildDetailItem('Date of Birth', '15 Aug 1993'),
                  _buildDetailItem('Date of Joining', '5 Jun 2024'),
                  _buildDetailItem('Blood Group', '-'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCompanyInformation(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 70.h,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              width: 10.w,
              height: 0.5.h,
              margin: EdgeInsets.symmetric(vertical: 2.h),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            Text(
              'Company Information',
              style: GoogleFonts.workSans(fontSize: 16.sp, fontWeight: FontWeight.bold),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.all(4.w),
                children: [
                  _buildDetailItem('Company', currentUser.userDepartment ?? ''),
                  _buildDetailItem('Department', '-'),
                  _buildDetailItem('Designation', '-'),
                  _buildDetailItem('Branch', '-'),
                  _buildDetailItem('Grade', '-'),
                  _buildDetailItem('Reports to', '-'),
                  _buildDetailItem('Employment Type', '-'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showContactInformation(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 70.h,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              width: 10.w,
              height: 0.5.h,
              margin: EdgeInsets.symmetric(vertical: 2.h),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            Text(
              'Contact Information',
              style: GoogleFonts.workSans(fontSize: 16.sp, fontWeight: FontWeight.bold),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.all(4.w),
                children: [
                  _buildDetailItem('Mobile', '-'),
                  _buildDetailItem('Personal Email', '-'),
                  _buildDetailItem('Company Email', '-'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSalaryInformation(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 70.h,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              width: 10.w,
              height: 0.5.h,
              margin: EdgeInsets.symmetric(vertical: 2.h),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            Text(
              'Salary Information',
              style: GoogleFonts.workSans(fontSize: 16.sp, fontWeight: FontWeight.bold),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.all(4.w),
                children: [
                  _buildDetailItem('Cost to Company (CTC)', '₹ 0'),
                  _buildDetailItem('Payroll Cost Center', '-'),
                  _buildDetailItem('PAN Number', '-'),
                  _buildDetailItem('Provident Fund Account', '-'),
                  _buildDetailItem('Salary Mode', '-'),
                  _buildDetailItem('Bank Name', '-'),
                  _buildDetailItem('Bank A/C No.', '-'),
                  _buildDetailItem('IFSC Code', '-'),
                  _buildDetailItem('MICR Code', '-'),
                  _buildDetailItem('IBAN', '-'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.workSans(
              fontSize: 14.sp,
              color: Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: GoogleFonts.workSans(
              fontSize: 14.sp,
              fontWeight: value == '-' ? FontWeight.normal : FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showLogoutConfirmation(BuildContext context) async {
    bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Confirm Logout', style: GoogleFonts.workSans(fontSize: 18.sp, fontWeight: FontWeight.bold)),
          content: Text('Are you sure you want to log out?', style: GoogleFonts.workSans(fontSize: 14.sp)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('No', style: GoogleFonts.workSans(fontSize: 14.sp, color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text('Yes', style: GoogleFonts.workSans(fontSize: 14.sp, color: Colors.white)),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(primaryBlue)),
                SizedBox(height: 2.h),
                Text('Logging out...', style: GoogleFonts.workSans(fontSize: 14.sp)),
              ],
            ),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          );
        },
      );

      await Future.delayed(const Duration(seconds: 2));
      Navigator.pop(context);
      Utils().logOutUser();
    }
  }

  String _getInitials() {
    String firstInitial = (currentUser.userFirstName?.isNotEmpty == true) ? currentUser.userFirstName![0] : '';
    String lastInitial = (currentUser.userLastName?.isNotEmpty == true) ? currentUser.userLastName![0] : '';
    return (firstInitial + lastInitial).toUpperCase();
  }

  String _getFullName() {
    String firstName = currentUser.userFirstName ?? '';
    String lastName = currentUser.userLastName ?? '';
    return '$firstName $lastName'.trim();
  }
}

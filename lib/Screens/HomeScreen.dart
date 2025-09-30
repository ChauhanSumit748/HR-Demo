import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hr_demo/Controllers/HomeController.dart';
import 'package:hr_demo/Screens/Attendance/ApplyAttendanceRegulariseScreen.dart';
import 'package:hr_demo/Services/MyIsarCollections/User/UserCollection.dart';
import 'package:intl/intl.dart';
import 'package:isar/isar.dart';
import '../ExpenseClaimScreen.dart';
import '../RequestAdvanceScreen.dart';
import '../main.dart';
import 'package:hr_demo/Screens/Attendance/AttendanceRegulariseScreen.dart';
import 'package:hr_demo/Screens/Leave/ApplyLeaveScreen.dart';
import 'package:hr_demo/Screens/Salaryslip/MySalarySlipScreen.dart';
import 'package:hr_demo/Screens/Profile/ProfileScreen.dart';
import 'package:hr_demo/Screens/Attendance/PunchHistoryScreen.dart';
import 'package:hr_demo/Screens/Shift/ShiftRequestScreen.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  final Color primaryBlue = const Color(0xFF4facfe);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Diy HR',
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
          GetBuilder<HomeController>(builder: (controller) {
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
                      color: primaryBlue,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
      body: SafeArea(
        child: GetBuilder<HomeController>(
          init: HomeController(),
          builder: (controller) => SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildUserGreeting(context, controller),
                  const SizedBox(height: 24),
                  _buildQuickLinks(context),
                  const SizedBox(height: 24),
                  _buildRequestsTabs(context, controller),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUserGreeting(BuildContext context, HomeController controller) {
    final user = isar.userCollections
        .filter()
        .userEmailEqualTo(firebaseAuth.currentUser?.email ?? '')
        .findFirstSync();

    String firstName = user?.userFirstName ?? '';

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Hey, ${firstName.toUpperCase()} 👋',
                  style: GoogleFonts.workSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
            if (controller.lastPunchInTime != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          'Last check-in was at ${DateFormat('hh:mm a').format(controller.lastPunchInTime!)} ${_getRelativeDay(controller.lastPunchInTime!)}',
                          style: GoogleFonts.workSans(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const PunchHistoryScreen()),
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'View List',
                          style: GoogleFonts.workSans(
                            color: primaryBlue,
                            fontSize: 14,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _buildCheckButton(
                    context,
                    title: 'Check In',
                    icon: Icons.login,
                    onTap: () => _showCheckInConfirmation(context, controller),
                    isPrimary: true,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildCheckButton(
                    context,
                    title: 'Check Out',
                    icon: Icons.logout,
                    onTap: () => _showCheckOutConfirmation(context, controller),
                    isPrimary: false,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildCheckButton(
              context,
              title: 'Capture Selfie',
              icon: Icons.camera_alt,
              onTap: () => controller.captureSelfieWithLocation(),
              isPrimary: false,
              isLoading: controller.isLoading,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckButton(
      BuildContext context, {
        required String title,
        required IconData icon,
        required VoidCallback onTap,
        bool isPrimary = false,
        bool isLoading = false,
      }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isPrimary ? primaryBlue : Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: isPrimary ? null : Border.all(color: Colors.grey[300]!),
        boxShadow: isPrimary
            ? [
          BoxShadow(
            color: primaryBlue.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: isLoading ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLoading)
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isPrimary ? Colors.white : primaryBlue,
                      ),
                    ),
                  )
                else
                  Icon(
                    icon,
                    color: isPrimary ? Colors.white : Colors.grey[700],
                    size: 20,
                  ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: GoogleFonts.workSans(
                    color: isPrimary ? Colors.white : Colors.grey[800],
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getRelativeDay(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'today';
    } else if (difference.inDays == 1) {
      return 'yesterday';
    } else {
      return DateFormat('dd MMM').format(date);
    }
  }

  void _showCheckOutConfirmation(
      BuildContext context, HomeController controller) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                StreamBuilder(
                  stream: Stream.periodic(const Duration(seconds: 1)),
                  builder: (context, snapshot) {
                    return Column(
                      children: [
                        Text(
                          DateFormat('hh:mm:ss a').format(DateTime.now()),
                          style: GoogleFonts.workSans(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          DateFormat('dd MMM, yyyy').format(DateTime.now()),
                          style: GoogleFonts.workSans(
                            color: Colors.grey[600],
                            fontSize: 16,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      controller.punchOutButtonClickHandler();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Confirm Check Out',
                      style: GoogleFonts.workSans(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showCheckInConfirmation(
      BuildContext context, HomeController controller) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                StreamBuilder(
                  stream: Stream.periodic(const Duration(seconds: 1)),
                  builder: (context, snapshot) {
                    return Column(
                      children: [
                        Text(
                          DateFormat('hh:mm:ss a').format(DateTime.now()),
                          style: GoogleFonts.workSans(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          DateFormat('dd MMM, yyyy').format(DateTime.now()),
                          style: GoogleFonts.workSans(
                            color: Colors.grey[600],
                            fontSize: 16,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      controller.punchInButtonClickHandler();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Confirm Check In',
                      style: GoogleFonts.workSans(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuickLinks(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 16),
          child: Text(
            'Quick Links',
            style: GoogleFonts.workSans(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
        Card(
          elevation: 4,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              _buildQuickLinkItem(
                icon: Icons.person_outline,
                title: 'Request Attendance',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => ApplyAttendanceRegulariseScreen(
                          dateForAttendanceRegularise: DateTime.now())),
                ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _buildQuickLinkItem(
                icon: Icons.calendar_today_outlined,
                title: 'Request a Shift',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ShiftRequestScreen()),
                ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _buildQuickLinkItem(
                icon: Icons.event_note_outlined,
                title: 'Request Leave',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ApplyLeaveScreen()),
                ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _buildQuickLinkItem(
                icon: Icons.receipt_long_outlined,
                title: 'Claim an Expense',
                // onTap: () => Navigator.push(
                //   context,
                //   MaterialPageRoute(builder: (_) => const ExpenseClaimScreen()),
                // ),
                onTap: () {},
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _buildQuickLinkItem(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Request an Advance',
                // onTap: () => Navigator.push(
                //   context,
                //   MaterialPageRoute(builder: (_) => const RequestAdvanceScreen()),
                // ),
                onTap: () {},
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _buildQuickLinkItem(
                icon: Icons.description_outlined,
                title: 'View Salary Slips',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MySalarySlipScreen()),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRequestsTabs(BuildContext context, HomeController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 16),
          child: Text(
            'Requests',
            style: GoogleFonts.workSans(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 0),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => controller.toggleRequestTab(true),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    decoration: BoxDecoration(
                      color: controller.isMyRequestsSelected
                          ? primaryBlue
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: Text(
                        'My Requests',
                        style: GoogleFonts.workSans(
                          fontWeight: FontWeight.w600,
                          color: controller.isMyRequestsSelected
                              ? Colors.white
                              : Colors.grey[700],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => controller.toggleRequestTab(false),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    decoration: BoxDecoration(
                      color: !controller.isMyRequestsSelected
                          ? primaryBlue
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: Text(
                        'Team Requests',
                        style: GoogleFonts.workSans(
                          fontWeight: FontWeight.w600,
                          color: !controller.isMyRequestsSelected
                              ? Colors.white
                              : Colors.grey[700],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Text(
            controller.isMyRequestsSelected
                ? 'You have no requests'
                : 'No team requests found',
            style: GoogleFonts.workSans(
              color: Colors.grey[600],
              fontSize: 16,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickLinkItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: primaryBlue, size: 24),
      title: Text(
        title,
        style: GoogleFonts.workSans(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Colors.black87,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    );
  }
}
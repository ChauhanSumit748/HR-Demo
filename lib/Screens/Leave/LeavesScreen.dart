import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hr_demo/Controllers/HomeController.dart';
import 'package:hr_demo/Screens/Leave/ApplyLeaveScreen.dart';
import 'package:hr_demo/Screens/Profile/ProfileScreen.dart';
import 'package:hr_demo/Services/MyIsarCollections/User/UserCollection.dart';
import 'package:hr_demo/main.dart';
import 'package:isar/isar.dart';
import 'package:google_fonts/google_fonts.dart';

class LeavesScreen extends StatelessWidget {
  const LeavesScreen({super.key});

  final Color primaryBlue = const Color(0xFF4facfe);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Leaves/Holidays',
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
          GetBuilder<HomeController>(
            builder: (controller) {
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
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Leave Balance',
                      style: GoogleFonts.workSans(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: Text(
                        'View Leave History',
                        style: GoogleFonts.workSans(
                          color: primaryBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLeaveCard(
                      title: 'Casual Leave\nBalance',
                      count: '7/7',
                      color: Color(0xFFFF4C5E),
                    ),
                    const SizedBox(width: 16),
                    _buildLeaveCard(
                      title: 'Privileged\nLeave Balance',
                      count: '10/10',
                      color: const Color(0xFFFF8FAB),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Get.to(() => const ApplyLeaveScreen()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 4,
                    ),
                    child: Text(
                      'Request a Leave',
                      style: GoogleFonts.workSans(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Recent Leaves',
                  style: GoogleFonts.workSans(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                _buildEmptyStateCard('You have no requests'),
                const SizedBox(height: 24),
                Text(
                  'Upcoming Holidays',
                  style: GoogleFonts.workSans(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                _buildEmptyStateCard('You have no upcoming holidays'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLeaveCard({
    required String title,
    required String count,
    required Color color,
  }) {
    return Expanded(
      child: Card(
        elevation: 4,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              SizedBox(
                height: 100,
                child: CustomPaint(
                  painter: SemiCirclePainter(
                    color: color,
                    progress: 1.0,
                  ),
                ),
              ),
              Text(
                count,
                style: GoogleFonts.workSans(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.workSans(
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyStateCard(String message) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 16),
        alignment: Alignment.center,
        child: Text(
          message,
          style: GoogleFonts.workSans(
            color: Colors.grey,
            fontSize: 16,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class SemiCirclePainter extends CustomPainter {
  final Color color;
  final double progress;

  SemiCirclePainter({required this.color, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10.0
      ..strokeCap = StrokeCap.round; // Added for a rounded look

    final Rect rect = Rect.fromLTRB(0, 0, size.width, size.height);
    canvas.drawArc(
      rect,
      3.14,
      3.14 * progress,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(SemiCirclePainter oldDelegate) => false;
}


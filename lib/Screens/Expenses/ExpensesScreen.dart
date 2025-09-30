import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hr_demo/Controllers/HomeController.dart';
import 'package:hr_demo/Screens/Profile/ProfileScreen.dart';
import 'package:hr_demo/Services/MyIsarCollections/User/UserCollection.dart';
import 'package:isar/isar.dart';
import '../../main.dart';
import 'package:google_fonts/google_fonts.dart';

class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({Key? key}) : super(key: key);

  final Color primaryBlue = const Color(0xFF4facfe);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Expenses Claims',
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
                const SizedBox(height: 10),
                Text(
                  'Expense Claim Summary',
                  style: GoogleFonts.workSans(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 20),
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Expense Amount',
                          style: GoogleFonts.workSans(
                            color: Colors.grey[600],
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '₹0',
                          style: GoogleFonts.workSans(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: primaryBlue,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded( // Added Expanded here
                              child: _buildStatusItem(
                                label: 'Pending',
                                count: '0',
                                icon: Icons.access_time,
                                color: Colors.orange,
                              ),
                            ),
                            Expanded( // Added Expanded here
                              child: _buildStatusItem(
                                label: 'Approved',
                                count: '0',
                                icon: Icons.check_circle_outline,
                                color: Colors.green,
                              ),
                            ),
                            Expanded( // Added Expanded here
                              child: _buildStatusItem(
                                label: 'Rejected',
                                count: '0',
                                icon: Icons.cancel_outlined,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 4,
                    ),
                    child: Text(
                      'Claim an Expense',
                      style: GoogleFonts.workSans(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                _buildSection(
                  'Recent Expenses',
                  'You have no requests',
                ),
                const SizedBox(height: 24),
                _buildSection(
                  'Employee Advance Balance',
                  'You have no advances',
                  showViewList: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusItem({
    required String label,
    required String count,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center, // Centered the Row content
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 4),
            Expanded( // Added Expanded to the Text widget
              child: Text(
                label,
                style: GoogleFonts.workSans(
                  color: Colors.black87,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis, // Added overflow handling
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          count,
          style: GoogleFonts.workSans(
            color: Colors.black87,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildSection(String title, String message, {bool showViewList = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: GoogleFonts.workSans(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            if (showViewList)
              TextButton(
                onPressed: () {},
                child: Text(
                  'View List',
                  style: GoogleFonts.workSans(
                    color: primaryBlue,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Text(
            message,
            style: GoogleFonts.workSans(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
}
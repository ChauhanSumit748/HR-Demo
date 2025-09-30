import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sizer/sizer.dart';
import '../../Utils/Utils.dart';
import '../../main.dart';
import 'pdf_viewer_page.dart';
import 'package:hr_demo/Screens/Profile/ProfileScreen.dart';
import 'package:hr_demo/Controllers/HomeController.dart';
import 'package:get/get.dart';
import 'package:hr_demo/Services/MyIsarCollections/User/UserCollection.dart';
import 'package:isar/isar.dart';
import '../../Controllers/Salary/PdfViewerController.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:google_fonts/google_fonts.dart';

class MySalarySlipScreen extends StatefulWidget {
  const MySalarySlipScreen({Key? key}) : super(key: key);

  @override
  MySalarySlipScreenState createState() => MySalarySlipScreenState();
}

class MySalarySlipScreenState extends State<MySalarySlipScreen> {
  final PdfViewerController pdfViewerController =
  Get.put(PdfViewerController(selectedDate: DateTime.now()));
  String selectedPeriod = "Apr 2025 - Mar 2026";
  TextEditingController searchController = TextEditingController();
  List<String> periods = ["Apr 2025 - Mar 2026", "Apr 2024 - Mar 2025"];
  bool isLoading = false;
  final Color primaryBlue = const Color(0xFF4facfe);

  @override
  void initState() {
    super.initState();
    _requestStoragePermission();
  }

  Future<void> _requestStoragePermission() async {
    if (!await Permission.storage.isGranted) {
      await Permission.storage.request();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Salary Slips',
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
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          if (isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: CircularProgressIndicator(),
              ),
            )
          else
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _buildMainContent(),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () async {
                  if (await Permission.storage.isGranted) {
                    setState(() {
                      isLoading = true;
                    });
                    try {
                      await pdfViewerController.generateSalarySlipPdf(
                        empSalaryDetails: {
                          'earning': [
                            {'name': 'Basic', 'amount': '5000'},
                            {'name': 'HRA', 'amount': '2000'}
                          ],
                          'deduction': [
                            {'name': 'PF', 'amount': '500'},
                            {'name': 'Tax', 'amount': '300'}
                          ]
                        },
                        cmpDetails: {
                          'companyName': 'ABC Corp',
                          'companyAddress': '123 Street, City',
                          'companyLogo': 'https://example.com/logo.png'
                        },
                        empDetails: {
                          'userFirstName': 'John',
                          'userMiddleName': 'D',
                          'userLastName': 'Doe',
                          'userDateOfJoining': '2020-01-01',
                          'userEmployeeCode': 'EMP123',
                          'userDesignation': 'Developer',
                          'userDepartment': 'IT',
                          'userUAN': '123456789012',
                          'userBankName': 'XYZ Bank',
                          'userBankAccountNumber': '1234567890'
                        },
                      );
                    } catch (e) {
                      Utils().showSnackBar(
                          message: 'Error generating salary slip: $e');
                    } finally {
                      setState(() {
                        isLoading = false;
                      });
                    }
                  } else {
                    Utils().showSnackBar(
                        message: 'Storage permission denied');
                  }
                },
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: primaryBlue,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: GoogleFonts.workSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: Center(
                  child: Text(
                    isLoading ? 'Generating...' : 'Generate Salary Slip',
                    style: GoogleFonts.workSans(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    return Card(
      elevation: 4,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPeriodDropdown(),
            const SizedBox(height: 16),
            _buildSearchField(),
            const SizedBox(height: 24),
            _buildEmptyState(),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodDropdown() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedPeriod,
          isExpanded: true,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          icon: const Icon(Icons.keyboard_arrow_down, color: Colors.black87),
          style: GoogleFonts.workSans(
            color: Colors.black87,
            fontSize: 14,
          ),
          items: periods.map((String period) {
            return DropdownMenuItem<String>(
              value: period,
              child: Text(period),
            );
          }).toList(),
          onChanged: (String? newValue) {
            if (newValue != null) {
              setState(() {
                selectedPeriod = newValue;
              });
            }
          },
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: searchController,
        style: GoogleFonts.workSans(),
        decoration: InputDecoration(
          hintText: 'Search for a salary slip',
          hintStyle: GoogleFonts.workSans(color: Colors.grey[600]),
          prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 64,
              color: primaryBlue.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No salary slips found',
              style: GoogleFonts.workSans(
                color: Colors.grey[800],
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your salary slips will appear here as they are generated.',
              textAlign: TextAlign.center,
              style: GoogleFonts.workSans(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
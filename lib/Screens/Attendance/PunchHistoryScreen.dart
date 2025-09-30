import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hr_demo/Services/MyIsarCollections/Punch/PunchInOutHistory/PunchInOutHistoryCollection.dart';
import 'package:intl/intl.dart';
import 'package:hr_demo/Controllers/HomeController.dart';
import 'package:google_fonts/google_fonts.dart';

String getRelativeTime(DateTime dateTime) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final punchDate = DateTime(dateTime.year, dateTime.month, dateTime.day);

  if (punchDate == today) {
    return 'Today';
  } else if (punchDate == yesterday) {
    return 'Yesterday';
  } else {
    return DateFormat('MMM d, yyyy').format(dateTime);
  }
}

String getLogTypeWithTime(bool isCheckIn, DateTime punchTime) {
  final relativeTime = getRelativeTime(punchTime);
  return 'Log Type: ${isCheckIn ? "IN" : "OUT"}';
}

class PunchHistoryScreen extends StatefulWidget {
  const PunchHistoryScreen({Key? key}) : super(key: key);

  @override
  State<PunchHistoryScreen> createState() => _PunchHistoryScreenState();
}

class _PunchHistoryScreenState extends State<PunchHistoryScreen> {
  final Color primaryBlue = const Color(0xFF4facfe);

  @override
  void initState() {
    super.initState();
    // Load data when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.find<HomeController>().loadPunchHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      builder: (controller) {
        return Scaffold(
          backgroundColor: Colors.grey[50],
          appBar: AppBar(
            centerTitle: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'Employee Checkin History',
              style: GoogleFonts.workSans(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.filter_list, color: Colors.white),
                onPressed: () {
                  _showFilterBottomSheet(context);
                },
              ),
            ],
            backgroundColor: primaryBlue,
            elevation: 0,
          ),
          body: controller.isLoading
              ? const Center(child: CircularProgressIndicator())
              : GetBuilder<HomeController>(
            builder: (controller) {
              // Sort punches by date (most recent first)
              final sortedPunches = List<PunchInOutHistoryCollection>.from(controller.punchesHistory)
                ..sort((a, b) => b.punchInOutTime.compareTo(a.punchInOutTime));

              // Filter punches based on selected log type
              final filteredPunches = controller.selectedLogType != null
                  ? sortedPunches.where((punch) =>
              punch.punchTypeInOrOut.toLowerCase() ==
                  controller.selectedLogType!.toLowerCase()).toList()
                  : sortedPunches;

              if (filteredPunches.isEmpty) {
                return RefreshIndicator(
                  onRefresh: () => controller.refreshPunchData(),
                  child: ListView(
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.4,
                        child: Center(
                          child: Text(
                            'No results found',
                            style: GoogleFonts.workSans(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () => controller.refreshPunchData(),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredPunches.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final punch = filteredPunches[index];
                    final isCheckIn = punch.punchTypeInOrOut.toLowerCase() == 'in';

                    return Card(
                      color: Colors.white,
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          _showPunchDetailsBottomSheet(context, punch);
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: isCheckIn ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  isCheckIn ? Icons.login : Icons.logout,
                                  color: isCheckIn ? Colors.green : Colors.red,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isCheckIn ? 'Checked In' : 'Checked Out',
                                      style: GoogleFonts.workSans(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${DateFormat('hh:mm a').format(punch.punchInOutTime.toLocal())} - ${getRelativeTime(punch.punchInOutTime.toLocal())}',
                                      style: GoogleFonts.workSans(
                                        color: Colors.grey[600],
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  _showPunchDetailsBottomSheet(context, punch);
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(Icons.chevron_right, color: Colors.grey[400]),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    final controller = Get.find<HomeController>();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      'Filters',
                      style: GoogleFonts.workSans(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Log Type',
                    style: GoogleFonts.workSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 16),
                        border: InputBorder.none,
                      ),
                      hint: Text('Select Log Type', style: GoogleFonts.workSans(color: Colors.grey[600])),
                      value: controller.selectedLogType,
                      style: GoogleFonts.workSans(color: Colors.black87),
                      items: const [
                        DropdownMenuItem(value: 'IN', child: Text('Check-In (IN)')),
                        DropdownMenuItem(value: 'OUT', child: Text('Check-Out (OUT)')),
                      ],
                      onChanged: (value) {
                        controller.setSelectedLogType(value);
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Shift',
                    style: GoogleFonts.workSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 16),
                        border: InputBorder.none,
                      ),
                      hint: Text('Select Shift Type', style: GoogleFonts.workSans(color: Colors.grey[600])),
                      style: GoogleFonts.workSans(color: Colors.black87),
                      items: const [], // Add shift items here
                      onChanged: (value) {},
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            controller.clearFilters();
                            Navigator.pop(context);
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            side: BorderSide(color: primaryBlue),
                          ),
                          child: Text('Clear All', style: GoogleFonts.workSans(color: primaryBlue)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            controller.applyFilters();
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryBlue,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text('Apply Filters', style: GoogleFonts.workSans(color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showPunchDetailsBottomSheet(BuildContext context, PunchInOutHistoryCollection punch) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final isCheckIn = punch.punchTypeInOrOut.toLowerCase() == 'in';
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  isCheckIn ? 'Check-In Details' : 'Check-Out Details',
                  style: GoogleFonts.workSans(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildDetailRow('Log ID', punch.punchInOutID),
              _buildDetailRow('Log Type', isCheckIn ? 'IN' : 'OUT'),
              _buildDetailRow(
                'Date',
                DateFormat('dd MMM yyyy').format(punch.punchInOutTime.toLocal()),
              ),
              _buildDetailRow(
                'Time',
                DateFormat('hh:mm a').format(punch.punchInOutTime.toLocal()),
              ),
              _buildDetailRow(
                'Latitude',
                '${punch.latitude.toStringAsFixed(5)}°',
              ),
              _buildDetailRow(
                'Longitude',
                '${punch.longitude.toStringAsFixed(5)}°',
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Close',
                    style: GoogleFonts.workSans(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.workSans(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: GoogleFonts.workSans(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
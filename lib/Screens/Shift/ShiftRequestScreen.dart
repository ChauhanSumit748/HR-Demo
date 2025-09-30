import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:hr_demo/Services/MyIsarCollections/User/UserCollection.dart';
import 'package:intl/intl.dart';
import 'package:isar/isar.dart';
import '../../main.dart';
import 'package:google_fonts/google_fonts.dart';

class ShiftRequestScreen extends StatefulWidget {
  const ShiftRequestScreen({Key? key}) : super(key: key);

  @override
  State<ShiftRequestScreen> createState() => _ShiftRequestScreenState();
}

class _ShiftRequestScreenState extends State<ShiftRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  String? selectedShiftType;
  String? selectedApprover;
  DateTime? fromDate;
  DateTime? toDate;
  List<String> managers = [];

  final Color primaryColor = const Color(0xFF4facfe);

  @override
  void initState() {
    super.initState();
    _loadManagers();
  }

  Future<void> _loadManagers() async {
    // Get managers from UserCollection where userRole is manager
    final managersList = isar.userCollections
        .filter()
        .userRoleEqualTo('userIsManager')
        .findAllSync();

    setState(() {
      managers = managersList
          .map((manager) => "${manager.userFirstName} ${manager.userLastName}")
          .toList();
    });
  }

  Future<void> _submitShiftRequest() async {
    if (_formKey.currentState!.validate()) {
      try {
        await FirebaseFirestore.instance.collection('shiftRequests').add({
          'shiftType': selectedShiftType,
          'approver': selectedApprover,
          'fromDate': fromDate,
          'toDate': toDate,
          'status': 'pending',
          'requestedBy': firebaseAuth.currentUser?.email,
          'requestedAt': DateTime.now(),
        });

        Get.snackbar(
          'Success',
          'Shift request submitted successfully',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        Navigator.pop(context);
      } catch (e) {
        Get.snackbar(
          'Error',
          'Failed to submit shift request',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Shift Request',
          style: GoogleFonts.workSans(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              value: selectedShiftType,
              decoration: InputDecoration(
                labelText: 'Shift Type',
                labelStyle: GoogleFonts.workSans(),
                border: const OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'General',
                  child: Text('General'),
                ),
              ],
              validator: (value) {
                if (value == null) return 'Please select a shift type';
                return null;
              },
              onChanged: (value) {
                setState(() {
                  selectedShiftType = value;
                });
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: selectedApprover,
              decoration: InputDecoration(
                labelText: 'Approver',
                labelStyle: GoogleFonts.workSans(),
                border: const OutlineInputBorder(),
              ),
              items: managers.map((manager) {
                return DropdownMenuItem(
                  value: manager,
                  child: Text(manager, style: GoogleFonts.workSans()),
                );
              }).toList(),
              validator: (value) {
                if (value == null) return 'Please select an approver';
                return null;
              },
              onChanged: (value) {
                setState(() {
                  selectedApprover = value;
                });
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: InputDecoration(
                labelText: 'From Date',
                labelStyle: GoogleFonts.workSans(),
                border: const OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today, color: primaryColor),
              ),
              readOnly: true,
              controller: TextEditingController(
                text: fromDate != null
                    ? DateFormat('MM/dd/yyyy').format(fromDate!)
                    : '',
              ),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (date != null) {
                  setState(() {
                    fromDate = date;
                  });
                }
              },
              validator: (value) {
                if (fromDate == null) return 'Please select from date';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: InputDecoration(
                labelText: 'To Date',
                labelStyle: GoogleFonts.workSans(),
                border: const OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today, color: primaryColor),
              ),
              readOnly: true,
              controller: TextEditingController(
                text: toDate != null
                    ? DateFormat('MM/dd/yyyy').format(toDate!)
                    : '',
              ),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: fromDate ?? DateTime.now(),
                  firstDate: fromDate ?? DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (date != null) {
                  setState(() {
                    toDate = date;
                  });
                }
              },
              validator: (value) {
                if (toDate == null) return 'Please select to date';
                return null;
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _submitShiftRequest,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Save',
                style: GoogleFonts.workSans(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension on QueryBuilder<UserCollection, UserCollection, QFilterCondition> {
  userRoleEqualTo(String s) {}
}
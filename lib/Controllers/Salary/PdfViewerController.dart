import 'dart:io';
import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:get/get.dart';
import 'package:hr_demo/Services/Apis/Employee/EmployeeConnect.dart';
import 'package:hr_demo/Services/MyIsarCollections/User/UserCollection.dart';
import 'package:intl/intl.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:permission_handler/permission_handler.dart';
import 'package:printing/printing.dart';
import 'package:sizer/sizer.dart';

import '../../Utils/Utils.dart';
import '../../main.dart';

class PdfViewerController extends GetxController {
  bool isLoading = true,
      isReady = false,
      isSavePermanent = false,
      isPdfView = true;
  int random = Random().nextInt(100),
      totalPages = 0,
      currentPage = 1;
  File? pdfFile;
  PDFViewController? pdfViewController;
  final DateTime selectedDate;
  Map<String, dynamic> empSalaryDetails = {},
      cmpDetails = {},
      empDetails = {};

  PdfViewerController({required this.selectedDate});

  Future<void> generateSalarySlipPdf({required empSalaryDetails,
    required cmpDetails,
    required empDetails}) async {
    if (!await Permission.storage.isGranted ||
        await Permission.storage.isDenied ||
        await Permission.storage.isPermanentlyDenied) {
      await Permission.storage.request();
    }
    if (await Permission.storage.isGranted) {
      try {
        isLoading = true;
        update();
        final companyLogo = await networkImage(cmpDetails['companyLogo']);
        double grossSalary = 0,
            totalDeductions = 0;

        final earnings = empSalaryDetails['earning'] ?? [];
        final deductions = empSalaryDetails['deduction'] ?? [];

        for (var salary in earnings) {
          grossSalary += double.tryParse(salary['amount'] ?? '0') ?? 0;
        }

        for (var salary in deductions) {
          grossSalary += double.tryParse(salary['amount'] ?? '0') ?? 0;
          totalDeductions += double.tryParse(salary['amount'] ?? '0') ?? 0;
        }

        if (empDetails == null) {
          throw Exception("Employee details not available");
        }

       // debugPrint('Pay Slip for: ${empDetails['userName']}');
        debugPrint('Earnings Data: ${empSalaryDetails['earning']}');

        final pdf = pw.Document();
        // Add a page to the PDF
        pdf.addPage(pw.Page(
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(children: [
                        pw.Text(cmpDetails['companyName'],
                            style: const pw.TextStyle(fontSize: 20)),
                        pw.SizedBox(height: 10),
                        pw.Text('Address: ${cmpDetails['companyAddress']}'),
                      ]),
                      pw.Image(companyLogo,
                          alignment: pw.Alignment.center,
                          width: 30.w,
                          height: 30.h)
                    ]),
                pw.SizedBox(height: 20),
                pw.Text(
                    'Pay Slip for: ${empDetails['userFirstName']} ${empDetails['userMiddleName']} ${empDetails['userLastName']}'),
                pw.Text(
                    'Date of Joining: ${DateFormat.yMMMEd().format(
                        DateTime.parse(empDetails['userDateOfJoining']))}'),
                pw.Text(
                    'Employee ID / Code: ${empDetails['userEmployeeCode']}'),
                pw.Text('Designation: ${empDetails['userDesignation']}'),
                pw.Text('Department: ${empDetails['userDepartment']}'),
                pw.Text('UAN: ${empDetails['userUAN']}'),
                pw.Text('Bank Name: ${empDetails['userBankName']}'),
                pw.Text('Bank A/c No: ${empDetails['userBankAccountNumber']}'),
                pw.SizedBox(height: 20),
                pw.Text('Earnings:'),

                if (earnings.isNotEmpty) // Check if earnings is not empty
                  pw.Table.fromTextArray(
                    context: context,
                    data: [
                      ["Earnings", "Amount"],
                      for (var salary in empSalaryDetails['earning'])
                        if (salary['name'] != null)
                          [salary['name'], salary['amount']]
                    ],
                  ),
                pw.SizedBox(height: 20),
                pw.Text('Deductions:'),
                pw.TableHelper.fromTextArray(
                  context: context,
                  data: [
                    ["Deductions", "Amount"],
                    for (var salary in empSalaryDetails['deduction'])
                      if (salary['name'] != null)
                        [salary['name'], salary['amount']]
                  ],
                ),
                pw.SizedBox(height: 20),
                pw.Text('Summary:'),
                pw.Text('Gross Salary: $grossSalary'),
                pw.Text('Total Deductions: $totalDeductions'),
                pw.Text('Net Pay: ${grossSalary - totalDeductions}'),
                pw.SizedBox(height: 20),
                pw.Text(
                    'Amount in Words: ${Utils().convertDoubleToWords(
                        grossSalary - totalDeductions)}'),
                pw.SizedBox(height: 20),
                pw.Row(
                  children: [
                    pw.Text('Employer Signature:'),
                    pw.Spacer(),
                    pw.Text('Employee Signature:'),
                  ],
                ),
              ],
            );
          },
        ));
        // Save the PDF to a file
        pdfFile = File(
            "${(await getExternalStorageDirectory())?.path}/${"${DateFormat
                .yMMMM().format(selectedDate)}_${random}_Salary_Slip.pdf"}");
        await pdfFile!.writeAsBytes(await pdf.save());
        debugPrint('pdf is saved! | ${pdfFile!.path}');
        isLoading = false;
        update();
      } catch (e) {
        debugPrint('generateSalarySlipPdf | catch | $e');
        Utils().showSnackBar(message: 'Can not generate salary slip: $e');
        isLoading = false;
        update();
      }
    } else {
      Utils().showSnackBar(message: "No storage permission!");
      Navigator.of(navigatorKey.currentContext!).pop();
    }
  }


  Widget buildRow(String title, String value) {
    return Row(
      children: [Expanded(child: Text(title)), Expanded(child: Text(value))],
    );
  }

  Widget generateSalarySlipView() {
    // final companyLogo = await networkImage(cmpDetails['companyLogo']);
    double grossSalary = 0,
        totalDeductions = 0;
    for (var salary in empSalaryDetails['earning']) {
      grossSalary = grossSalary + double.parse(salary['amount']);
    }
    for (var salary in empSalaryDetails['deduction']) {
      grossSalary = grossSalary + double.parse(salary['amount']);
      totalDeductions = totalDeductions + double.parse(salary['amount']);
    }
    return Center(
      child: SizedBox(
        width: 90.w,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Column(children: [
                Text(cmpDetails['companyName'],
                    style: const TextStyle(fontSize: 20)),
                const SizedBox(height: 10),
                Text('Address: ${cmpDetails['companyAddress']}'),
              ]),
              CachedNetworkImage(
                imageUrl: cmpDetails['companyLogo'],
                width: 20.w,
                height: 20.h,
                alignment: Alignment.center,
                progressIndicatorBuilder: (context, url, downloadProgress) =>
                    CircularProgressIndicator(value: downloadProgress.progress),
                errorWidget: (context, url, error) => const Icon(Icons.error),
              )
            ]),
            const SizedBox(height: 20),
            Text(
                'Pay Slip for: ${empDetails['userFirstName'] } ${empDetails['userMiddleName']} ${empDetails['userLastName']}'),
            Text('Date of Joining: ${DateFormat.yMMMEd().format(
                DateTime.parse(empDetails['userDateOfJoining']))}'),
            Text('Employee ID / Code: ${empDetails['userEmployeeCode']}'),
            Text('Designation: ${empDetails['userDesignation']}'),
            Text('Department: ${empDetails['userDepartment']}'),
            Text('UAN: ${empDetails['userUAN']}'),
            Text('Bank Name: ${empDetails['userBankName']}'),
            Text('Bank A/c No: ${empDetails['userBankAccountNumber']}'),

            const SizedBox(height: 20),
            const Text('Earnings:'),
            Column(
              children: [
                buildRow("Earnings", "Amount"),
                for (var salary in empSalaryDetails['earning'])
                  if (salary['name'] != null)
                    buildRow(salary['name'], salary['amount'])
              ],
            ),
            const SizedBox(height: 20),
            const Text('Deductions:'),
            Column(
              children: [
                buildRow("Deductions", "Amount"),
                for (var salary in empSalaryDetails['deduction'])
                  if (salary['name'] != null)
                    buildRow(salary['name'], salary['amount'])
              ],
            ),
            const SizedBox(height: 20),
            const Text('Summary:'),
            Text('Gross Salary: $grossSalary'),
            Text('Total Deductions: $totalDeductions'),
            Text('Net Pay: ${grossSalary - totalDeductions}'),
            const SizedBox(height: 20),
            Text(
                'Amount in Words: ${Utils().convertDoubleToWords(
                    grossSalary - totalDeductions)}'),
            const SizedBox(height: 20),
            const Row(
              children: [
                Text('Employer Signature:'),
                Spacer(),
                Text('Employee Signature:'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  saveFile() async {
    if (!isSavePermanent) {
      if (kDebugMode) {
        print("saveFile.path -> ${pdfFile!.path}");
      }
      isSavePermanent = true;
      update();
      Utils().showSnackBar(message: 'PDF is saved!');
      return;
    }
    Utils().showSnackBar(message: 'PDF is already saved!');
  }

  onPdfGoBackFloatingActionButton() {
    if (pdfViewController != null) {
      pdfViewController!.setPage(currentPage - 1);
    }
  }

  onPdfGoNextFloatingActionButton() {
    if (pdfViewController != null) {
      pdfViewController!.setPage(currentPage + 1);
    }
  }

  onPdfPageChange(page, total) {
    currentPage = page ?? 0;
    update();
  }

  onPdfRender(int? pages) {
    totalPages = pages ?? 0;
    isReady = true;
    update();
  }

  changePdfAndDataView(bool val) {
    isPdfView = val;
    update();
  }

  @override
  void dispose() {
    if (!isSavePermanent) {
      // Delete the file when the widget is disposed and isSavePermanent is false
      pdfFile?.deleteSync();
    }
    super.dispose();
  }

  @override
  void onClose() {
    if (!isSavePermanent) {
      // Delete the file when the widget is disposed and isSavePermanent is false
      pdfFile?.deleteSync();
    }
    super.onClose();
  }

  @override
  Future<void> onInit() async {
    UserCollection? user = await isar.userCollections
        .filter()
        .userEmailEqualTo(firebaseAuth.currentUser!.email.toString())
        .build()
        .findFirst();

    if (user != null) {
      try {
        debugPrint('Fetching salary slip data...');
        await EmployeeConnect().getSalarySlipDataApi(
          companyCode: user.userCompanyCode,
          userEmployeeCode: user.userEmployeeCode,
          month: selectedDate.month
              .toString()
              .length == 1
              ? '0${selectedDate.month.toString()}'
              : selectedDate.month.toString(),
          year: selectedDate.year.toString(),
          pdfViewContro: this,
        );

        if (empSalaryDetails.isEmpty) {
          debugPrint("Employee's salary details not found.");
        } else {
          debugPrint("Employee's salary details retrieved successfully.");
          // Trigger a UI update to reflect the fetched data
          update();
        }
      } catch (e) {
        debugPrint('on init pdf view controller | catch | $e');
      }
    }
  }
}
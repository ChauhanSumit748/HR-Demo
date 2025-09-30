import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:hr_demo/Controllers/Salary/PdfViewerController.dart';

import '../../../Utils/Utils.dart';

class EmployeeConnect extends GetConnect {

  addEmployeeApi({required Map<String, String> userData}) async {
    Response res = await post(
        '${Utils.apiUrl}/addEmployee',
        {
          'userData': userData,
        },
        headers: await Utils().getHeaders());

    debugPrint('addEmployeeApi | ${res.statusCode}');
    debugPrint('addEmployeeApi | ${res.body}');

    if (res.statusCode != 200) {
      return throw res.body;
    }
  }

  getSalarySlipDataApi(
      {required String companyCode,
        required String userEmployeeCode,
        required String month,
        required String year,
        required PdfViewerController pdfViewContro}) async {
    final apiUrl = '${Utils.apiUrl}/getSalarySlipData'; // Define the API URL

    print('Request Data:');
    print('apiUrl: $apiUrl');
    print('companyCode: $companyCode');
    print('userEmployeeCode: $userEmployeeCode');
    print('month: $month');
    print('year: $year');
    print('Request Headers: ${await Utils().getHeaders()}');

    Response res = await post(
      apiUrl, // Use the apiUrl variable here
      {
        'companyCode': companyCode,
        'userEmployeeCode': userEmployeeCode,
        'month': month,
        'year': year
      },
      headers: await Utils().getHeaders(),
    );
    print('Response Status Code: ${res.statusCode}');
    print('Response Body: ${res.body}');
    print('Response Headers: ${res.headers}');
    debugPrint('userEmployeeCode | $userEmployeeCode');
    if (res.statusCode != 200 ||
        (res.statusCode == 200 &&
            res.body.toString().contains('try again later!'))) {
      return throw res.body.toString();
    }
    debugPrint('res.body EMP | ${res.body}');
    if (res.body.toString().contains('No employee found!')) {
      return throw res.body.toString();
    }
    if (res.body.toString().contains('try again later')) {
      return throw res.body.toString();
    }
    pdfViewContro.empSalaryDetails = res.body['empSalaryDetails'];
    pdfViewContro.cmpDetails = res.body['cmpDetails'];
    pdfViewContro.empDetails = res.body['empDetails'];
    pdfViewContro.update();
    await pdfViewContro.generateSalarySlipPdf(
      empSalaryDetails: res.body['empSalaryDetails'],
      cmpDetails: res.body['cmpDetails'],
      empDetails: res.body['empDetails'],
    );
  }

}

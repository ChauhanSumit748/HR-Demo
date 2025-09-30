import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:hr_demo/Services/Apis/Employee/EmployeeConnect.dart';
import 'package:hr_demo/Services/MyIsarCollections/User/UserCollection.dart';
import 'package:hr_demo/Utils/Utils.dart';
import 'package:hr_demo/main.dart';

class AuthConnect extends GetConnect {

  Future<void> loginSignUpUserApi(
      {required bool isSignUp, required Map<String, String> userData}) async {
    final fcmToken = await firebaseMessaging.getToken();
    userData['fcmToken'] = fcmToken ?? '';

    try {
      Response res = await post(
        '${Utils.apiUrl}/loginSignUpUser',
        json.encode({
          'isSignUp': isSignUp,
          'userData': userData,
        }),
        headers: await Utils().getHeaders(),
      );

      debugPrint('login sign up api | res | ${res.statusCode}');
      debugPrint('login sign up api | res | ${res.body}');

      if (res.statusCode == 200) {
        bottomNavController.selectedIndex = 0;
        bottomNavController.update();
        Map<String, dynamic> responseBody;
        if (res.body is Map<String, dynamic>) {
          responseBody = res.body as Map<String, dynamic>;
        } else {
          responseBody = json.decode(res.body);
        }
        if (responseBody['message'].toString().contains('Sign up success!')) {
          // Handle sign up success
          await handleSignUpSuccess(userData);
        } else if (responseBody['message'].toString().contains('Sign in success!')) {
          // Handle sign in success
          await handleSignInSuccess(responseBody['userData']);
        }
        return await Utils().runWhenLoginSignupDone();
      } else {
        throw res.body;
      }
    } catch (e) {
      debugPrint('Error in loginSignUpUserApi: $e');
      rethrow;
    }
  }

  Future<void> handleSignUpSuccess(Map<String, String> userData) async {
    await isar.writeTxn(() async {
      int? tenantId;
      if (userData['tenantId'] != null && userData['tenantId']!.isNotEmpty) {
        tenantId = int.tryParse(userData['tenantId']!);
      }
      await isar.userCollections.put(UserCollection(
        tenantId: tenantId?.toString() ?? '',
        userEmail: userData['userEmail'] ?? '',
        userCompanyCode: userData['userCompanyCode'] ?? '',
        userEmployeeCode: userData['userEmployeeCode'] ?? '',
        userFirstName: userData['userFirstName'] ?? '',
        userUID: firebaseAuth.currentUser!.uid,
        userLastName: userData['userLastName'] ?? '',
        userMobileNumber: userData['userMobileNumber'] ?? '',
        userMiddleName: userData['userMiddleName'] ?? '',
        userIsManager: userData['userIsManager'] == 'true',
        managerName: userData['managerName'] ?? '',
        userBankAccountNumber: userData['userBankAccountNumber'] ?? "",
        userBankName: userData['userBankName'] ?? "",
        userDepartment: userData['userDepartment'] ?? "",
        userDesignation: userData['userDesignation'] ?? "",
        userUAN: userData['userUAN'] ?? "",
        leaveBalance: int.tryParse(userData['leaveBalance'] ?? "") ?? 0,
        userDateOfJoining: userData['userDateOfJoining'] != null
            ? DateTime.parse(userData['userDateOfJoining']!)
            : null,
        managerEmpCodeList: [],
        managingEmpsList: [],
      ));
    });

    await EmployeeConnect().addEmployeeApi(userData: userData);

    await FirebaseFirestore.instance
        .collection('userData')
        .doc(firebaseAuth.currentUser!.uid)
        .set({
      'userBankAccountNumber': userData['userBankAccountNumber'] ?? "",
      'userBankName': userData['userBankName'] ?? "",
      'userDepartment': userData['userDepartment'] ?? "",
      'userDesignation': userData['userDesignation'] ?? "",
      'userUAN': userData['userUAN'] ?? "",
      'leaveBalance': int.tryParse(userData['leaveBalance'] ?? "") ?? 0,
    }, SetOptions(merge: true));
    await FirebaseFirestore.instance
        .collection('employeesList')
        .doc(firebaseAuth.currentUser!.uid)
        .set({
      'tenantId': userData['tenantId'] ?? '',
      'userEmail': userData['userEmail'] ?? '',
      'userCompanyCode': userData['userCompanyCode'] ?? '',
      'userEmployeeCode': userData['userEmployeeCode'] ?? '',
      'userFirstName': userData['userFirstName'] ?? '',
      'userUID': firebaseAuth.currentUser!.uid,
      'userLastName': userData['userLastName'] ?? '',
      'userMobileNumber': userData['userMobileNumber'] ?? '',
      'userMiddleName': userData['userMiddleName'] ?? '',
      'userIsManager': userData['userIsManager'] == 'true',
      'managerName': userData['managerName'] ?? '',
      'userBankAccountNumber': userData['userBankAccountNumber'] ?? "",
      'userBankName': userData['userBankName'] ?? "",
      'userDepartment': userData['userDepartment'] ?? "",
      'userDesignation': userData['userDesignation'] ?? "",
      'userUAN': userData['userUAN'] ?? "",
      'leaveBalance': int.tryParse(userData['leaveBalance'] ?? "") ?? 0,
      'userDateOfJoining': userData['userDateOfJoining'] != null
          ? DateTime.parse(userData['userDateOfJoining']!)
          : null,
      'managerEmpCodeList': [],
      'managingEmpsList': [],
    }, SetOptions(merge: true));
  }

  Future<void> handleSignInSuccess(Map<String, dynamic> userData) async {
    await isar.writeTxn(() async {
      int? tenantId;
      if (userData['tenantId'] != null && userData['tenantId'].toString().isNotEmpty) {
        tenantId = int.tryParse(userData['tenantId'].toString());
      }

      await isar.userCollections.put(UserCollection(
        tenantId: tenantId?.toString() ?? '',
        userEmail: userData['userEmail']?.toString() ?? '',
        userCompanyCode: userData['userCompanyCode']?.toString() ?? '',
        userEmployeeCode: userData['userEmployeeCode']?.toString() ?? '',
        userFirstName: userData['userFirstName']?.toString() ?? '',
        userUID: firebaseAuth.currentUser!.uid,
        userLastName: userData['userLastName']?.toString() ?? '',
        userMobileNumber: userData['userMobileNumber']?.toString() ?? '',
        userMiddleName: userData['userMiddleName']?.toString() ?? '',
        userIsManager: userData['userIsManager'] == true,
        managerName: userData['managerName']?.toString() ?? '',
        userBankAccountNumber: userData['userBankAccountNumber']?.toString() ?? "",
        userBankName: userData['userBankName']?.toString() ?? "",
        userDepartment: userData['userDepartment']?.toString() ?? "",
        userDesignation: userData['userDesignation']?.toString() ?? "",
        userUAN: userData['userUAN']?.toString() ?? "",
        leaveBalance: userData['leaveBalance'] is int ? userData['leaveBalance'] : 0,
        userDateOfJoining: userData['userDateOfJoining'] != null
            ? DateTime.tryParse(userData['userDateOfJoining'].toString())
            : null,
        managerEmpCodeList: (userData['managerEmpCodeList'] as List<dynamic>?)?.cast<String>() ?? [],
        managingEmpsList: (userData['managingEmpsList'] as List<dynamic>?)?.cast<String>() ?? [],
      ));
    });

    await FirebaseFirestore.instance
        .collection('userData')
        .doc(firebaseAuth.currentUser!.uid)
        .set({
      'userBankAccountNumber': userData['userBankAccountNumber']?.toString() ?? "",
      'userBankName': userData['userBankName']?.toString() ?? "",
      'userDepartment': userData['userDepartment']?.toString() ?? "",
      'userDesignation': userData['userDesignation']?.toString() ?? "",
      'userUAN': userData['userUAN']?.toString() ?? "",
      'leaveBalance': userData['leaveBalance'] is int ? userData['leaveBalance'] : 0,
    }, SetOptions(merge: true));

    await FirebaseFirestore.instance
        .collection('employeesList')
        .doc(firebaseAuth.currentUser!.uid)
        .set({
      'tenantId': userData['tenantId']?.toString() ?? '',
      'userEmail': userData['userEmail']?.toString() ?? '',
      'userCompanyCode': userData['userCompanyCode']?.toString() ?? '',
      'userEmployeeCode': userData['userEmployeeCode']?.toString() ?? '',
      'userFirstName': userData['userFirstName']?.toString() ?? '',
      'userUID': firebaseAuth.currentUser!.uid,
      'userLastName': userData['userLastName']?.toString() ?? '',
      'userMobileNumber': userData['userMobileNumber']?.toString() ?? '',
      'userMiddleName': userData['userMiddleName']?.toString() ?? '',
      'userIsManager': userData['userIsManager'] == true,
      'managerName': userData['managerName']?.toString() ?? '',
      'userBankAccountNumber': userData['userBankAccountNumber']?.toString() ?? "",
      'userBankName': userData['userBankName']?.toString() ?? "",
      'userDepartment': userData['userDepartment']?.toString() ?? "",
      'userDesignation': userData['userDesignation']?.toString() ?? "",
      'userUAN': userData['userUAN']?.toString() ?? "",
      'leaveBalance': userData['leaveBalance'] is int ? userData['leaveBalance'] : 0,
      'userDateOfJoining': userData['userDateOfJoining'] != null
          ? DateTime.tryParse(userData['userDateOfJoining'].toString())
          : null,
      'managerEmpCodeList': (userData['managerEmpCodeList'] as List<dynamic>?)?.cast<String>() ?? [],
      'managingEmpsList': (userData['managingEmpsList'] as List<dynamic>?)?.cast<String>() ?? [],
    }, SetOptions(merge: true));
  }


  checkCompanyWithCodeApi({required String companyCode}) async {
    String apiUrl = '${Utils.apiUrl}/checkCompanyWithCode'; // Construct the API URL
    debugPrint('API URL: $apiUrl'); // Debug print for the API URL

    Response res = await post(
      apiUrl,
      {
        'companyCode': companyCode,
      },
      headers: await Utils().getHeaders(),
    );

    debugPrint('Response: $res'); // Debug print for the entire response object
    final responseBody = res.body as Map<String, dynamic>;
    if (res.statusCode != 200 || responseBody['message']!.toString().contains('No company found')) {
      return throw responseBody.toString();
    }
    Utils().showSnackBar(message: res.body['message']);
  }


  checkMobileNoAndEmailApi({
    required String companyCode,
    required String empCode,
    required String email,
    required String mobileNo,
  }) async {
    print('API URL: ${Utils.apiUrl}/checkBeforeRegister');
    Response res = await post(
      '${Utils.apiUrl}/checkBeforeRegister',
      {
        'userCompanyCode': companyCode,
        'userEmployeeCode': empCode,
        'userEmail': email,
        'userMobileNumber': mobileNo,
      },
      headers: await Utils().getHeaders(),
    );

    debugPrint('res.body | ${res.body}');
    if (res.statusCode != 200 ||
        res.body['message'].toString().contains('Data already exists')) {
      return throw res.body.toString();
    }
    Utils().showSnackBar(message: res.body['message']);
  }

  checkEmpWithCodeApi(
      {required String empCode, required String companyCode}) async {
    Response res = await post(
      '${Utils.apiUrl}/checkEmpWithCode',
      {
        'empCode': empCode,
        'companyCode': companyCode,
      },
      headers: await Utils().getHeaders(),
    );

    debugPrint('res.body | ${res.body}');
    if (res.statusCode != 200 ||
        res.body['message'].toString().contains('No employee found')) {
      return throw res.body.toString();
    }
    Utils().showSnackBar(message: res.body['message']);
  }

  updateUserApi(
      {required Map<String, String> updatedUserData,
      required bool shouldShowSnackBar}) async {
    Response res = await post(
        '${Utils.apiUrl}/updateUser',
        {
          'updatedUserData': updatedUserData,
        },
        headers: await Utils().getHeaders());

    debugPrint('update User Api api | res | ${res.statusCode}');
    debugPrint('update User Api api | res | ${res.body}');

    if (res.statusCode != 200) {
      return throw res.body.toString();
    }
    if (shouldShowSnackBar) {
      Utils().showSnackBar(message: res.body['message']);
    }
  }

  getAllUsersApi({required bool shouldShowSnackBar}) async {
    Response res = await post('${Utils.apiUrl1}/getAllUsers', {},
        headers: await Utils().getHeaders());

    debugPrint('getAllUsersApi api | res | ${res.statusCode}');
    debugPrint('getAllUsersApi | res | ${res.body}');

    if (res.statusCode != 200) {
      return throw res.body.toString();
    }
    List<UserCollection> users = [];
    for (Map<String, dynamic> userData in res.body['allUsers']) {
      users.add(UserCollection(
          tenantId: userData['tenantId'].toString(),
          userEmail: userData['userEmail'].toString(),
          userCompanyCode: userData['userCompanyCode'].toString(),
          userEmployeeCode: userData['userEmployeeCode'].toString(),
          userFirstName: userData['userFirstName'].toString(),
          userUID: userData['userUID'].toString(),
          userLastName: userData['userLastName'].toString(),
          userMobileNumber: userData['userMobileNumber'].toString(),
          userMiddleName: userData['userMiddleName'].toString(),
          userIsManager:
          bool.tryParse(userData['userIsManager'].toString()) ?? false,
          managerName: userData['managerName'] ?? "",
          userBankAccountNumber: userData['userBankAccountNumber'] ?? "",
          userBankName: userData['userBankName'] ?? "",
          userDepartment: userData['userDepartment'] ?? "",
          userDesignation: userData['userDesignation'] ?? "",
          userUAN: userData['userUAN'] ?? "",
          leaveBalance: 0,
          userDateOfJoining: userData['userDateOfJoining'] != null
              ? DateTime.parse(userData['userDateOfJoining'].toString())
              : null,
          managerEmpCodeList: [],
          managingEmpsList: []
      ));
    }
    await isar.writeTxn(() async {
      await isar.userCollections.putAll(users);
    });

    if (shouldShowSnackBar) {
      Utils().showSnackBar(message: res.body['message']);
    }
  }

}

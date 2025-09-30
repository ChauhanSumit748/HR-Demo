import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hr_demo/Services/Apis/Auth/AuthConnect.dart';

import '../../Utils/Utils.dart';
import '../../main.dart';

class SignupController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final confirmPasswordCtrl = TextEditingController();
  final fNameCtrl = TextEditingController();
  final mNameCtrl = TextEditingController();
  final lNameCtrl = TextEditingController();
  final mobileNoCtrl = TextEditingController();
  final empCodeCtrl = TextEditingController();
  final companyCodeCtrl = TextEditingController();
  final managerNameCtrl = TextEditingController();

  bool isLoading = false;
  String? userEmail;

  bool isCompanyValid = false;
  bool isEmpCodeValid = false;
  bool isMobileNoValid = false;
  bool isEmailValid = false;
  bool isManagerNameValid = false;

  SignupController({this.userEmail});

  // bool get isSignUpEnabled => isCompanyValid && isEmpCodeValid;

  Future<void> checkCompanyWithCodeClickHandler() async {
    isLoading = true;
    update();

    try {
      await AuthConnect().checkCompanyWithCodeApi(companyCode: companyCodeCtrl.text.trim());
      isCompanyValid = true;
      isEmpCodeValid = false;
    } catch (e) {
      isCompanyValid = false;
      isEmpCodeValid = false;
      Utils().showSnackBar(message: e.toString());
    } finally {
      isLoading = false;
      update();
    }
  }


  Future<void> checkEmpWithCodeClickHandler() async {
    try {
      isLoading = true;
      update();
      await AuthConnect().checkEmpWithCodeApi(
          empCode: empCodeCtrl.text.trim(),
          companyCode: companyCodeCtrl.text.trim());

      isEmpCodeValid = true;
      isLoading = false;
      update();
    } catch (e) {
      isLoading = false;
      isEmpCodeValid = false;
      update();
      Utils().showSnackBar(message: e.toString());
    }
  }

  // Future<void> checkMobileNoAndEmail() async {
  //   try {
  //     isLoading = true;
  //     update();
  //
  //     await AuthConnect().checkMobileNoAndEmailApi(
  //       mobileNo: mobileNoCtrl.text.trim(),
  //       email: emailCtrl.text.trim(),
  //       companyCode: companyCodeCtrl.text.trim(), // Add companyCode
  //       empCode: empCodeCtrl.text.trim(),
  //     );
  //
  //     isMobileNoValid = true;
  //     isEmailValid = true;
  //     isLoading = false;
  //     update();
  //   } catch (e) {
  //     isLoading = false;
  //     isMobileNoValid = false;
  //     isEmailValid = false;
  //     update();
  //     Utils().showSnackBar(message: e.toString());
  //   }
  // }

  onSignUpButtonPress() async {
    if (!formKey.currentState!.validate()) {
      Utils().showSnackBar(
        message: 'Required details must be filled to go forward!',
      );
      return;
    }

    if (!isCompanyValid || !isEmpCodeValid) {
      Utils().showSnackBar(
        message: 'Company code or employee code is not valid!',
      );
      return;
    }
    try {
      isLoading = true;
      update();

      await firebaseAuth.createUserWithEmailAndPassword(
        email: emailCtrl.text,
        password: passwordCtrl.text,
      );
      debugPrint('Sign up is done!');
      Map<String, String> userData = {
        'userCompanyCode': companyCodeCtrl.text.trim(),
        'userEmployeeCode': empCodeCtrl.text.trim(),
        'userFirstName': fNameCtrl.text.trim(),
        'userMiddleName': mNameCtrl.text.trim(),
        'userLastName': lNameCtrl.text.trim(),
        'userMobileNumber': mobileNoCtrl.text.trim(),
        'userEmail': emailCtrl.text.trim(),
        'managerName': managerNameCtrl.text.trim(),
        'tenantId': firebaseAuth.tenantId.toString().trim(),
        'userIsManager': false.toString(),
        'userUID': firebaseAuth.currentUser!.uid,
      };
      await AuthConnect().loginSignUpUserApi(
        userData: userData,
        isSignUp: true,
      );
      isLoading = false;
      update();
    } on FirebaseAuthException catch (e) {
      isLoading = false;
      update();
      debugPrint('Firebase Auth Exception: ${e.message}');
      Utils().showSnackBar(message: e.message.toString());
    }
  }

  @override
  void onInit() {
    emailCtrl.text = userEmail ?? '';
    if (kDebugMode) {
      companyCodeCtrl.text = 'P0001';
      empCodeCtrl.text = 'P001';
      fNameCtrl.text = 'abc';
      mNameCtrl.text = 'abc';
      lNameCtrl.text = 'abc';
      mobileNoCtrl.text = '9377008214';
      emailCtrl.text = userEmail ?? 'deven.chavda@preeshe.com';
      passwordCtrl.text = 'Admin@123';
      confirmPasswordCtrl.text = 'Admin@123';
      managerNameCtrl.text = 'ManagerName';
    }
    update();
    companyCodeCtrl.addListener(() {
      if (isCompanyValid) {
        isCompanyValid = false;
        update();
      }
    });
    empCodeCtrl.addListener(() {
      if (isCompanyValid) {
        isCompanyValid = false;
        update();
      } else if (isEmpCodeValid) {
        isEmpCodeValid = false;
        isCompanyValid = false;
        update();
      }
    });
    // mobileNoCtrl.addListener(() {
    //   isMobileNoValid = false;
    //   update();
    // });
    // emailCtrl.addListener(() {
    //   isEmailValid = false;
    //   update();
    // });
    super.onInit();
  }

  @override
  void dispose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    confirmPasswordCtrl.dispose();
    fNameCtrl.dispose();
    mNameCtrl.dispose();
    lNameCtrl.dispose();
    mobileNoCtrl.dispose();
    empCodeCtrl.dispose();
    companyCodeCtrl.dispose();
    managerNameCtrl.dispose();
    super.dispose();
  }
}

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hr_demo/Utils/Utils.dart';
import 'package:hr_demo/main.dart';
import '../../Screens/Auth/SignupScreen.dart';
import '../../Services/Apis/Auth/AuthConnect.dart';

class LoginController extends GetxController {
  bool isLoading = false; bool showPassword = false;
  final formKey = GlobalKey<FormState>();

  final myEmailController = TextEditingController(),
      myPasswordController = TextEditingController();

  onLoginButtonPress() async {
    if (!formKey.currentState!.validate()) {
      Utils().showSnackBar(
          message: 'Required details must be filled to go forward!');
      return;
    }
    try {
      isLoading = true;
      update();
      await firebaseAuth.signInWithEmailAndPassword(
          email: myEmailController.text, password: myPasswordController.text);
      debugPrint('Sign in is done!');

      // Convert tenantId to int and add it to the userData map
      Map<String, String> userData = {
        'tenantId':
        int.tryParse(firebaseAuth.tenantId.toString())?.toString() ?? ""
      };
      await AuthConnect().loginSignUpUserApi(userData: userData, isSignUp: false);
      isLoading = false;
      update();
    } on FirebaseAuthException catch (e) {
      isLoading = false;
      update();
      debugPrint('exc signIn | ${e.message}');
      if (e.message.toString().contains('There is no user record') ||
          e.message.toString().contains('The user may have been deleted')) {
        await Navigator.push(
          navigatorKey.currentContext!,
          MaterialPageRoute(
            builder: (context) =>
                SignupScreen(userEmail: myEmailController.text),
          ),
        );
        return;
      } else if (e.message.toString().contains('The password is invalid') ||
          e.message.toString().contains('user does not have a password')) {
        if (!showPassword) {
          showPassword = true;
          if (!kDebugMode) {
            myPasswordController.clear();
          }
          update();
          Utils().showSnackBar(message: 'The password is invalid');
          return;
        }
      }
      Utils().showSnackBar(message: e.message.toString());
    }
  }

  void togglePasswordVisibility() {
    showPassword = !showPassword;
    update();
  }

  @override
  void onInit() {
    isLoading = false;
    if (kDebugMode) {
      myEmailController.text = 'kumawatsuresh6636@gmail.com';
      myPasswordController.text = 'Summer\$169';
    } else {
      myPasswordController.text = '';
    }
    update();
    super.onInit();
  }

  @override
  void dispose() {
    myEmailController.dispose();
    myPasswordController.dispose();
    isLoading = false;
    update();
    super.dispose();
  }
}

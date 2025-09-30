import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hr_demo/Controllers/Auth/SignupController.dart';
import 'package:hr_demo/Utils/MyWidgets/ShowLoadingScreen.dart';
import 'package:sizer/sizer.dart';
import 'LoginScreen.dart';

class SignupScreen extends StatelessWidget {
  final String? userEmail;

  const SignupScreen({super.key, this.userEmail});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GetBuilder<SignupController>(
        init: SignupController(userEmail: userEmail),
        builder: (controller) {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            child: controller.isLoading
                ? const ShowLoadingScreen()
                : Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.teal ,Colors.tealAccent],
                ),
              ),
              child: SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 5.w),
                      child: Form(
                        key: controller.formKey,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Create Account',
                              style: TextStyle(
                                fontSize: 24.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 4.h),
                            _buildTextFieldWithButton(
                              controller: controller.companyCodeCtrl,
                              hint: 'Company Code',
                              icon: Icons.business,
                              buttonText: 'Check',
                              onPressed: controller.checkCompanyWithCodeClickHandler,
                            ),
                            Text(
                              controller.isCompanyValid
                                  ? "Company code is valid!"
                                  : "Enter company code and click Check",
                              style: TextStyle(color: Colors.white70, fontSize: 12.sp),
                            ),
                            SizedBox(height: 2.h),
                            _buildTextFieldWithButton(
                              controller: controller.empCodeCtrl,
                              hint: 'Emp Code',
                              icon: Icons.business,
                              buttonText: 'Check',
                              onPressed: controller.checkEmpWithCodeClickHandler,
                            ),
                            Text(
                              controller.isEmpCodeValid
                                  ? "Emp code is valid!"
                                  : "Enter Emp code and click Check",
                              style: TextStyle(color: Colors.white70, fontSize: 12.sp),
                            ),
                            SizedBox(height: 1.h,),
                            _buildTextField(
                              controller: controller.fNameCtrl,
                              hint: 'First Name',
                              icon: Icons.person,
                            ),
                            _buildTextField(
                              controller: controller.mNameCtrl,
                              hint: 'Middle Name',
                              icon: Icons.person_outline,
                            ),
                            _buildTextField(
                              controller: controller.lNameCtrl,
                              hint: 'Last Name',
                              icon: Icons.person,
                            ),
                            _buildTextField(
                              controller: controller.mobileNoCtrl,
                              hint: 'Mobile No.',
                              icon: Icons.phone,
                            ),
                            _buildTextField(
                              controller: controller.managerNameCtrl,
                              hint: 'Manager Name',
                              icon: Icons.supervisor_account,
                            ),
                            _buildTextField(
                              controller: controller.emailCtrl,
                              hint: 'Email',
                              icon: Icons.email,
                            ),
                            PasswordField(
                              controller: controller.passwordCtrl,
                              hint: 'Password',
                            ),
                            PasswordField(
                              controller: controller.confirmPasswordCtrl,
                              hint: 'Re-enter Password',
                            ),
                            SizedBox(height: 2.h),
                            ElevatedButton(
                              onPressed: controller.isCompanyValid
                                  ? controller.onSignUpButtonPress
                                  : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFF4facfe),
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: Colors.grey,
                                disabledForegroundColor: Colors.white70,
                                padding: EdgeInsets.symmetric(vertical: 2.h),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                              child: Text(
                                'Sign Up',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            SizedBox(height: 2.h),
                            TextButton(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) =>  LoginScreen()),
                              ),
                              child: Text(
                                'Already have an account? Login',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(30),
      ),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: const Color(0xFF4facfe)),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'This field is required';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildTextFieldWithButton({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required String buttonText,
    required VoidCallback onPressed,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 1.h),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              controller: controller,
              decoration: InputDecoration(
                hintText: hint,
                prefixIcon: Icon(icon, color: const Color(0xFF4facfe)),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'This field is required';
                }
                return null;
              },
            ),
          ),
          Container(
            margin: EdgeInsets.only(right: 1.w),
            child: ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4facfe),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
              ),
              child: Text(buttonText),
            ),
          ),
        ],
      ),
    );
  }
}

class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;

  const PasswordField({
    Key? key,
    required this.controller,
    required this.hint,
  }) : super(key: key);

  @override
  _PasswordFieldState createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(30),
      ),
      child: TextFormField(
        controller: widget.controller,
        obscureText: _obscureText,
        decoration: InputDecoration(
          hintText: widget.hint,
          prefixIcon: const Icon(Icons.lock, color: Color(0xFF4facfe)),
          suffixIcon: IconButton(
            icon: Icon(
              _obscureText ? Icons.visibility : Icons.visibility_off,
              color: const Color(0xFF4facfe),
            ),
            onPressed: () {
              setState(() {
                _obscureText = !_obscureText;
              });
            },
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'This field is required';
          }
          return null;
        },
      ),
    );
  }
}
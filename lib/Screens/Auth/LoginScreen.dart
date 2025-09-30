  // The user requested to use the color 0xFF4facfe and the 'Work Sans' font,
  // and enhance the design. Since Google Fonts cannot be directly imported in
  // this isolated file, 'fontFamily: WorkSans' is added to text styles,
  // assuming the font is available via the app's ThemeData.

  import 'package:flutter/material.dart';
  import 'package:get/get.dart';
  import 'package:hr_demo/Controllers/Auth/LoginController.dart';
  import 'package:hr_demo/Utils/MyWidgets/ShowLoadingScreen.dart';
  import 'package:sizer/sizer.dart';


  class LoginScreen extends StatelessWidget {
    // Define the requested primary color
    static const Color primaryBlue = Color(0xFF4facfe);

    // A dark text color for better contrast
    static const Color primaryTextColor = Color(0xFF1E1E1E);

    LoginScreen({super.key});

    @override
    Widget build(BuildContext context) {
      return GetBuilder<LoginController>(
        init: LoginController(),
        builder: (controller) {
          // Assume context is wrapped in Sizer or use a fixed 100% width for responsiveness
          double screenWidth = MediaQuery.of(context).size.width;

          return Scaffold(
            backgroundColor: Colors.white,
            body: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: controller.isLoading
                  ? const ShowLoadingScreen(name: 'login')
                  : SafeArea(
                child: Center(
                  // Use SingleChildScrollView to prevent overflow on small devices/keyboards
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
                    child: Container(
                      // Optional: Limit maximum width for tablet/desktop views
                      constraints: const BoxConstraints(maxWidth: 400),
                      child: Form(
                        key: controller.formKey,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Logo - Updated to use the new primaryBlue and a clean design
                            // Center(
                            //   child: Container(
                            //     height: 70,
                            //     width: 70,
                            //     decoration: BoxDecoration(
                            //       color: primaryBlue,
                            //       borderRadius: BorderRadius.circular(16),
                            //       boxShadow: [
                            //         BoxShadow(
                            //           color: primaryBlue.withOpacity(0.5),
                            //           blurRadius: 10,
                            //           offset: const Offset(0, 4),
                            //         ),
                            //       ],
                            //     ),
                            //     child: const Center(
                            //       child: Text(
                            //         'F',
                            //         style: TextStyle(
                            //           fontSize: 36,
                            //           fontWeight: FontWeight.w900,
                            //           color: Colors.white,
                            //           fontFamily: 'WorkSans',
                            //           letterSpacing: 0.5,
                            //         ),
                            //       ),
                            //     ),
                            //   ),
                            // ),
                            // const SizedBox(height: 40),

                            // Title
                            Text(
                              'Login',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: primaryTextColor,
                                fontFamily: 'WorkSans',
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Subtitle/Description
                            Text(
                              'Welcome back! Please enter your credentials to continue.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                                fontFamily: 'WorkSans',
                              ),
                            ),

                            const SizedBox(height: 40),

                            // Email Field
                            _buildTextField(
                              context: context,
                              controller: controller.myEmailController,
                              label: 'Email Address',
                              hintText: 'johndoe@mail.com',
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Email address is required';
                                }
                                return null;
                              },
                              keyboardType: TextInputType.emailAddress,
                            ),

                            const SizedBox(height: 24),

                            // Password Field
                            _buildTextField(
                              context: context,
                              controller: controller.myPasswordController,
                              label: 'Password',
                              hintText: 'Enter your secure password',
                              isPassword: true,
                              obscureText: !controller.showPassword,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  controller.showPassword
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                  color: Colors.grey[500],
                                ),
                                onPressed: controller.togglePasswordVisibility,
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Password is required';
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 40),

                            // Login Button - Primary color used here
                            ElevatedButton(
                              onPressed: controller.onLoginButtonPress,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryBlue, // Use the vibrant blue
                                elevation: 8, // Added elevation for depth
                                shadowColor: primaryBlue.withOpacity(0.4),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                minimumSize: Size(screenWidth * 0.8, 56),
                              ),
                              child: const Text(
                                'Login Securely',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'WorkSans',
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),

                            const SizedBox(height: 32),

                            // Animated Text Widget
                            const AnimatedTextWidget(),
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
      );
    }

    // Helper method to build stylish text fields
    Widget _buildTextField({
      required BuildContext context,
      required TextEditingController controller,
      required String label,
      required String hintText,
      required String? Function(String?) validator,
      TextInputType keyboardType = TextInputType.text,
      bool isPassword = false,
      bool obscureText = false,
      Widget? suffixIcon,
    }) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: primaryTextColor,
              fontFamily: 'WorkSans',
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            obscureText: obscureText,
            cursorColor: primaryBlue,
            style: TextStyle(
              color: primaryTextColor,
              fontFamily: 'WorkSans',
              fontSize: 16,
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: TextStyle(
                color: Colors.grey[400],
                fontFamily: 'WorkSans',
              ),
              filled: true,
              fillColor: Colors.grey[50], // Very light background
              contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey[200]!, width: 1.0),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey[200]!, width: 1.0),
              ),
              // Focused border uses the new primary color
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: primaryBlue, width: 2.0),
              ),
              errorBorder:   OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.red, width: 1.0),
              ),
              focusedErrorBorder:   OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.red, width: 2.0),
              ),
              suffixIcon: suffixIcon,
            ),
            validator: validator,
          ),
        ],
      );
    }
  }

  // Keep the AnimatedTextWidget and update its text styles

  class AnimatedTextWidget extends StatefulWidget {
    const AnimatedTextWidget({super.key});

    @override
    _AnimatedTextWidgetState createState() => _AnimatedTextWidgetState();
  }

  class _AnimatedTextWidgetState extends State<AnimatedTextWidget> {
    bool showLoveEmoji = false;

    @override
    void initState() {
      super.initState();
      // Start animation after a delay
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            showLoveEmoji = true;
          });
        }
      });
    }

    @override
    Widget build(BuildContext context) {
      // Define the style for the animated text
      final baseStyle = DefaultTextStyle.of(context).style.copyWith(
        fontWeight: FontWeight.w500,
        fontSize: 13,
        color: Colors.grey[600],
        height: 1.4,
        fontFamily: 'WorkSans',
      );

      return AnimatedSwitcher(
        duration: const Duration(seconds: 1),
        child: showLoveEmoji
            ? Container(
          key: const ValueKey<bool>(true),
          alignment: Alignment.center,
          padding: const EdgeInsets.only(bottom: 10),
          child: RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              text: 'This Application is built for Preeshe \nBy with ',
              style: baseStyle,
              children: <TextSpan>[
                TextSpan(
                  text: '❤️', // Emoji for love
                  style: baseStyle.copyWith(
                    fontSize: 16.0,
                    color: Colors.red, // Highlight the heart
                  ),
                ),
                TextSpan(
                  text:
                  ' from Preeshe. By logging into this application, you are declaring that you are an active employee of Preeshe.',
                  style: baseStyle,
                ),
              ],
            ),
          ),
        )
            : const SizedBox(key: ValueKey<bool>(false)), // Hidden text before animation
      );
    }
  }

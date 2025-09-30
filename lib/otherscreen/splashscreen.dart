import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hr_demo/Screens/Auth/LoginScreen.dart';
import 'package:hr_demo/Screens/BottomNavScreen.dart';

import '../main.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Simulate a delay and navigate to the appropriate screen
    Timer(const Duration(seconds: 3), () {
      _navigateToScreen();
    });
  }

  void _navigateToScreen() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) {
        // Check if the user is logged in or not
        // If logged in, return BottomNavScreen(), else return LoginScreen()
        return firebaseAuth.currentUser == null
            ?  LoginScreen()
            : const BottomNavScreen();
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Image.asset(
          'lib/assets/preeshelogo.png', // Replace with your logo path
          width: 300, // Set the width to your desired size
          height: 300, // Set the height to your desired size
        ),
      ),
    );
  }
}

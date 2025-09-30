import 'package:flutter/material.dart';

class MyWidgets {
  getOutlinedButton({required onPressed, required String title}) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: const Color(0xFF2989bf), // Set the button background color
      ),
      child: FittedBox(
        child: Text(
          title,
          textScaleFactor: 1.3,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

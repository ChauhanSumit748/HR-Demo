import 'package:flutter/material.dart';

class ShowLoadingScreen extends StatelessWidget {
  final String? name;

  const ShowLoadingScreen({super.key, this.name});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Please wait! ${name ?? ''}',
                textScaleFactor: 1.5,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const CircularProgressIndicator()
          ],
        ),
      ),
    );
  }
}

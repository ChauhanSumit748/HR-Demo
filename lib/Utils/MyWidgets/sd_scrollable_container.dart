import 'package:flutter/material.dart';
import 'package:hr_demo/Utils/MyWidgets/sd_container.dart';

class SDScrollableContainer extends StatelessWidget {
  const SDScrollableContainer({
    Key? key,
    required this.screen,
  }) : super(key: key);

  final Widget screen;

  @override
  Widget build(BuildContext context) {
    return SDContainer(
      screen: SingleChildScrollView(child: screen),
    );
  }
}

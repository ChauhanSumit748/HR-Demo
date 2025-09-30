import 'package:flutter/material.dart';

class SDContainer extends StatelessWidget {
  const SDContainer({
    Key? key,
    required this.screen,
  }) : super(key: key);

  final Widget screen;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 15, right: 15),
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height,
      decoration: const BoxDecoration(
        // borderRadius: BorderRadius.only(
        //   bottomLeft: Radius.circular(47),
        //   bottomRight: Radius.circular(47),
        // ),
        color: Colors.white,
        // image: DecorationImage(
        //   image: AssetImage("assets/bg.png"),
        //   fit: BoxFit.cover,
        // ),
      ),
      child: screen,
    );
  }
}

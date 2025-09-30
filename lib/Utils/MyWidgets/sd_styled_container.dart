import 'package:flutter/material.dart';

final linearGradient = LinearGradient(
  // Where the linear gradient begins and ends
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  // Add one stop for each color. Stops should increase from 0 to 1
  stops: const [0.0, 1.0],
  colors: [
    // Colors are easy thanks to Flutter's Colors class.
    const Color(0xffCFCFCF).withOpacity(0.22),
    const Color(0xffDFBAD7).withOpacity(0.22)
  ],
);

final filterGradient = LinearGradient(
  // Where the linear gradient begins and ends
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  // Add one stop for each color. Stops should increase from 0 to 1
  stops: const [0.0, 1.0],
  colors: [
    // Colors are easy thanks to Flutter's Colors class.
    const Color(0xffCFCFCF).withOpacity(0.62),
    const Color(0xffDFBAD7).withOpacity(0.62)
  ],
);

class SDStyledContainer extends StatelessWidget {
  const SDStyledContainer({
    Key? key,
    required this.child,
  }) : super(key: key);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(
          Radius.circular(10),
        ),
        // Box decoration takes a gradient
        gradient: linearGradient,
      ),
      child: child,
    );
  }
}

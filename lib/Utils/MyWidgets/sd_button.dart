import 'package:flutter/material.dart';

class SDButton extends StatelessWidget {
  const SDButton({Key? key, required this.label, required this.onPressed})
      : super(key: key);

  final String label;
  final void Function() onPressed;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.only(top: 18, bottom: 18),
        backgroundColor: const Color(0xff494444),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label,
              style: const TextStyle(
                height: 1.2,
                color: Color(0xffFFFFFF),
                fontSize: 16.0,
                fontWeight: FontWeight.w600,
              )),
        ],
      ),
    );
  }
}

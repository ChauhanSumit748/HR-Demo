import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:hr_demo/Utils/MyWidgets/sd_styled_container.dart';

class SDEmailInput extends StatelessWidget {
  const SDEmailInput({
    Key? key,
    required this.label,
    required this.controller,
  }) : super(key: key);

  final String label;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return SDStyledContainer(
        child: Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: _input(label, controller),
    ));
  }

  TextFormField _input(label, controller) {
    return TextFormField(
      key: Key(label.toLowerCase()),
      controller: controller,
      keyboardType: TextInputType.emailAddress,
      cursorColor: const Color(0xff464646),
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.all(18),
        isDense: false,
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(10),
          ),
          borderSide: BorderSide.none,
        ),
        hintText: label,
        hintStyle: const TextStyle(
          height: 1.2,
          color: Color(0xff464646),
          fontSize: 16.0,
          fontWeight: FontWeight.w500,
        ),
        focusColor: const Color(0xff161515),
      ),

      autovalidateMode: AutovalidateMode.onUserInteraction,
      // onChanged: (value) => _validateEmail(emailCtrl.text),
      // The validator receives the text that the user has entered.
      validator: (value) {
        if (value == null || value.isEmpty || !EmailValidator.validate(value)) {
          return 'Please enter valid email id';
        }
        return null;
      },
    );
  }
}

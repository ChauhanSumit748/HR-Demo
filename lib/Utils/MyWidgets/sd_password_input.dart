import 'package:flutter/material.dart';
import 'package:hr_demo/Utils/MyWidgets/sd_styled_container.dart';

class SDPasswordInput extends StatefulWidget {
  const SDPasswordInput(
      {Key? key,
      required this.label,
      required this.controller,
      required this.validator})
      : super(key: key);

  final String label;
  final TextEditingController controller;
  final Function(String?) validator;

  @override
  State<SDPasswordInput> createState() => _SDPasswordInputState();
}

class _SDPasswordInputState extends State<SDPasswordInput> {
  bool _isHidden = true;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    _focusNode.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SDStyledContainer(
      child: _input(widget.label, widget.controller),
    );
  }

  TextFormField _input(label, controller) {
    return TextFormField(
      key: Key(label),
      controller: controller,
      focusNode: _focusNode,
      obscureText: _isHidden,
      keyboardType: TextInputType.text,
      cursorColor: const Color(0xff464646),
      decoration: InputDecoration(
          contentPadding: const EdgeInsets.all(18),
          isDense: false,
          border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(
                Radius.circular(10),
              ),
              borderSide: BorderSide.none),
          hintText: label,
          hintStyle: const TextStyle(
            height: 1.2,
            color: Color(0xff464646),
            fontSize: 16.0,
            fontWeight: FontWeight.w500,
          ),
          focusColor: const Color(0xff161515),
          suffixIcon: InkWell(
            // padding: EdgeInsets.zero,
            onTap: _togglePasswordView,

            /// This is Magical Function
            child: Icon(
              _isHidden
                  ?

                  /// CHeck Show & Hide.
                  Icons.visibility
                  : Icons.visibility_off,
              size: 24,
              color: _focusNode.hasFocus
                  ? const Color(0xff161515)
                  : const Color(0xFFAAAAAA),
            ),
          )),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (value) {
        return widget.validator(value);
      },
    );
  }

  _togglePasswordView() {
    setState(() {
      _isHidden = !_isHidden;
    });
  }
}

import 'package:flutter/material.dart';
import 'package:hr_demo/Utils/MyWidgets/sd_styled_container.dart';

class SelectionItem {
  String key;
  String value;

  SelectionItem(this.key, this.value);
}

class DropdownInput extends StatelessWidget {
  const DropdownInput({
    Key? key,
    required this.label,
    required this.items,
    required this.controller,
    required this.onSelect,
  }) : super(key: key);

  final String label;
  final List<SelectionItem> items;
  final Function(SelectionItem) onSelect;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return SDStyledContainer(
        child: Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: _input(label),
    ));
  }

  Autocomplete<SelectionItem> _input(label) {
    return Autocomplete<SelectionItem>(
      displayStringForOption: (option) => option.key,
      fieldViewBuilder: (BuildContext context,
          TextEditingController fieldTextEditingController,
          FocusNode fieldFocusNode,
          VoidCallback onFieldSubmitted) {
        return TextFormField(
          key: Key(label),
          controller: fieldTextEditingController,
          focusNode: fieldFocusNode,
          keyboardType: TextInputType.text,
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
        );
      },
      optionsBuilder: (TextEditingValue textEditingValue) {
        if (textEditingValue.text == '') {
          return const Iterable<SelectionItem>.empty();
        }
        return items.where((SelectionItem option) {
          return option.key
              .toLowerCase()
              .contains(textEditingValue.text.toLowerCase());
        });
      },
      onSelected: (item) {
        onSelect(item);
      },
    );
  }
}

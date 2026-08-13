import 'package:flutter/material.dart';

class PreferenceMenu extends StatelessWidget {
  const PreferenceMenu({
    super.key,
    required this.value,
    required this.onValueChanged,
    required this.options,
    required this.label,
  });

  final String value;
  final ValueChanged<String> onValueChanged;
  final List<String> options;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          DropdownButton<String>(
            value: value,
            underline: SizedBox(), // saca la línea de abajo
            items: options
                .map(
                  (option) =>
                      DropdownMenuItem(value: option, child: Text(option)),
                )
                .toList(),
            onChanged: (newValue) {
              if (newValue != null) {
                onValueChanged(newValue);
              }
            },
          ),
        ],
      ),
    );
  }
}

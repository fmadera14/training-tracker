import 'package:flutter/material.dart';

class PreferencesCard extends StatelessWidget {
  const PreferencesCard({
    super.key,
    required this.weightUnit,
    required this.onWeightUnitChanged,
    required this.theme,
    required this.onThemeChanged,
  });

  final String weightUnit;
  final ValueChanged<String> onWeightUnitChanged;

  final String theme;
  final ValueChanged<String> onThemeChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12),
      child: Card(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: Text('Preferences')),
            PreferenceMenu(
              value: weightUnit,
              onValueChanged: onWeightUnitChanged,
              options: ["kg", "lb"],
              label: "Weight unit",
            ),
            PreferenceMenu(
              value: theme,
              onValueChanged: onThemeChanged,
              options: ["Dark", "Light", "System"],
              label: "Theme",
            ),
          ],
        ),
      ),
    );
  }
}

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

import 'package:flutter/material.dart';
import '../components/preference_menu.dart';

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

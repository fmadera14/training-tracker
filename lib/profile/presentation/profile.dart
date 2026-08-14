import 'package:flutter/material.dart';
import 'package:training_tracker/components/app_bar_component.dart';
import 'package:training_tracker/main.dart';
import '../components/account_card.dart';
import '../components/change_password_card.dart';
import '../components/preferences_card.dart';
import '../components/sign_out_button.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  final String email = "usuario@mail.com";
  String displayName = "username";
  String weightUnit = "kg";
  String theme =
      "${themeToString(themeNotifier.value)[0].toUpperCase()}"
      "${themeToString(themeNotifier.value).substring(1)}";
  String password = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarComponent(title: "Profile", subTitle: email),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AccountCard(
              displayName: displayName,
              onSave: (newName) => setState(() {
                displayName = newName;
              }),
            ),
            SizedBox(height: 10),
            PreferencesCard(
              weightUnit: weightUnit,
              onWeightUnitChanged: (newUnit) => setState(() {
                weightUnit = newUnit;
              }),
              theme: theme,
              onThemeChanged: (newTheme) {
                setState(() => theme = newTheme);

                final mode = switch (newTheme) {
                  "Light" => ThemeMode.light,
                  "Dark" => ThemeMode.dark,
                  _ => ThemeMode.system,
                };

                setThemeMode(mode);
              },
            ),
            SizedBox(height: 10),
            ChangePasswordCard(
              onSave: (newPassword) => setState(() {
                password = newPassword;
              }),
            ),
            SignOutButton(),
          ],
        ),
      ),
    );
  }
}

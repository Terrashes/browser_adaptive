import 'package:flutter/material.dart';

const _green = Color(0xFF2DC76B);
const _darkGreen = Color(0xFF206641);

/// Keep the smaller dialogs inside the width of the recipe form.
BoxConstraints recipeDialogConstraints(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  final width = size.width > size.height ? size.width / 2 : size.width;
  return BoxConstraints(maxWidth: width.clamp(0.0, 394.0));
}

/// The catalog and the two dialogs share the same colors and buttons.
final appTheme = ThemeData(
  colorScheme: const ColorScheme.light(
    primary: _green,
    onPrimary: Color(0xFF103E26),
    secondary: _darkGreen,
    surface: Colors.white,
    onSurface: Color(0xFF1D1D1D),
  ),
  scaffoldBackgroundColor: const Color(0xFFEDEDED),
  dialogTheme: const DialogThemeData(
    insetPadding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(4.0)),
    ),
    titleTextStyle: TextStyle(
      color: Colors.black,
      fontSize: 16.0,
      fontWeight: FontWeight.w500,
    ),
  ),
  inputDecorationTheme: const InputDecorationThemeData(
    filled: true,
    fillColor: Color(0xFFEDEDED),
    labelStyle: TextStyle(color: _darkGreen),
    floatingLabelBehavior: FloatingLabelBehavior.always,
    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    enabledBorder: UnderlineInputBorder(
      borderSide: BorderSide(color: _darkGreen),
    ),
    focusedBorder: UnderlineInputBorder(
      borderSide: BorderSide(color: _darkGreen, width: 2),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(232, 48),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: _darkGreen,
      side: const BorderSide(color: _darkGreen, width: 2),
      minimumSize: const Size(232, 48),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    ),
  ),
  textTheme: const TextTheme(
    titleMedium: TextStyle(
      fontSize: 22,
      height: 1.1,
      fontWeight: FontWeight.w600,
    ),
    bodyMedium: TextStyle(fontSize: 16),
  ),
);

import 'package:flutter/material.dart';
import 'colours.dart'; // Your Colours class

class AppTextStyles {
  static TextStyle appLogo(BuildContext context) => TextStyle(
    fontSize: 50,
    fontWeight: FontWeight.bold,
    letterSpacing: 1.2,
    color: Colours.textSecondaryDark,
  );

  static TextStyle headline(BuildContext context) => TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.5,
    color: Colours.backgroundDark,
  );

  static TextStyle title(BuildContext context) => TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.4,
    color: Colours.backgroundDark,
  );

  static TextStyle subtitle(BuildContext context) => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: Colours.backgroundDark,
  );

  static TextStyle body(BuildContext context) => TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: Colours.backgroundDark,
  );

  static TextStyle caption(BuildContext context) => TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color:
        Theme.of(context).brightness == Brightness.light
            ? Colours.primaryGreen
            : Colours.textPrimaryDark,
  );

  static TextStyle button(BuildContext context) => TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: Colours.textPrimaryLight,
  );

  static TextStyle priceTag(BuildContext context) => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color:
        Theme.of(context).brightness == Brightness.light
            ? Colours.primaryGreen
            : Colours.textPrimaryDark,
  );
  static TextStyle linkText(BuildContext context) => TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    decoration: TextDecoration.underline,
    color:
        Theme.of(context).brightness == Brightness.light
            ? Colours.primaryGreen
            : Colours.textPrimaryDark,
  );
}

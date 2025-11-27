import 'package:flutter/material.dart';
import '../utils/core_utils.dart';

class Colours {
  // Primary WhatsApp-style green
  static const Color primaryGreen = Color(
    0xff075E54,
  ); // WhatsApp's signature green

  // Accent green (used for buttons, highlights)
  static const Color accentGreen = Color(
    0xff25D366,
  ); // WhatsApp's floating action button green

  // Backgrounds and surfaces
  static const Color backgroundWhite = Color(0xffffffff);
  static const Color backgroundLightGrey = Color(0xfff0f0f0);
  static const Color backgroundDark = Color(0xff121212);

  // Text colors
  static const Color textPrimaryDark = Color(0xff000000);
  static const Color textSecondaryDark = Color(0xff4f4f4f);
  static const Color textPrimaryLight = Color(0xffffffff);
  static const Color textSecondaryLight = Color(0xffcccccc);

  // Status and QR highlights
  static const Color qrHighlight = Color(
    0xff128C7E,
  ); // WhatsApp QR screen green
  static const Color successGreen = Color(
    0xff34B7F1,
  ); // WhatsApp chat bubble blue

  // Error and warning
  static const Color errorRed = Color(0xffd32f2f);
  static const Color warningYellow = Color(0xffffc107);

  // Adaptive text color based on theme
  static Color adaptiveTextColour(BuildContext context) =>
      CoreUtils.adaptiveColour(
        context,
        lightModeColour: textPrimaryDark,
        darkModeColour: textPrimaryLight,
      );
}

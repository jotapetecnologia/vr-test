import 'package:flutter/painting.dart';

sealed class AppColors {
  static const Color primary = Color(0xFFFF7200);
  static const Color primaryDark = Color(0xFFE55A2B);
  static const Color secondary = Color(0xFF4D4D4D);

  // Text field colors
  static const Color textFieldBackground = Color(0xFFFFF0E6);
  static const Color textFieldHint = Color(0xFFB8860B);

  // Status colors
  static const Color statusAwaiting = Color(0xFFFFD42E);
  static const Color statusSuccess = Color(0xFF008F4C);
  static const Color statusError = Color(0xFFE8100A);
}

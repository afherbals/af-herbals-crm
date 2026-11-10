import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const bg = Color(0xFF0F1117);
  static const bg2 = Color(0xFF151923);
  static const card = Color(0xFF1B2030);
  static const border = Color(0xFF262C3D);
  static const accent = Color(0xFF00D4AA);
  static const blue = Color(0xFF4A9EFF);
  static const amber = Color(0xFFFFB84A);
  static const purple = Color(0xFFA78BFA);
  static const red = Color(0xFFFF4757);
  static const text = Color(0xFFE8ECF4);
  static const text2 = Color(0xFF9AA3B8);
  static const text3 = Color(0xFF5E687F);

  static Color status(String s) {
    switch (s) {
      case 'Delivered':
        return accent;
      case 'In Transit':
        return blue;
      case 'Confirmed':
        return purple;
      case 'Cancelled':
        return red;
      default:
        return amber; // Pending
    }
  }
}

ThemeData buildTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.accent,
      secondary: AppColors.blue,
      surface: AppColors.bg2,
      error: AppColors.red,
    ),
    textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
      bodyColor: AppColors.text,
      displayColor: AppColors.text,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    bottomSheetTheme: const BottomSheetThemeData(constraints: BoxConstraints(maxWidth: 640)),
  );
}

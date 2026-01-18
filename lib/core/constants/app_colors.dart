import 'package:flutter/material.dart';

class AppColors {
  // Posha Brand Colors
  static const Color primaryYellow = Color(0xFFFFBD00);
  static const Color creamBackground = Color(0xFFFFFBF7);
  static const Color softBeige = Color(0xFFF1ECE4);
  static const Color mutedSand = Color(0xFFEDE8DD);
  static const Color pureBlack = Color(0xFF000000);
  static const Color charcoal = Color(0xFF232222);
  
  // Additional UI Colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color grey100 = Color(0xFFF5F5F5);
  static const Color grey300 = Color(0xFFE0E0E0);
  static const Color grey500 = Color(0xFF9E9E9E);
  static const Color grey700 = Color(0xFF616161);
  static const Color grey900 = Color(0xFF212121);
  
  // Semantic Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFE53935);
  static const Color warning = Color(0xFFFFA726);
  static const Color info = Color(0xFF29B6F6);
  
  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFFFBD00), Color(0xFFFFA000)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFFFFFBF7), Color(0xFFF1ECE4)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

import 'package:flutter/material.dart';

class AppColors {
  // Sky Blue Gradient
  static const skyBlueGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF89CFF0),
      Color(0xFF6BB6D6),
      Color(0xFF4A9FD8),
      Color(0xFF5FB3E6),
    ],
    stops: [0.0, 0.35, 0.7, 1.0],
  );

  static const primary = Color(0xFF4A9FD8);
  static const textDark = Color(0xFF1A1A1A);
  static const textLight = Colors.white;
}
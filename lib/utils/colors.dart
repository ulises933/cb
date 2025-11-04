import 'package:flutter/material.dart';

class AppColors {
  // Colores principales
  static const Color primary = Color(0xFFE65100); // Naranja tostada
  static const Color secondary = Color(0xFFFF8F00);
  static const Color accent = Color(0xFFFFB74D);

  // Colores de fondo
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Color(0xFFFFFFFF);

  // Colores de texto
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textLight = Color(0xFFBDBDBD);

  // Colores de estado
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);

  // Colores adicionales
  static const Color border = Color(0xFFE0E0E0);
  static const Color shadow = Color(0x1A000000);

  // Gradientes
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, secondary],
  );

  // Sombras
  static const BoxShadow cardShadow = BoxShadow(
    color: shadow,
    blurRadius: 8,
    offset: Offset(0, 2),
  );

  static const BoxShadow buttonShadow = BoxShadow(
    color: shadow,
    blurRadius: 4,
    offset: Offset(0, 2),
  );

  // Listas de sombras para usar en boxShadow
  static const List<BoxShadow> cardShadows = [cardShadow];
  static const List<BoxShadow> buttonShadows = [buttonShadow];
}

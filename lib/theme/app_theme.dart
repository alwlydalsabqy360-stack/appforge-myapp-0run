import 'package:flutter/material.dart';

class AppColors {
  // درجات الأخضر الزمردي الراقية
  static const Color primaryGreen = Color(0xFF1B6B4A);
  static const Color deepEmerald = Color(0xFF0F4C35);
  static const Color mediumSage = Color(0xFF2E8B57);
  static const Color softMint = Color(0xFF52B788);

  // درجات الأخضر المائل إلى الأبيض الفاتح جداً
  static const Color mintWhiteBg = Color(0xFFF4FAF6);
  static const Color mintSurface = Color(0xFFEBF5EE);
  static const Color mintCard = Color(0xFFFFFFFF);
  static const Color mintBorder = Color(0xFFD6EADF);
  static const Color mintChip = Color(0xFFE1F2E8);

  // ألوان النصوص والحالات
  static const Color textDark = Color(0xFF132A1E);
  static const Color textMuted = Color(0xFF527162);
  static const Color fatAmber = Color(0xFFD97706);
  static const Color fatHighRed = Color(0xFFC0392B);
  static const Color proteinBlue = Color(0xFF2563EB);
  static const Color carbsTeal = Color(0xFF0D9488);
}

class AppTheme {
  static ThemeData get lightTheme {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primaryGreen,
        onPrimary: Colors.white,
        primaryContainer: AppColors.mintChip,
        onPrimaryContainer: AppColors.deepEmerald,
        secondary: AppColors.mediumSage,
        onSecondary: Colors.white,
        secondaryContainer: AppColors.mintSurface,
        onSecondaryContainer: AppColors.textDark,
        surface: AppColors.mintCard,
        onSurface: AppColors.textDark,
        outline: AppColors.mintBorder,
      ),
      scaffoldBackgroundColor: AppColors.mintWhiteBg,
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.mintWhiteBg,
        foregroundColor: AppColors.deepEmerald,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: AppColors.deepEmerald,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: const CardTheme(
        color: AppColors.mintCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
          side: BorderSide(color: AppColors.mintBorder, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.mintCard,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.mintBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.mintBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primaryGreen, width: 1.6),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.mintCard,
        indicatorColor: AppColors.mintChip,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: AppColors.deepEmerald,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            );
          }
          return const TextStyle(
            color: AppColors.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          );
        }),
      ),
    );
  }
}

import 'package:flutter/material.dart';

class AppTheme {
  // الألوان الأساسية لتطبيق رفيق الطالب (أزرق وأبيض بالكامل)
  static const Color primaryBlue = Color(0xFF1565C0); // أزرق ملكي أنيق
  static const Color darkBlue = Color(0xFF0D47A1);    // كحلي داكن
  static const Color lightBlue = Color(0xFF1E88E5);   // أزرق فاتح حيوي
  static const Color accentBlue = Color(0xFF2196F3);  // أزرق بارز
  static const Color lightBg = Color(0xFFF8FAFD);     // خلفية بيضاء عاجية نقية
  static const Color cardBg = Colors.white;           // بطاقات بيضاء ناصعة
  static const Color darkBorder = Color(0xFF1E3A5F);   // إطار أزرق كحلي دقيق
  static const Color softBorder = Color(0xFFD6E4F0);   // إطار ناعم
  static const Color textDark = Color(0xFF0F1E36);     // نصوص داكنة مقروءة
  static const Color textMuted = Color(0xFF627D98);    // نصوص فرعية رمادية زرقاء
  static const Color softBlueTint = Color(0xFFEBF3FB); // تدرج أزرق سماوي ناعم
  static const Color softBlueBorder = Color(0xFFC7DEFA);

  // توافق مع المراجع السابقة وتحويلها للأزرق والأبيض تلقائياً
  static const Color primaryMaroon = primaryBlue;
  static const Color darkMaroon = darkBlue;
  static const Color lightMaroon = lightBlue;
  static const Color accentMaroon = accentBlue;
  static const Color softRedTint = softBlueTint;

  static ThemeData get themeData {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Segoe UI',
      primaryColor: primaryBlue,
      scaffoldBackgroundColor: lightBg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryBlue,
        primary: primaryBlue,
        secondary: darkBlue,
        surface: cardBg,
        brightness: Brightness.light,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          letterSpacing: 0.2,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: darkBorder, width: 1.2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryBlue,
          side: const BorderSide(color: primaryBlue, width: 1.4),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(color: textMuted, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: softBorder, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: softBorder, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryBlue, width: 1.8),
        ),
      ),
    );
  }
}

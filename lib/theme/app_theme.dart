import 'package:flutter/material.dart';

class AppTheme {
  // Colors - Light Theme (Professional Road Safety Theme)
  static const Color primaryColor = Color(0xFF2E7D32); // Professional green for safety
  static const Color secondaryColor = Color(0xFF1565C0); // Deep blue for trust
  static const Color accentColor = Color(0xFFFF6F00); // Orange for alerts/warnings
  static const Color errorColor = Color(0xFFD32F2F); // Red for danger
  static const Color successColor = Color(0xFF388E3C); // Green for success
  static const Color warningColor = Color(0xFFF57C00); // Amber for warnings
  
  // Additional professional colors
  static const Color cardBackground = Color(0xFFF8F9FA);
  static const Color lightGray = Color(0xFFE0E0E0);
  static const Color darkGray = Color(0xFF424242);
  
  // Colors - Dark Theme
  static const Color darkPrimaryColor = Color(0xFF90CAF9);
  static const Color darkSecondaryColor = Color(0xFF64B5F6);
  static const Color darkErrorColor = Color(0xFFCF6679);
  static const Color darkBackgroundColor = Color(0xFF121212);
  static const Color darkSurfaceColor = Color(0xFF1E1E1E);
  static const Color darkTextColor = Color(0xFFE1E1E1);
  
  // Theme mode
  static bool isDarkMode = false;
  
  // Text Styles
  static const TextStyle heading1 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: Colors.black87,
  );
  
  static const TextStyle heading2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: Colors.black87,
  );
  
  static const TextStyle bodyText = TextStyle(
    fontSize: 16,
    color: Colors.black87,
    height: 1.5,
  );
  
  static const TextStyle buttonText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
  );
  
  // Text Theme for Material 3
  static TextTheme get textTheme {
    return TextTheme(
      displayLarge: heading1.copyWith(fontSize: 57, height: 1.12, letterSpacing: -0.25),
      displayMedium: heading1.copyWith(fontSize: 45, height: 1.15),
      displaySmall: heading1.copyWith(fontSize: 36, height: 1.22),
      headlineLarge: heading1.copyWith(fontSize: 32, height: 1.25, fontWeight: FontWeight.w400),
      headlineMedium: heading1.copyWith(fontSize: 28, height: 1.29, fontWeight: FontWeight.w400),
      headlineSmall: heading1.copyWith(fontSize: 24, height: 1.33, fontWeight: FontWeight.w400),
      titleLarge: heading2.copyWith(fontSize: 22, height: 1.27, fontWeight: FontWeight.w400),
      titleMedium: heading2.copyWith(fontSize: 16, height: 1.5, fontWeight: FontWeight.w500, letterSpacing: 0.15),
      titleSmall: heading2.copyWith(fontSize: 14, height: 1.43, fontWeight: FontWeight.w500, letterSpacing: 0.1),
      bodyLarge: bodyText.copyWith(fontSize: 16, height: 1.5, fontWeight: FontWeight.w400, letterSpacing: 0.5),
      bodyMedium: bodyText.copyWith(fontSize: 14, height: 1.43, fontWeight: FontWeight.w400, letterSpacing: 0.25),
      bodySmall: bodyText.copyWith(fontSize: 12, height: 1.33, fontWeight: FontWeight.w400, letterSpacing: 0.4),
      labelLarge: buttonText.copyWith(fontSize: 14, height: 1.43, fontWeight: FontWeight.w500, letterSpacing: 0.1),
      labelMedium: buttonText.copyWith(fontSize: 12, height: 1.33, fontWeight: FontWeight.w500, letterSpacing: 0.5),
      labelSmall: buttonText.copyWith(fontSize: 11, height: 1.45, fontWeight: FontWeight.w500, letterSpacing: 0.5),
    );
  }

  // Light theme
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      primaryColor: primaryColor,
      colorScheme: const ColorScheme.light(
        primary: primaryColor,
        secondary: secondaryColor,
        error: errorColor,
        surface: Colors.white,
      ),
      textTheme: textTheme,
      scaffoldBackgroundColor: const Color(0xFFF5F7FA),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 2,
        shadowColor: Colors.black12,
        iconTheme: const IconThemeData(color: darkGray),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: darkGray,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: const CardThemeData(
        color: Colors.white,
        elevation: 4,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          elevation: 3,
          shadowColor: Colors.black26,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: buttonText.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          side: const BorderSide(color: primaryColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: buttonText.copyWith(color: primaryColor),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: errorColor),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }

  // Dark theme
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: darkPrimaryColor,
      colorScheme: const ColorScheme.dark(
        primary: darkPrimaryColor,
        secondary: darkSecondaryColor,
        error: darkErrorColor,
        surface: darkSurfaceColor,
      ),
      textTheme: textTheme.copyWith(
        displayLarge: textTheme.displayLarge?.copyWith(color: Colors.white),
        displayMedium: textTheme.displayMedium?.copyWith(color: Colors.white),
        displaySmall: textTheme.displaySmall?.copyWith(color: Colors.white),
        headlineLarge: textTheme.headlineLarge?.copyWith(color: Colors.white),
        headlineMedium: textTheme.headlineMedium?.copyWith(color: Colors.white),
        headlineSmall: textTheme.headlineSmall?.copyWith(color: Colors.white),
        titleLarge: textTheme.titleLarge?.copyWith(color: Colors.white),
        bodyLarge: textTheme.bodyLarge?.copyWith(color: Colors.white),
        bodyMedium: textTheme.bodyMedium?.copyWith(color: const Color(0xFFB0B0B0)),
        bodySmall: textTheme.bodySmall?.copyWith(color: const Color(0xFFB0B0B0)),
        labelLarge: textTheme.labelLarge?.copyWith(color: Colors.white),
        labelMedium: textTheme.labelMedium?.copyWith(color: const Color(0xFFB0B0B0)),
        labelSmall: textTheme.labelSmall?.copyWith(color: const Color(0xFFB0B0B0)),
      ),
      scaffoldBackgroundColor: darkBackgroundColor,
      appBarTheme: AppBarTheme(
        backgroundColor: darkBackgroundColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: darkPrimaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: darkPrimaryColor,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          side: const BorderSide(color: darkPrimaryColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: buttonText.copyWith(color: darkPrimaryColor),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: darkPrimaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: darkErrorColor),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }

  static ThemeData get theme => isDarkMode ? darkTheme : lightTheme;
}

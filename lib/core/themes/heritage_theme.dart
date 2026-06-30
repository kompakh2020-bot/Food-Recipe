import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HeritageTheme {
  // Brand Color Palette (Traditional Malaysian Heritage)
  static const Color burgundy = Color(0xFF8B1D2F); // Deep Red
  static const Color royalGold = Color(0xFFD4AF37); // Golden Yellow
  static const Color forestGreen = Color(0xFF0F5A47); // Emerald Green
  static const Color coconutCream = Color(0xFFFAF6EE); // Warm Cream / Light Background
  static const Color charcoal = Color(0xFF1E1E1E); // Dark Background
  static const Color woodBrown = Color(0xFF5C4033); // Traditional Brown

  // Light Color Scheme
  static final ColorScheme lightColorScheme = ColorScheme.light(
    primary: burgundy,
    onPrimary: Colors.white,
    secondary: forestGreen,
    onSecondary: Colors.white,
    tertiary: royalGold,
    onTertiary: woodBrown,
    surface: coconutCream,
    onSurface: woodBrown,
    error: const Color(0xFFBA1A1A),
    onError: Colors.white,
    outline: woodBrown.withOpacity(0.5),
  );

  // Dark Color Scheme
  static final ColorScheme darkColorScheme = ColorScheme.dark(
    primary: royalGold,
    onPrimary: charcoal,
    secondary: forestGreen,
    onSecondary: Colors.white,
    tertiary: burgundy,
    onTertiary: Colors.white,
    surface: charcoal,
    onSurface: coconutCream,
    error: const Color(0xFFFFB4AB),
    onError: const Color(0xFF690005),
    outline: coconutCream.withOpacity(0.5),
  );

  // Text Themes
  static TextTheme _buildTextTheme(TextTheme base, Color color) {
    return base.copyWith(
      displayLarge: GoogleFonts.playfairDisplay(
        textStyle: base.displayLarge?.copyWith(
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
      displayMedium: GoogleFonts.playfairDisplay(
        textStyle: base.displayMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
      headlineLarge: GoogleFonts.playfairDisplay(
        textStyle: base.headlineLarge?.copyWith(
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
      headlineMedium: GoogleFonts.playfairDisplay(
        textStyle: base.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
      titleLarge: GoogleFonts.playfairDisplay(
        textStyle: base.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: color,
          fontSize: 20,
        ),
      ),
      titleMedium: GoogleFonts.plusJakartaSans(
        textStyle: base.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
      bodyLarge: GoogleFonts.plusJakartaSans(
        textStyle: base.bodyLarge?.copyWith(
          color: color.withOpacity(0.9),
          fontSize: 16,
          height: 1.5,
        ),
      ),
      bodyMedium: GoogleFonts.plusJakartaSans(
        textStyle: base.bodyMedium?.copyWith(
          color: color.withOpacity(0.8),
          fontSize: 14,
          height: 1.4,
        ),
      ),
      labelLarge: GoogleFonts.plusJakartaSans(
        textStyle: base.labelLarge?.copyWith(
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  // Light Theme Configuration
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: lightColorScheme,
      scaffoldBackgroundColor: coconutCream,
      textTheme: _buildTextTheme(ThemeData.light().textTheme, woodBrown),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: burgundy),
        titleTextStyle: TextStyle(
          fontFamily: 'Playfair Display',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: burgundy,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white.withOpacity(0.85),
        elevation: 4,
        shadowColor: woodBrown.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: royalGold.withOpacity(0.2), width: 1),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: burgundy,
        disabledColor: Colors.grey.shade300,
        labelStyle: GoogleFonts.plusJakartaSans(color: woodBrown, fontWeight: FontWeight.w500),
        secondaryLabelStyle: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.bold),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: royalGold.withOpacity(0.3), width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white.withOpacity(0.95),
        indicatorColor: royalGold.withOpacity(0.3),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        height: 65,
      ),
    );
  }

  // Dark Theme Configuration
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: darkColorScheme,
      scaffoldBackgroundColor: charcoal,
      textTheme: _buildTextTheme(ThemeData.dark().textTheme, coconutCream),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: royalGold),
        titleTextStyle: TextStyle(
          fontFamily: 'Playfair Display',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: royalGold,
        ),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF2C2C2C),
        elevation: 6,
        shadowColor: Colors.black.withOpacity(0.4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: royalGold.withOpacity(0.15), width: 1),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFF2C2C2C),
        selectedColor: royalGold,
        disabledColor: Colors.grey.shade800,
        labelStyle: GoogleFonts.plusJakartaSans(color: coconutCream, fontWeight: FontWeight.w500),
        secondaryLabelStyle: GoogleFonts.plusJakartaSans(color: charcoal, fontWeight: FontWeight.bold),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: royalGold.withOpacity(0.2), width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: charcoal.withOpacity(0.95),
        indicatorColor: royalGold.withOpacity(0.2),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        height: 65,
      ),
    );
  }
}

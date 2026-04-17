import 'package:flutter/material.dart';

class AppTheme {
  // Familles de polices disponibles
  static const String fontFamilyMontserrat = 'Montserrat';
  static const String fontFamilyNunitoSans = 'NunitoSans';

  // Configuration du thème principal avec Montserrat
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamilyMontserrat,

      // Configuration des couleurs
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFFFB800), // Couleur ambre principale
        brightness: Brightness.light,
      ),

      // Configuration des textes
      textTheme: const TextTheme(
        // Titres
        displayLarge: TextStyle(
          fontFamily: fontFamilyMontserrat,
          fontSize: 32,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        displayMedium: TextStyle(
          fontFamily: fontFamilyMontserrat,
          fontSize: 28,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.25,
        ),
        displaySmall: TextStyle(
          fontFamily: fontFamilyMontserrat,
          fontSize: 24,
          fontWeight: FontWeight.w600,
        ),

        // Titres de section
        headlineLarge: TextStyle(
          fontFamily: fontFamilyMontserrat,
          fontSize: 22,
          fontWeight: FontWeight.w600,
        ),
        headlineMedium: TextStyle(
          fontFamily: fontFamilyMontserrat,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        headlineSmall: TextStyle(
          fontFamily: fontFamilyMontserrat,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),

        // Titres de contenu
        titleLarge: TextStyle(
          fontFamily: fontFamilyMontserrat,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: TextStyle(
          fontFamily: fontFamilyMontserrat,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        titleSmall: TextStyle(
          fontFamily: fontFamilyMontserrat,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),

        // Corps de texte
        bodyLarge: TextStyle(
          fontFamily: fontFamilyMontserrat,
          fontSize: 16,
          fontWeight: FontWeight.w400,
        ),
        bodyMedium: TextStyle(
          fontFamily: fontFamilyMontserrat,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        bodySmall: TextStyle(
          fontFamily: fontFamilyMontserrat,
          fontSize: 12,
          fontWeight: FontWeight.w400,
        ),

        // Labels
        labelLarge: TextStyle(
          fontFamily: fontFamilyMontserrat,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        labelMedium: TextStyle(
          fontFamily: fontFamilyMontserrat,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        labelSmall: TextStyle(
          fontFamily: fontFamilyMontserrat,
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),

      // Configuration des boutons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          textStyle: const TextStyle(
            fontFamily: fontFamilyMontserrat,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
      ),

      // Configuration des champs de texte
      inputDecorationTheme: InputDecorationTheme(
        labelStyle: const TextStyle(
          fontFamily: fontFamilyMontserrat,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        hintStyle: const TextStyle(
          fontFamily: fontFamilyMontserrat,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFFFB800), width: 2),
        ),
      ),

      // Configuration des cartes
      cardTheme: CardThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.1),
      ),

      // Configuration de l'AppBar
      appBarTheme: const AppBarTheme(
        titleTextStyle: TextStyle(
          fontFamily: fontFamilyMontserrat,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        elevation: 0,
        centerTitle: true,
      ),
    );
  }

  // Configuration du thème sombre avec Montserrat
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamilyMontserrat,
      brightness: Brightness.dark,

      // Configuration des couleurs pour le thème sombre
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFFFB800),
        brightness: Brightness.dark,
      ),

      // Réutilisation de la même configuration de texte
      textTheme: lightTheme.textTheme,

      // Configuration des boutons pour le thème sombre
      elevatedButtonTheme: lightTheme.elevatedButtonTheme,

      // Configuration des champs de texte pour le thème sombre
      inputDecorationTheme: lightTheme.inputDecorationTheme,

      // Configuration des cartes pour le thème sombre
      cardTheme: lightTheme.cardTheme,

      // Configuration de l'AppBar pour le thème sombre
      appBarTheme: AppBarTheme(
        titleTextStyle: const TextStyle(
          fontFamily: fontFamilyMontserrat,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.grey[900],
      ),
    );
  }

  // Méthodes utilitaires pour obtenir des styles de texte spécifiques
  static TextStyle get headingStyle => const TextStyle(
        fontFamily: fontFamilyMontserrat,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: Color(0xFFFFB800),
      );

  static TextStyle get subheadingStyle => const TextStyle(
        fontFamily: fontFamilyMontserrat,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      );

  static TextStyle get bodyStyle => const TextStyle(
        fontFamily: fontFamilyMontserrat,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: Colors.black54,
      );

  static TextStyle get buttonStyle => const TextStyle(
        fontFamily: fontFamilyMontserrat,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      );

  // Styles spécifiques pour l'administration des supermarchés
  static TextStyle get adminHeadingStyle => const TextStyle(
        fontFamily: fontFamilyMontserrat,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: Color(0xFFFFB800),
      );

  static TextStyle get adminSubheadingStyle => const TextStyle(
        fontFamily: fontFamilyMontserrat,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      );

  static TextStyle get adminBodyStyle => const TextStyle(
        fontFamily: fontFamilyMontserrat,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: Colors.black54,
      );

  static TextStyle get adminCardTitleStyle => const TextStyle(
        fontFamily: fontFamilyMontserrat,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      );

  static TextStyle get adminCardSubtitleStyle => const TextStyle(
        fontFamily: fontFamilyMontserrat,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: Colors.black54,
      );
}

import 'package:flutter/material.dart';
import 'colors.dart';

class AdminStyles {
  // Famille de police Montserrat
  static const String fontFamily = 'Montserrat';

  // Styles de texte pour l'administration
  static const TextStyle headingStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: MyAppColor.amberPrimary,
    letterSpacing: -0.5,
  );

  static const TextStyle subheadingStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: MyAppColor.textPrimary,
    letterSpacing: -0.25,
  );

  static const TextStyle bodyStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: MyAppColor.textPrimary,
  );

  static const TextStyle bodySecondaryStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: MyAppColor.textSecondary,
  );

  static const TextStyle cardTitleStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: MyAppColor.textPrimary,
  );

  static const TextStyle cardSubtitleStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: MyAppColor.textSecondary,
  );

  static const TextStyle buttonStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  static const TextStyle statValueStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: MyAppColor.textPrimary,
  );

  static const TextStyle statLabelStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: MyAppColor.textSecondary,
  );

  // Styles pour les statuts
  static TextStyle getStatusStyle(String status) {
    switch (status.toLowerCase()) {
      case 'en cours':
        return const TextStyle(
          fontFamily: fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: MyAppColor.warningColor,
        );
      case 'traité':
        return const TextStyle(
          fontFamily: fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: MyAppColor.successColor,
        );
      case 'annulé':
        return const TextStyle(
          fontFamily: fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: MyAppColor.errorColor,
        );
      default:
        return const TextStyle(
          fontFamily: fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: MyAppColor.infoColor,
        );
    }
  }

  // Styles pour les prix
  static const TextStyle priceStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: MyAppColor.amberPrimary,
  );

  // Styles pour les titres de section
  static const TextStyle sectionTitleStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: MyAppColor.textPrimary,
  );

  // Styles pour les labels de formulaire
  static const TextStyle formLabelStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: MyAppColor.textPrimary,
  );

  // Styles pour les hints de formulaire
  static const TextStyle formHintStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w300,
    color: MyAppColor.textSecondary,
  );

  // Styles pour les messages d'erreur
  static const TextStyle errorStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: MyAppColor.errorColor,
  );

  // Styles pour les messages de succès
  static const TextStyle successStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: MyAppColor.successColor,
  );

  // Styles pour les badges
  static const TextStyle badgeStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  // Styles pour les dates
  static const TextStyle dateStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: MyAppColor.textSecondary,
  );

  // Styles pour les codes-barres
  static const TextStyle barcodeStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w400,
    color: MyAppColor.textSecondary,
  );

  // Styles pour les descriptions
  static const TextStyle descriptionStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: MyAppColor.textSecondary,
    height: 1.4,
  );

  // Styles pour les titres de navigation
  static const TextStyle navTitleStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: MyAppColor.textPrimary,
  );

  // Styles pour les sous-titres de navigation
  static const TextStyle navSubtitleStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: MyAppColor.textSecondary,
  );
}

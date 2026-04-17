/// Utilitaires pour le formatage des prix
///
/// Ce fichier contient les fonctions pour formater les prix
/// avec des séparateurs de milliers selon le format CFA

/* ========================================================== */
/*                    FORMATAGE DES PRIX                     */
/* ========================================================== */

/// Formate un prix avec des séparateurs de milliers
///
/// Exemple:
/// - 12000 -> "12.000 F CFA"
/// - 1500 -> "1.500 F CFA"
/// - 500 -> "500 F CFA"
String formatPrice(double price) {
  // Convertir en entier pour éviter les décimales
  final int priceInt = price.round();

  // Si le prix est 0 ou négatif
  if (priceInt <= 0) return "0 F CFA";

  // Convertir en string
  String priceStr = priceInt.toString();

  // Si moins de 4 chiffres, pas besoin de séparateur
  if (priceStr.length <= 3) {
    return '$priceStr F CFA';
  }

  // Ajouter les séparateurs de milliers (points)
  String formattedPrice = '';
  int counter = 0;

  // Parcourir la chaîne de droite à gauche
  for (int i = priceStr.length - 1; i >= 0; i--) {
    if (counter == 3) {
      formattedPrice = '.' + formattedPrice;
      counter = 0;
    }
    formattedPrice = priceStr[i] + formattedPrice;
    counter++;
  }

  return '$formattedPrice F CFA';
}

/// Formate un prix avec des séparateurs de milliers (version courte sans "F CFA")
///
/// Exemple:
/// - 12000 -> "12.000"
/// - 1500 -> "1.500"
/// - 500 -> "500"
String formatPriceShort(double price) {
  final int priceInt = price.round();

  if (priceInt <= 0) return "0";

  String priceStr = priceInt.toString();

  if (priceStr.length <= 3) {
    return priceStr;
  }

  String formattedPrice = '';
  int counter = 0;

  for (int i = priceStr.length - 1; i >= 0; i--) {
    if (counter == 3) {
      formattedPrice = '.' + formattedPrice;
      counter = 0;
    }
    formattedPrice = priceStr[i] + formattedPrice;
    counter++;
  }

  return formattedPrice;
}

/// Formate un prix avec des séparateurs et gère les soldes
///
/// Exemple avec solde:
/// - prix: 15000, newPrice: 12000 -> "12.000 F CFA (était 15.000)"
/// - prix: 1000, newPrice: null -> "1.000 F CFA"
String formatPriceWithSale(double price, {double? newPrice}) {
  if (newPrice != null && newPrice < price) {
    return '${formatPrice(newPrice)} (était ${formatPriceShort(price)})';
  }
  return formatPrice(price);
}

/// Formate une valeur totale (ex: pour les statistiques)
///
/// Exemple:
/// - 1234567 -> "1.234.567 F CFA"
String formatTotalValue(double value) {
  return formatPrice(value);
}

/// Parse un prix formaté vers un double
///
/// Exemple:
/// - "12.000" -> 12000.0
/// - "1.500 F CFA" -> 1500.0
double parseFormattedPrice(String formattedPrice) {
  // Supprimer "F CFA" et les espaces
  String cleanPrice = formattedPrice
      .replaceAll(' F CFA', '')
      .replaceAll(' ', '')
      .replaceAll('.', ''); // Supprimer les points séparateurs

  return double.tryParse(cleanPrice) ?? 0.0;
}

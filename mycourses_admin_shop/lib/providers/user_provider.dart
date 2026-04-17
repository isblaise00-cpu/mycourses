import 'package:flutter/material.dart';
import 'package:mycourses_admin_shop/models/shop.dart';

class UserProvider extends ChangeNotifier {
  Shop? _user;

  Shop? get user => _user;

  // Vérifier si un shop est connecté
  bool get isLoggedIn =>
      _user != null && _user!.token != null && _user!.token!.isNotEmpty;

  // Initialiser le shop à partir d'un JSON
  void setUser(String userJson) {
    try {
      _user = Shop.fromJson(userJson);
      notifyListeners();
    } catch (e) {
      debugPrint('Erreur lors de la conversion JSON: $e');
      _user = null;
      notifyListeners();
    }
  }

  // Définir le shop à partir du modèle
  void setUserFromModel(Shop shop) {
    _user = shop;
    notifyListeners();
  }

  // Réinitialiser le shop (déconnexion)
  void clearUser() {
    _user = null;
    notifyListeners();
  }

  // Mettre à jour les informations du shop
  void updateUser(Shop updatedShop) {
    _user = updatedShop;
    notifyListeners();
  }

  // Vérifier si le shop est vérifié
  bool get isShopVerified => _user?.isShopVerified ?? false;

  // Obtenir le nom du shop
  String get shopName => _user?.storeName ?? '';

  // Obtenir le nom du propriétaire
  String get ownerName => _user?.ownerName ?? '';

  // Obtenir l'email du shop
  String get shopEmail => _user?.email ?? '';

  // Obtenir l'adresse du shop
  String get shopAddress => _user?.address ?? '';

  // Obtenir les coordonnées du shop
  Map<String, double> get shopCoordinates =>
      _user?.coordinates ?? {'latitude': 0.0, 'longitude': 0.0};
}

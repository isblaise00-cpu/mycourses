import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constant.dart';

class CategorieService {
  // Récupérer le token d'authentification du shop
  Future<String?> _getAuthToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('shop_token');
  }

  // Récupérer l'ID du shop
  Future<String?> _getShopId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('shop_id');
  }

  // Créer une nouvelle catégorie
  Future<Map<String, dynamic>?> createCategorie(
      String name, int rayonId) async {
    final token = await _getAuthToken();
    final shopId = await _getShopId();

    if (token == null || shopId == null) {
      print('❌ Token ou shop_id manquant');
      return null;
    }

    try {
      final response = await http.post(
        Uri.parse('${CategoryConstants.uri}/addCategorie'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'shopId': shopId,
          'name': name,
          'rayonId': rayonId,
        }),
      );

      if (response.statusCode == 201) {
        final jsonResponse = jsonDecode(response.body);
        print('✅ Catégorie créée avec succès: ${jsonResponse['message']}');
        return jsonResponse['categorie'];
      } else if (response.statusCode == 409) {
        final jsonResponse = jsonDecode(response.body);
        print('⚠️ Erreur: ${jsonResponse['error']}');
        return {'error': jsonResponse['error']};
      } else {
        print('❌ Erreur création catégorie: ${response.statusCode}');
        return {'error': 'Erreur lors de la création de la catégorie'};
      }
    } catch (error) {
      print('💥 Erreur réseau création catégorie: $error');
      return {'error': 'Erreur de connexion'};
    }
  }

  // Récupérer toutes les catégories d'un shop
  Future<List<Map<String, dynamic>>?> getCategories() async {
    final shopId = await _getShopId();

    if (shopId == null) {
      print('❌ shop_id manquant');
      return null;
    }

    try {
      final response = await http.get(
        Uri.parse('${CategoryConstants.uri}/$shopId'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonResponse = jsonDecode(response.body);
        final categories = List<Map<String, dynamic>>.from(jsonResponse);
        print('✅ ${categories.length} catégories récupérées');
        return categories;
      } else {
        print('❌ Erreur récupération catégories: ${response.statusCode}');
        return null;
      }
    } catch (error) {
      print('💥 Erreur réseau récupération catégories: $error');
      return null;
    }
  }

  // Récupérer les catégories d'un rayon spécifique
  Future<List<Map<String, dynamic>>?> getCategoriesByRayon(int rayonId) async {
    try {
      final response = await http.get(
        Uri.parse('${CategoryConstants.uri}/getCatById/$rayonId'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonResponse = jsonDecode(response.body);
        final categories = List<Map<String, dynamic>>.from(jsonResponse);
        print(
            '✅ ${categories.length} catégories récupérées pour le rayon $rayonId');
        return categories;
      } else {
        print(
            '❌ Erreur récupération catégories par rayon: ${response.statusCode}');
        return null;
      }
    } catch (error) {
      print('💥 Erreur réseau récupération catégories par rayon: $error');
      return null;
    }
  }

  // Mettre à jour une catégorie
  Future<bool> updateCategorie(
      int categorieId, String name, int rayonId) async {
    final token = await _getAuthToken();

    if (token == null) {
      print('❌ Token manquant');
      return false;
    }

    try {
      final response = await http.put(
        Uri.parse('${CategoryConstants.uri}/editeCategorie/$categorieId'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'name': name,
          'rayon_id': rayonId,
        }),
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        print('✅ Catégorie mise à jour: ${jsonResponse['message']}');
        return true;
      } else if (response.statusCode == 404) {
        final jsonResponse = jsonDecode(response.body);
        print('❌ Catégorie non trouvée: ${jsonResponse['error']}');
        return false;
      } else {
        print('❌ Erreur mise à jour catégorie: ${response.statusCode}');
        return false;
      }
    } catch (error) {
      print('💥 Erreur réseau mise à jour catégorie: $error');
      return false;
    }
  }

  // Supprimer une catégorie
  Future<bool> deleteCategorie(int categorieId) async {
    final token = await _getAuthToken();

    if (token == null) {
      print('❌ Token manquant');
      return false;
    }

    try {
      final response = await http.delete(
        Uri.parse('${CategoryConstants.uri}/delete/$categorieId'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        print('✅ Catégorie supprimée: ${jsonResponse['message']}');
        return true;
      } else if (response.statusCode == 404) {
        final jsonResponse = jsonDecode(response.body);
        print('❌ Catégorie non trouvée: ${jsonResponse['error']}');
        return false;
      } else {
        print('❌ Erreur suppression catégorie: ${response.statusCode}');
        return false;
      }
    } catch (error) {
      print('💥 Erreur réseau suppression catégorie: $error');
      return false;
    }
  }

  // Vérifier si une catégorie existe déjà dans un rayon
  Future<bool> categorieExists(String name, int rayonId) async {
    final categories = await getCategoriesByRayon(rayonId);
    if (categories == null) return false;

    return categories.any((categorie) =>
        categorie['name'].toString().toLowerCase() == name.toLowerCase());
  }

  // Compter le nombre de catégories par rayon
  Future<Map<int, int>> getCategoriesCountByRayon() async {
    final categories = await getCategories();
    if (categories == null) return {};

    Map<int, int> countByRayon = {};
    for (var categorie in categories) {
      final rayonId = categorie['rayon_id'] as int?;
      if (rayonId != null) {
        countByRayon[rayonId] = (countByRayon[rayonId] ?? 0) + 1;
      }
    }
    return countByRayon;
  }
}

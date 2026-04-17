import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constant.dart';

class RayonService {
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

  // Créer un nouveau rayon
  Future<Map<String, dynamic>?> createRayon(String name) async {
    final token = await _getAuthToken();
    final shopId = await _getShopId();

    if (token == null || shopId == null) {
      print('❌ Token ou shop_id manquant');
      return null;
    }

    try {
      final response = await http.post(
        Uri.parse('${RayConstants.uri}/add'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'shopId': shopId,
          'name': name,
        }),
      );

      if (response.statusCode == 201) {
        final jsonResponse = jsonDecode(response.body);
        print('✅ Rayon créé avec succès: ${jsonResponse['message']}');
        return jsonResponse['rayon'];
      } else if (response.statusCode == 409) {
        final jsonResponse = jsonDecode(response.body);
        print('⚠️ Erreur: ${jsonResponse['error']}');
        return {'error': jsonResponse['error']};
      } else {
        print('❌ Erreur création rayon: ${response.statusCode}');
        return {'error': 'Erreur lors de la création du rayon'};
      }
    } catch (error) {
      print('💥 Erreur réseau création rayon: $error');
      return {'error': 'Erreur de connexion'};
    }
  }

  // Récupérer tous les rayons d'un shop
  Future<List<Map<String, dynamic>>?> getRayons() async {
    final shopId = await _getShopId();

    if (shopId == null) {
      print('❌ shop_id manquant');
      return null;
    }

    try {
      final response = await http.get(
        Uri.parse('${RayConstants.uri}/$shopId'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonResponse = jsonDecode(response.body);
        final rayons = List<Map<String, dynamic>>.from(jsonResponse);
        print('✅ ${rayons.length} rayons récupérés');
        return rayons;
      } else {
        print('❌ Erreur récupération rayons: ${response.statusCode}');
        return null;
      }
    } catch (error) {
      print('💥 Erreur réseau récupération rayons: $error');
      return null;
    }
  }

  // Mettre à jour un rayon
  Future<bool> updateRayon(int rayonId, String name) async {
    final token = await _getAuthToken();

    if (token == null) {
      print('❌ Token manquant');
      return false;
    }

    try {
      final response = await http.put(
        Uri.parse('${RayConstants.uri}/edit/$rayonId'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'name': name,
        }),
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        print('✅ Rayon mis à jour: ${jsonResponse['message']}');
        return true;
      } else if (response.statusCode == 404) {
        final jsonResponse = jsonDecode(response.body);
        print('❌ Rayon non trouvé: ${jsonResponse['error']}');
        return false;
      } else {
        print('❌ Erreur mise à jour rayon: ${response.statusCode}');
        return false;
      }
    } catch (error) {
      print('💥 Erreur réseau mise à jour rayon: $error');
      return false;
    }
  }

  // Supprimer un rayon
  Future<bool> deleteRayon(int rayonId) async {
    final token = await _getAuthToken();

    if (token == null) {
      print('❌ Token manquant');
      return false;
    }

    try {
      final response = await http.delete(
        Uri.parse('${RayConstants.uri}/delete/$rayonId'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        print('✅ Rayon supprimé: ${jsonResponse['message']}');
        return true;
      } else if (response.statusCode == 404) {
        final jsonResponse = jsonDecode(response.body);
        print('❌ Rayon non trouvé: ${jsonResponse['error']}');
        return false;
      } else {
        print('❌ Erreur suppression rayon: ${response.statusCode}');
        return false;
      }
    } catch (error) {
      print('💥 Erreur réseau suppression rayon: $error');
      return false;
    }
  }

  // Vérifier si un rayon existe déjà
  Future<bool> rayonExists(String name) async {
    final rayons = await getRayons();
    if (rayons == null) return false;

    return rayons.any((rayon) =>
        rayon['name'].toString().toLowerCase() == name.toLowerCase());
  }
}

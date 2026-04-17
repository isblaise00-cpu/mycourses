import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mycourse_app/utils/constant.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ShopService {
  // 🔹 Récupération du token d'authentification
  Future<String?> _getAuthToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('shop_token');
  }

  // 🔹 Récupération des informations du profil
  Future<Map<String, dynamic>?> getProfile() async {
    final token = await _getAuthToken();
    if (token == null) return null;

    try {
      print('🔍 === REQUÊTE GET /shop ===');
      print('🌐 URL: ${ShopAuthConstants.uri}/shop');
      print('🔑 Token: ${token.substring(0, 20)}...');

      http.Response res = await http.get(
        Uri.parse('${ShopAuthConstants.uri}/shop'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 Status code: ${res.statusCode}');
      print('📄 Body brut: ${res.body}');

      if (res.statusCode == 200) {
        final jsonResponse = jsonDecode(res.body);
        print('📦 JSON décodé: $jsonResponse');

        if (jsonResponse['success'] == true) {
          print('✅ Succès: ${jsonResponse['shop']}');
          return jsonResponse['shop'];
        } else {
          print('❌ Échec: ${jsonResponse['message']}');
        }
      } else {
        print('❌ Erreur HTTP: ${res.statusCode}');
      }
    } catch (error) {
      print('💥 Erreur: $error');
    }
    return null;
  }

  // 🔹 Mise à jour du profil
  Future<bool> updateProfile({
    required String name,
    required String address,
    required String phone,
    String? email,
    String? description,
    String? openingHours,
    String? storeName,
  }) async {
    final token = await _getAuthToken();
    if (token == null) return false;

    try {
      http.Response res = await http.put(
        Uri.parse('${ShopAuthConstants.uri}/profile'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'name': name,
          'adresse': address,
          'phone': phone,
          if (email != null) 'email': email,
          if (description != null) 'description': description,
          if (openingHours != null) 'opening_hours': openingHours,
          if (storeName != null) 'store_name': storeName,
        }),
      );

      return res.statusCode == 200;
    } catch (error) {
      return false;
    }
  }

  // 🔹 Changement de mot de passe
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final token = await _getAuthToken();
    if (token == null) return false;

    try {
      http.Response res = await http.put(
        Uri.parse('${ShopAuthConstants.uri}/change-password'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        }),
      );

      return res.statusCode == 200;
    } catch (error) {
      return false;
    }
  }

  // 🔹 Récupération des statistiques du supermarché
  Future<Map<String, dynamic>?> getStats() async {
    final token = await _getAuthToken();
    if (token == null) return null;

    try {
      http.Response res = await http.get(
        Uri.parse('${ShopAuthConstants.uri}/stats'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      );

      if (res.statusCode == 200) {
        return jsonDecode(res.body);
      }
    } catch (error) {
      // Erreur silencieuse
    }
    return null;
  }

  // 🔹 Récupération des commandes du supermarché
  Future<List<Map<String, dynamic>>?> getOrders() async {
    final token = await _getAuthToken();
    if (token == null) return null;

    try {
      http.Response res = await http.get(
        Uri.parse('${ShopAuthConstants.uri}/orders'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      );

      if (res.statusCode == 200) {
        final jsonResponse = jsonDecode(res.body);
        return List<Map<String, dynamic>>.from(jsonResponse['orders'] ?? []);
      }
    } catch (error) {
      // Erreur silencieuse
    }
    return null;
  }

  // 🔹 Récupération des commandes du supermarché
  Future<List<Map<String, dynamic>>?> getShopOrders() async {
    final token = await _getAuthToken();
    if (token == null) return null;

    try {
      // Récupérer l'ID du shop depuis SharedPreferences
      SharedPreferences prefs = await SharedPreferences.getInstance();
      final shopId = prefs.getString('shop_id');

      if (shopId == null) return null;

      http.Response res = await http.get(
        Uri.parse('${OrdersConstants.uri}/shop/orders/$shopId'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      );

      if (res.statusCode == 200) {
        final List<dynamic> jsonResponse = jsonDecode(res.body);
        return List<Map<String, dynamic>>.from(jsonResponse);
      }
    } catch (error) {
      print('💥 Erreur récupération commandes: $error');
    }
    return null;
  }
}

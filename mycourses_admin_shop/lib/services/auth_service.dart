import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mycourses_admin_shop/models/shop.dart';
import 'package:mycourses_admin_shop/providers/user_provider.dart';
import 'package:mycourses_admin_shop/utils/constants.dart';

import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  /* ---------- 1. Sauvegarde des infos ---------- */
  Future<void> saveShopAuthInfo(
    String token,
    String shopId,
    int secteurId, // on garde String partout
    String userType,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('shop_token', token);
    await prefs.setString('shop_id', shopId);
    await prefs.setString('shop_type', userType);
    await prefs.setInt('secteurId', secteurId);
    await prefs.setString('auth_timestamp', DateTime.now().toIso8601String());
  }

  /* ---------- 2. Connexion ---------- */
  Future<bool> signInShop({
    required String phone,
    required String password,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('${ShopAuthConstants.uri}/login'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({'phone': phone, 'password': password}),
      );

      if (res.statusCode == 200) {
        final jsonResponse = jsonDecode(res.body);
        final token = jsonResponse['token'];
        final user = jsonResponse['shop'];

        if (token == null || user == null) return false;

        final shopId = user['id']?.toString() ?? '0';
        final secteurId = user['secteurId'] as int? ?? 0; // <-- String

        await saveShopAuthInfo(token, shopId, secteurId, 'shop');
        return true;
      }

      // Erreurs 400, 401, 403 …
      if (res.statusCode == 400 ||
          res.statusCode == 401 ||
          res.statusCode == 403) {
        return false;
      }

      return false;
    } catch (e) {
      // TODO: log (Sentry, Crashlytics, …)
      return false;
    }
  }

  // 🔹 Vérification de l'authentification shop avec validation serveur
  Future<bool> isShopAuthenticated() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('shop_token');
    final timestamp = prefs.getString('auth_timestamp');

    if (token == null || timestamp == null) {
      return false;
    }

    // Vérifier si le token n'a pas expiré localement (5 heures)
    final authTime = DateTime.parse(timestamp);
    final now = DateTime.now();
    final difference = now.difference(authTime);

    if (difference.inHours >= 5) {
      // Token expiré localement, nettoyer le stockage
      await _clearAuthData();
      return false;
    }

    // Vérifier la validité du token côté serveur
    try {
      final response = await http.get(
        Uri.parse('${ShopAuthConstants.uri}/verify-token'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        return jsonResponse['valid'] == true;
      } else {
        // Token invalide côté serveur
        await _clearAuthData();
        return false;
      }
    } catch (error) {
      // En cas d'erreur réseau, on considère le token comme valide si pas expiré localement
      return true;
    }
  }

  // 🔹 Nettoyage des données d'authentification
  Future<void> _clearAuthData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('shop_token');
    await prefs.remove('shop_id');
    await prefs.remove('shop_type');
    await prefs.remove('auth_timestamp');
  }

  // 🔹 Récupération des informations du shop et mise à jour du provider
  Future<Shop?> getShopInfoAndUpdateProvider(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('shop_token');
    final shopId = prefs.getString('shop_id');

    if (token == null || shopId == null) {
      return null;
    }

    try {
      http.Response res = await http.get(
        Uri.parse('${ShopAuthConstants.uri}/shop'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      );

      if (res.statusCode == 200) {
        final jsonResponse = jsonDecode(res.body);
        if (jsonResponse['success'] == true) {
          final shopData = jsonResponse['shop'];
          final shop = Shop.fromMap(shopData);

          // Mettre à jour le provider
          if (context.mounted) {
            final userProvider = Provider.of<UserProvider>(
              context,
              listen: false,
            );
            userProvider.setUserFromModel(shop);
          }

          return shop;
        }
      }
    } catch (error) {
      // Erreur silencieuse
    }

    return null;
  }

  // 🔹 Récupération des informations du shop (version simple)
  Future<Map<String, dynamic>?> getShopInfo() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('shop_token');
    final shopId = prefs.getString('shop_id');

    if (token == null || shopId == null) {
      return null;
    }

    try {
      http.Response res = await http.get(
        Uri.parse('${ShopAuthConstants.uri}/shop'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      );

      if (res.statusCode == 200) {
        final jsonResponse = jsonDecode(res.body);
        if (jsonResponse['success'] == true) {
          return jsonResponse['shop'];
        }
      }
    } catch (error) {
      // Erreur silencieuse
    }

    return null;
  }

  // 🔹 Déconnexion shop
  Future<void> signOutShop({required BuildContext context}) async {
    await _clearAuthData();

    // Nettoyer le provider
    if (context.mounted) {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      userProvider.clearUser();
    }
  }

  Future<bool> checkPhone(BuildContext context, String phone) async {
    final url = Uri.parse('${ShopAuthConstants.uri}/check/phone');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'phone': phone}),
    );
    if (response.statusCode == 200) {
      return true;
    }
    return false;
  }
}

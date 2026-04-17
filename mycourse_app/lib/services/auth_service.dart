import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mycourse_app/bottomnav.dart';
import 'package:mycourse_app/services/socket_service.dart';
import 'package:mycourse_app/utils/constant.dart';
import 'package:mycourse_app/views/MainHome/home.dart';
import 'package:mycourse_app/views/livreur/home_delivere.dart';
import 'package:mycourse_app/views/Store/admin/dashboard.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // 🔹 Sauvegarde du token
  Future<void> saveUserAuthInfo(
      String token, String userId, String userType) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setString('user_token', token);
    await prefs.setString('user_id', userId);
    await prefs.setString('user_type', userType);

    await prefs.setString('auth_timestamp', DateTime.now().toIso8601String());
  }

  Future<void> saveShopAuthInfo(
      String token, String shopId, String userType) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setString('shop_token', token);
    await prefs.setString('shop_id', shopId);
    await prefs.setString('shop_type', userType);

    await prefs.setString('auth_timestamp', DateTime.now().toIso8601String());
  }

  Future<void> saveDelivereAuthInfo(
      String token, String userId, String userType) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setString('delivere_token', token);
    await prefs.setString('delivere_id', userId);
    await prefs.setString('delivere_type', userType);

    await prefs.setString('auth_timestamp', DateTime.now().toIso8601String());
  }

  // 🔹 Suppression du token
  Future<void> _removeToken(String key) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }

  Future<void> registerUser(BuildContext context, String name, String email,
      String adresse, String phone, String password) async {
    final url = Uri.parse('${UsersAuthConstants.uri}/register');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'adresse': adresse,
          'phone': phone,
          'password': password
        }),
      );

      if (response.statusCode == 201) {
        if (context.mounted) showSuccessDialog(context);
      } else if (response.statusCode == 409) {
        if (context.mounted) showUsedEmailDialog(context);
      } else {
        print('Erreur de connexion: ${response.body}');
        if (context.mounted) showUsedErrorDialog(context);
      }
    } catch (error) {
      print(error);
      if (context.mounted) showUsedErrorDialog(context);
    }
  }

  Future<void> signInUser({
    required BuildContext context,
    required String email,
    required String password,
  }) async {
    try {
      final socketService = Provider.of<SocketService>(context, listen: false);

      http.Response res = await http.post(
        Uri.parse('${UsersAuthConstants.uri}/login'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (res.statusCode == 200) {
        final jsonResponse = jsonDecode(res.body);
        final token = jsonResponse['token'];
        final userId = jsonResponse['user']['id'];

        await saveUserAuthInfo(token, userId.toString(), 'client');
        print('✅ Connexion livreur réussie. Jeton: $token');

        socketService.authenticate(token, type: "client");

        if (context.mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => BottomNav(token: token)),
          );
        }
      } else if (res.statusCode == 401) {
        if (context.mounted) showBadCredentialsDialog(context);
      } else {
        if (context.mounted) showUsedErrorDialog(context);
      }
    } catch (error) {
      print('Problème de réseau: $error');
      if (context.mounted) showUsedNetworkDialog(context);
    }
  }

  Future<void> signDelivere({
    required BuildContext context,
    required String email,
    required String password,
  }) async {
    try {
      final socketService = Provider.of<SocketService>(context, listen: false);

      http.Response res = await http.post(
        Uri.parse('${DeliveryConstants.uri}/login/delivere'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (res.statusCode == 200) {
        final jsonResponse = jsonDecode(res.body);
        final token = jsonResponse['token'];
        final userId = jsonResponse['user']['id'];

        await saveDelivereAuthInfo(token, userId.toString(), 'livreur');

        print('✅ Connexion livreur réussie. Jeton: $token');

        socketService.authenticate(token, type: "livreur");
        if (context.mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => HomeDelivere(token: token)),
          );
        }
      } else if (res.statusCode == 401) {
        if (context.mounted) showBadCredentialsDialog(context);
      } else if (res.statusCode == 403) {
        if (context.mounted) showUserNotVerifiedYet(context);
      } else {
        if (context.mounted) showUsedNetworkDialog(context);
      }
    } catch (error) {
      print('Problème de réseau: $error');
      if (context.mounted) showUsedNetworkDialog(context);
    }
  }

  Future<void> signInShop({
    required BuildContext context,
    required String phone,
    required String password,
  }) async {
    try {
      http.Response res = await http.post(
        Uri.parse('${ShopAuthConstants.uri}/login'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({'phone': phone, 'password': password}),
      );

      if (res.statusCode == 200) {
        final jsonResponse = jsonDecode(res.body);

        if (jsonResponse == null) {
          if (context.mounted) showUsedNetworkDialog(context);
          return;
        }

        final token = jsonResponse['token'];
        final user = jsonResponse['user'] ?? jsonResponse['shop'];

        if (token == null || user == null) {
          if (context.mounted) showUsedNetworkDialog(context);
          return;
        }

        final shopId = user['id']?.toString() ?? '0';

        await saveShopAuthInfo(token, shopId, 'shop');

        if (context.mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => MyDashboard()),
          );
        }
      } else if (res.statusCode == 400) {
        if (context.mounted) showMissingCredentialsDialog(context);
      } else if (res.statusCode == 401) {
        if (context.mounted) showBadCredentialsDialog(context);
      } else if (res.statusCode == 403) {
        if (context.mounted) showShopNotAuthorizedDialog(context);
      } else {
        if (context.mounted) showUsedNetworkDialog(context);
      }
    } catch (error) {
      if (context.mounted) showUsedNetworkDialog(context);
    }
  }

  Future<void> signOutUser({required BuildContext context}) async {
    final socketService = Provider.of<SocketService>(context, listen: false);

    socketService.logout();
    await _removeToken('user_token');

    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const Home()),
        (route) => false,
      );
    }
  }

  Future<void> signOutDelivere({required BuildContext context}) async {
    final socketService = Provider.of<SocketService>(context, listen: false);

    socketService.logout();
    await _removeToken('delivere_token');

    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const Home()),
        (route) => false,
      );
    }
  }

  // 🔹 Vérification de l'authentification shop
  Future<bool> isShopAuthenticated() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('shop_token');
    final timestamp = prefs.getString('auth_timestamp');

    if (token == null || timestamp == null) {
      return false;
    }

    // Vérifier si le token n'a pas expiré (5 heures)
    final authTime = DateTime.parse(timestamp);
    final now = DateTime.now();
    final difference = now.difference(authTime);

    return difference.inHours < 5;
  }

  // 🔹 Récupération des informations du shop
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
    await _removeToken('shop_token');
    await _removeToken('shop_id');
    await _removeToken('shop_type');
    await _removeToken('auth_timestamp');

    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const Home()),
        (route) => false,
      );
    }
  }
}

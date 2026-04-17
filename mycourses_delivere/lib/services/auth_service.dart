import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mycourses_delivere/models/auth_result.dart';
import 'package:mycourses_delivere/services/socket_service.dart';
import 'package:mycourses_delivere/utils/constants.dart';
import 'package:mycourses_delivere/views/authentication/login.dart';

import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // 🔹 Sauvegarde du token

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

  Future<AuthResult> signDelivere({
    required String phone,
    required String password,
  }) async {
    try {
      http.Response res = await http.post(
        Uri.parse('${DeliveryConstants.uri}/login'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({'phone': phone, 'password': password}),
      );

      if (res.statusCode == 200) {
        final jsonResponse = jsonDecode(res.body);
        final token = jsonResponse['token'];
        final userId = jsonResponse['user']['id'];

        await saveDelivereAuthInfo(token, userId.toString(), 'livreur');

        print('✅ Connexion livreur réussie. Jeton: $token');

        return AuthResult.success(token: token, userId: userId.toString());
      } else if (res.statusCode == 401) {
        return AuthResult.failure(errorType: AuthErrorType.badCredentials);
      } else if (res.statusCode == 403) {
        return AuthResult.failure(errorType: AuthErrorType.userNotVerified);
      } else {
        return AuthResult.failure(
          errorType: AuthErrorType.networkError,
          errorMessage: 'Erreur serveur: ${res.statusCode}',
        );
      }
    } catch (error) {
      print('Problème de réseau: $error');
      return AuthResult.failure(
        errorType: AuthErrorType.networkError,
        errorMessage: error.toString(),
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
        MaterialPageRoute(builder: (context) => const LoginDelivere()),
        (route) => false,
      );
    }
  }

  Future<bool> checkPhone(BuildContext context, String phone) async {
    final url = Uri.parse('${DeliveryConstants.uri}/check-phone');
    final response = await http.post(url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': phone}));
    if (response.statusCode == 200) {
      return true;
    }
    return false;
  }

  Future<bool> resetPassword({
    required String phone,
    required String newPassword,
  }) async {
    final url = Uri.parse('${DeliveryConstants.uri}/reset-password');
    final response = await http.post(url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': phone, 'newPassword': newPassword}));
    if (response.statusCode == 200) {
      return true;
    }
    return false;
  }

  Future<void> createDelivereAccount({
    required BuildContext context,
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {}
}

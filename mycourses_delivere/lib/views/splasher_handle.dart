import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:mycourses_delivere/views/home_delivere.dart';
import 'package:mycourses_delivere/views/authentication/login.dart';
import 'package:http/http.dart' as http;
import 'package:mycourses_delivere/utils/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Remplacez par l'import de votre écran principal

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  bool _isAuth = false;
  String? _userToken;

  Future<void> _checkAuth() async {
    await Future.delayed(const Duration(seconds: 5));
    final prefs = await SharedPreferences.getInstance();
    _userToken = prefs.getString('delivere_token');

    if (_userToken != null && _userToken!.isNotEmpty) {
      // Vérifier la validité du token avec le serveur
      _isAuth = await _validateToken(_userToken!);

      if (!_isAuth) {
        // Si le token n'est pas valide, le supprimer
        await prefs.remove('delivere_token');
        print('⚠️ Token invalide, suppression du token stocké');
      }
    }

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            _isAuth ? HomeDelivere(token: _userToken!) : const LoginDelivere(),
      ),
    );
  }

  Future<bool> _validateToken(String token) async {
    try {
      print('🔍 Vérification de la validité du token...');
      final url = Uri.parse('${DeliveryConstants.uri}/data');
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        print('✅ Token valide');
        return true;
      } else {
        print('❌ Token invalide (Code: ${response.statusCode})');
        return false;
      }
    } catch (e) {
      print('❌ Erreur lors de la validation du token: $e');
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height / 3,
          ),
          Center(
            child: Image.asset(
              'assets/images/logo_mycourse.png',
              width: 250,
            ),
          ),
          SizedBox(
            height: 50,
          ),
          Center(
              child: Lottie.asset(
            "assets/animations/Animation - 1734382211991 (1).json",
            height: 150,
            width: 150,
          )),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:mycourses_admin_shop/services/auth_guard_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Attendre un délai minimum pour l'animation (3 secondes)
    await Future.delayed(const Duration(seconds: 3));

    // Vérifier l'authentification et naviguer
    await AuthGuardService.checkAuthAndNavigate(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: MediaQuery.of(context).size.height / 3),
          Center(child: Image.asset('assets/logo_mycourse.png', width: 250)),
          SizedBox(height: 50),
          Center(
            child: Lottie.asset(
              "assets/animation/Animation - 1734382211991 (1).json",
              height: 150,
              width: 150,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:mycourses_admin_shop/services/auth_service.dart';
import 'package:mycourses_admin_shop/views/authentication/login_store.dart';
import 'package:mycourses_admin_shop/views/dashboard.dart';

/// Service de garde d'authentification
/// Gère la navigation basée sur l'état d'authentification du shop
class AuthGuardService {
  static final AuthService _authService = AuthService();

  /// Vérifie l'authentification et navigue vers la page appropriée
  ///
  /// - Si le token est valide : navigue vers MyDashboard
  /// - Si le token est invalide/expiré : navigue vers LoginStore
  static Future<void> checkAuthAndNavigate(BuildContext context) async {
    try {
      // Vérifier si le shop est authentifié
      final isAuthenticated = await _authService.isShopAuthenticated();

      if (isAuthenticated) {
        // Récupérer les informations du shop et mettre à jour le provider
        await _authService.getShopInfoAndUpdateProvider(context);

        if (context.mounted) {
          // Naviguer vers le dashboard
          _navigateToDashboard(context);
        }
      } else {
        if (context.mounted) {
          // Naviguer vers la page de connexion
          _navigateToLogin(context);
        }
      }
    } catch (error) {
      // En cas d'erreur, rediriger vers la connexion
      if (context.mounted) {
        _navigateToLogin(context);
      }
    }
  }

  /// Navigation vers le dashboard
  static void _navigateToDashboard(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const MyDashboard()),
    );
  }

  /// Navigation vers la page de connexion
  static void _navigateToLogin(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const LoginStore()),
    );
  }

  /// Vérifie si l'utilisateur est authentifié (pour les middlewares)
  static Future<bool> isUserAuthenticated() async {
    return await _authService.isShopAuthenticated();
  }

  /// Force la déconnexion et redirige vers la connexion
  static Future<void> forceLogout(BuildContext context) async {
    await _authService.signOutShop(context: context);
    if (context.mounted) {
      _navigateToLogin(context);
    }
  }
}

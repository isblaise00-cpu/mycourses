import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:mycourse_app/bottomnav.dart';
import 'package:mycourse_app/services/order_service.dart';
import 'package:mycourse_app/views/MainHome/home.dart';
import 'package:mycourse_app/views/MainHome/menu.dart';
import 'package:mycourse_app/views/livreur/trip_road/trip_road.dart';
import 'package:mycourse_app/views/users_views/authentification/loginUsers.dart';

//for server :http://92.113.29.125:5000

const String google_api_key = "AIzaSyDIDbRA0VEf-LXp_E_jwlp8kJ0gNgUaWA0";

class Constants {
  static String uri = 'http://192.168.11.104:5000';
}
//https://api.mycourses-shop.com

class UsersAuthConstants {
  static String uri = '${Constants.uri}/api/users';
}

class EmailConstatnts {
  static String uri = '${Constants.uri}/api/email';
}

class ShopAuthConstants {
  static String uri = '${Constants.uri}/api/shops';
}

class RayConstants {
  static String uri = '${Constants.uri}/api/rayon';
}

class CategoryConstants {
  static String uri = '${Constants.uri}/api/categories';
}

class ProductConstants {
  static String uri = '${Constants.uri}/api/product';
}

class DeliveryConstants {
  static String uri = '${Constants.uri}/api/delivery';
}

class OrdersConstants {
  static String uri = '${Constants.uri}/api/order';
}

class FavoritePlaceConstants {
  static String uri = '${Constants.uri}/api/favorite-place';
}



void showSuccessDialog(BuildContext context) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          height: 230,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Icon(
                    Icons.check_circle_outline,
                    color: Colors.green.shade900,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Text(
                "Félicitations pour votre nouveau compte. Veuillez vous connecter avec vos identifiants.",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 20,
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const LoginUsers(), // Naviguer vers la page de connexion
                    ),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    child: Text(
                      "Connexion",
                      style: TextStyle(
                          color: Colors.green.shade900, letterSpacing: -1),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showResetCodeSentDialog(BuildContext context, VoidCallback onConfirm) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          height: 230,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Icon(
                    Icons.check_circle_outline,
                    color: Colors.green.shade900,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Code de réinitialisation envoyé à votre adresse e-mail.",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  onConfirm();
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    child: Text(
                      "Continuer",
                      style: TextStyle(
                          color: Colors.green.shade900, letterSpacing: -1),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showEmailNotFoundDialog(BuildContext context) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          height: 230,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.yellow.shade100,
                    borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Icon(
                    Iconsax.alarm,
                    color: Colors.yellow.shade900,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Aucun compte trouvé avec cet e-mail.",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.yellow.shade100,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    child: Text(
                      "Réessayer",
                      style: TextStyle(
                          color: Colors.yellow.shade900, letterSpacing: -1),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showOtpVerifiedDialog(BuildContext context, VoidCallback onConfirm) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          height: 230,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Icon(
                    Icons.check_circle_outline,
                    color: Colors.green.shade900,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Code OTP vérifié avec succès.",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  onConfirm();
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    child: Text(
                      "Continuer",
                      style: TextStyle(
                          color: Colors.green.shade900, letterSpacing: -1),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showPasswordTooShortDialog(BuildContext context) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          height: 230,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Icon(
                    Iconsax.close_circle,
                    color: Colors.red.shade900,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Le mot de passe doit contenir au moins 6 caractères.",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    child: Text(
                      "Réessayer",
                      style: TextStyle(
                          color: Colors.red.shade900, letterSpacing: -1),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showLogOutDialog(
  BuildContext context,
  Future<void> Function() onConfirm,
) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          height: 210,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Icon(
                    Icons.logout,
                    color: Colors.grey.shade900,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Text(
                "Vous êtes sur le point de vous déconnecter.",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 20,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(10)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 8),
                        child: Text(
                          "Retour",
                          style: TextStyle(
                              color: Colors.grey.shade900, letterSpacing: -1),
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () async {
                      Navigator.pop(context);
                      await onConfirm();
                    },
                    child: Container(
                      decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(10)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 8),
                        child: Text(
                          "Déconnexion",
                          style: TextStyle(
                              color: Colors.grey.shade900, letterSpacing: -1),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showDeliverySucessDialog(BuildContext context) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          height: 230,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Icon(
                    Icons.check_circle_outline,
                    color: Colors.green.shade900,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Text(
                "Félicitations pour la livraison terminée.",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 20,
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          Home(), // Naviguer vers la page de connexion
                    ),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    child: Text(
                      "Retour",
                      style: TextStyle(
                          color: Colors.green.shade900, letterSpacing: -1),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showSuccessDialogPlaceAdded(BuildContext context) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          height: 200,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Icon(
                    Icons.check_circle_outline,
                    color: Colors.green.shade900,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Text(
                "Votre lieu favori a été ajouté avec succès.",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 20,
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    child: Text(
                      "Retour",
                      style: TextStyle(
                          color: Colors.green.shade900, letterSpacing: -1),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showSuccessOrderDialog(BuildContext context, String token) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          height: 230,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Icon(
                    Icons.check_circle_outline,
                    color: Colors.green.shade900,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Text(
                "Votre commande a été passée avec succès.",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 20,
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => BottomNav(
                            token: token) // Naviguer vers la page de connexion
                        ),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    child: Text(
                      "Retour",
                      style: TextStyle(
                          color: Colors.green.shade900, letterSpacing: -1),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showMDPEditedDialog(BuildContext context) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          height: 230,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Icon(
                    Icons.check_circle_outline,
                    color: Colors.green.shade900,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Text(
                "Mot de passe modifié avec succès.",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 20,
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const Home(), // Naviguer vers la page de connexion
                    ),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    child: Text(
                      "Connexion",
                      style: TextStyle(
                          color: Colors.green.shade900, letterSpacing: -1),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showMismatchDialog(BuildContext context) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          height: 230,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Icon(
                    Iconsax.close_circle,
                    color: Colors.red.shade900,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Text(
                "Votre mot de passe actuel est incorrect",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 20,
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    child: Text(
                      "Réessayer",
                      style: TextStyle(
                          color: Colors.red.shade900, letterSpacing: -1),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showSuccessEditDialog(BuildContext context) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          height: 230,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Icon(
                    Icons.check_circle_outline,
                    color: Colors.green.shade900,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Text(
                "Votre profil a été mis à jour avec succès.",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 20,
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    child: Text(
                      "Retour",
                      style: TextStyle(
                          color: Colors.green.shade900, letterSpacing: -1),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showSuccessShopDialog(BuildContext context) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          height: 230,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Icon(
                    Icons.check_circle_outline,
                    color: Colors.green.shade900,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Text(
                "Inscription réussie, après vérification nos services vous enverrons un e-mail.",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 20,
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            const Home() // Naviguer vers la page de connexion
                        ),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    child: Text(
                      "Retour",
                      style: TextStyle(
                          color: Colors.green.shade900, letterSpacing: -1),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showUsedEmailDialog(BuildContext context) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          height: 230,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.yellow.shade100,
                    borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Icon(
                    Iconsax.alarm,
                    color: Colors.yellow.shade900,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Text(
                "Cette adresse e-mail est déjà associer à un utilisateur Veuillez réessayer avec une autre.",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 20,
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.yellow.shade100,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    child: Text(
                      "Réessayer",
                      style: TextStyle(
                          color: Colors.yellow.shade900, letterSpacing: -1),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showUserNotVerifiedYet(BuildContext context) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          height: 230,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.yellow.shade100,
                    borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Icon(
                    Iconsax.alarm,
                    color: Colors.yellow.shade900,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Text(
                "Votre compte n'a pas encore été vérifié, veuillez contactez le support client pour plus d'informations.",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 20,
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.yellow.shade100,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    child: Text(
                      "Retour",
                      style: TextStyle(
                          color: Colors.yellow.shade900, letterSpacing: -1),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showAllReadyExistPlaceDialog(BuildContext context) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          height: 230,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.yellow.shade100,
                    borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Icon(
                    Iconsax.alarm,
                    color: Colors.yellow.shade900,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Text(
                "Ce lieu favori existe déjà dans votre liste, veuillez réessayer avec un autre.",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 20,
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.yellow.shade100,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    child: Text(
                      "Ajouter un autre",
                      style: TextStyle(
                          color: Colors.yellow.shade900, letterSpacing: -1),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showUseSameShopProductsDialog(BuildContext context) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          height: 230,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.yellow.shade100,
                    borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Icon(
                    Iconsax.alarm,
                    color: Colors.yellow.shade900,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Text(
                "Votre panier doit contenir que des produits du même supermarché.",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 20,
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.yellow.shade100,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    child: Text(
                      "Modifier mon panier",
                      style: TextStyle(
                          color: Colors.yellow.shade900, letterSpacing: -1),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showUsedErrorDialog(BuildContext context) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          height: 230,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Icon(
                    Iconsax.close_circle,
                    color: Colors.red.shade900,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Text(
                "Erreur l'ors de l'inscription, Veillez réessayer plûtard",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 20,
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            const Home() // Naviguer vers la page de connexion
                        ),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    child: Text(
                      "Réessayer",
                      style: TextStyle(
                          color: Colors.red.shade900, letterSpacing: -1),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showBadEmailProvide(BuildContext context) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          height: 230,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Icon(
                    Iconsax.close_circle,
                    color: Colors.red.shade900,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Text(
                "Veuiilez fournir une adresse e-mail valide.",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 20,
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    child: Text(
                      "Réessayer",
                      style: TextStyle(
                          color: Colors.red.shade900, letterSpacing: -1),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showBadOTPDialog(BuildContext context) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          height: 230,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Icon(
                    Iconsax.close_circle,
                    color: Colors.red.shade900,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Text(
                "Code OTP incorrect, veuillez réessayer",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 20,
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    child: Text(
                      "Réessayer",
                      style: TextStyle(
                          color: Colors.red.shade900, letterSpacing: -1),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showNotConnectedDialog(BuildContext context) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          height: 230,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Icon(
                    Iconsax.close_circle,
                    color: Colors.red.shade900,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Text(
                "Vous devez être connecté pour modifier votre profil.",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 20,
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const LoginUsers(), // Naviguer vers la page de connexion
                    ),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    child: Text(
                      "Me connecter",
                      style: TextStyle(color: Colors.red.shade900),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showShopAllFormRequiredDialog(BuildContext context) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          height: 230,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Icon(
                    Iconsax.close_circle,
                    color: Colors.red.shade900,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Text(
                "Veuillez remplir tous les champs",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 20,
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    child: Text(
                      "Réessayer",
                      style: TextStyle(color: Colors.red.shade900),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showUsedNetworkDialog(BuildContext context) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          height: 230,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Icon(
                    Iconsax.cloud_cross,
                    color: Colors.red.shade900,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Text(
                "Erreur de connexion au serveur, réessayer plûtard",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 20,
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            const Home() // Naviguer vers la page de connexion
                        ),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    child: Text(
                      "Réessayer",
                      style: TextStyle(
                          color: Colors.red.shade900, letterSpacing: -1),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showBadCredentialsDialog(BuildContext context) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          height: 230,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Icon(
                    Iconsax.cloud_cross,
                    color: Colors.red.shade900,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Text(
                "E-mail ou mot de passe incorrect, veuillez réessayer",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 20,
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    child: Text(
                      "Réessayer",
                      style: TextStyle(color: Colors.red.shade900),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showConfirmDelivereDialog(
  BuildContext context,
  TextEditingController codeController,
  Future<void> Function(String) onConfirm,
) {
  final formKey = GlobalKey<FormState>();

  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: Form(
          key: formKey,
          child: SizedBox(
            height: 320,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(
                      color: Colors.yellow.shade100,
                      borderRadius: BorderRadius.circular(50)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Icon(
                      Iconsax.lock,
                      color: Colors.yellow.shade900,
                      size: 40,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  "Veuillez confirmer la livraison de la commande par le code de retrait du client.",
                  style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                      letterSpacing: -1),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: codeController,
                  style: const TextStyle(
                    letterSpacing: -1,
                    fontSize: 14.0,
                  ),
                  cursorColor: Colors.amber.shade900,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                      filled: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      prefixIcon: Icon(
                        Iconsax.lock,
                        color: Colors.grey.shade500,
                      ),
                      labelText: "Code de retrait",
                      labelStyle: TextStyle(
                        color: Colors.grey.shade500,
                        letterSpacing: -1,
                        fontSize: 14.0,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      fillColor: Colors.grey.shade100),
                  validator: (value) {
                    if (value == null || value.isEmpty || value.length < 6) {
                      return 'Veuillez entrer un code valide';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: () async {
                    if (formKey.currentState!.validate()) {
                      await onConfirm(codeController.text);
                      codeController.clear();
                      Navigator.pop(context);
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                        color: Colors.amber.shade100,
                        borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 12),
                    child: Text(
                      "Valider",
                      style: TextStyle(
                          color: Colors.amber.shade900, letterSpacing: -1),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

void showDeliverOrderDetails(
    BuildContext context, Order order, VoidCallback onPress) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Détails de la commande",
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: -1),
            textAlign: TextAlign.center),
        content: SingleChildScrollView(
          // Ajout du SingleChildScrollView
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9, // Largeur définie
            constraints: BoxConstraints(
              maxHeight:
                  MediaQuery.of(context).size.height * 0.8, // Hauteur max
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min, // Important
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 10,
                ),
                Text(
                  'Client : ${order.products[0].userName}',
                  style: TextStyle(
                      color: Colors.grey.shade900,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      letterSpacing: -1),
                  textAlign: TextAlign.center,
                ),
                SizedBox(
                  height: 5,
                ),
                Text(
                  'Contact : ${order.products[0].userPhone}',
                  style: TextStyle(
                      color: Colors.grey.shade900,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      letterSpacing: -1),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(
                  height: 20,
                ),
                Row(
                  children: [
                    Icon(Icons.pin_drop,
                        size: 20, color: Colors.amber.shade900),
                    SizedBox(
                      width: 10,
                    ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.55,
                      child: Text(
                        order.products[0].shopName,
                        style: TextStyle(fontSize: 14, letterSpacing: -1),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
                Icon(Icons.more_vert, size: 20, color: Colors.grey.shade600),
                Row(
                  children: [
                    Icon(Icons.pin_invoke_rounded,
                        size: 20, color: Colors.amber.shade900),
                    SizedBox(
                      width: 10,
                    ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.55,
                      child: Text(
                        order.deliveryAdress,
                        style: TextStyle(fontSize: 14, letterSpacing: -1),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
                Divider(
                  color: Colors.grey.shade500,
                  thickness: 1,
                ),
                SizedBox(
                  height: 10,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Articles',
                      style: TextStyle(
                          color: Colors.grey.shade800,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -1),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      '${order.products.length} article(s)',
                      style: TextStyle(
                          color: Colors.grey.shade800,
                          fontSize: 14,
                          letterSpacing: -1),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
                SizedBox(
                  height: 10,
                ),
                Flexible(
                  // Envelopper la ListView dans un Flexible
                  child: Container(
                    height: order.products.length *
                        80.0, // Hauteur fixe par élément
                    constraints: BoxConstraints(
                      maxHeight: 300, // Hauteur maximum pour la ListView
                    ),
                    child: ListView.builder(
                        shrinkWrap: true, // Important
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: order.products.length,
                        itemBuilder: (context, index) {
                          return Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(10)),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16.0, vertical: 8.0),
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(5),
                                child: Image.memory(
                                  base64Decode(order.products[index].photo),
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              title: Text(
                                order.products[index].name,
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    letterSpacing: -1),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                              trailing: Container(
                                decoration: BoxDecoration(
                                    color: Colors.amber.shade900,
                                    borderRadius: BorderRadius.circular(5)),
                                child: Padding(
                                  padding: const EdgeInsets.all(5.0),
                                  child: Text(
                                    '${order.products[index].nb * order.products[index].price} FCFA',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        letterSpacing: -1),
                                  ),
                                ),
                              ),
                              subtitle: Text(
                                '${order.products[index].rayon} -  ${order.products[index].categorie}',
                                style: TextStyle(
                                    color: Colors.grey.shade800,
                                    fontSize: 12,
                                    letterSpacing: -1),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                          );
                        }),
                  ),
                ),
                SizedBox(
                  height: 10,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      height: 40,
                      width: MediaQuery.of(context).size.width * 0.3,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            side: BorderSide(
                                color: Colors.amber.shade900, width: 1),
                            borderRadius: BorderRadius.circular(15.0),
                          ),
                        ),
                        onPressed: () {
                          onPress();
                          Navigator.pop(context);
                        },
                        child: Text(
                          'Refusé',
                          style: TextStyle(
                              fontSize: 16.0,
                              color: Colors.amber.shade900,
                              letterSpacing: -1),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 40,
                      width: MediaQuery.of(context).size.width * 0.3,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber.shade900,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15.0),
                          ),
                        ),
                        onPressed: () async {
                          OrderService orderService = OrderService();
                          await orderService.acceptOrder(order.id);
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      TripRoad(order: order)));
                        },
                        child: Text(
                          "Accepté",
                          style: TextStyle(
                              fontSize: 16.0,
                              color: Colors.white,
                              letterSpacing: -1),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

void showMissingCredentialsDialog(BuildContext context) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          height: 230,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Icon(
                    Iconsax.close_circle,
                    color: Colors.red.shade900,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Téléphone et mot de passe requis",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    child: Text(
                      "Réessayer",
                      style: TextStyle(
                          color: Colors.red.shade900, letterSpacing: -1),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showShopNotAuthorizedDialog(BuildContext context) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: SizedBox(
          height: 230,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(50)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Icon(
                    Iconsax.warning_2,
                    color: Colors.orange.shade900,
                    size: 40,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Votre compte n'est pas autorisé à se connecter",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.orange.shade100,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                    child: Text(
                      "Compris",
                      style: TextStyle(
                          color: Colors.orange.shade900, letterSpacing: -1),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

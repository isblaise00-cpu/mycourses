import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:mycourses_delivere/services/order_service.dart';
import 'package:mycourses_delivere/views/home_delivere.dart';
import 'package:mycourses_delivere/views/authentication/login.dart';
import 'package:mycourses_delivere/views/trip_road/trip_road.dart';

const String google_api_key = "AIzaSyDIDbRA0VEf-LXp_E_jwlp8kJ0gNgUaWA0";

class Constants {
  static String uri = 'https://api.mycourses-shop.com';
  //http://192.168.239.201:5000';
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

class DeliveryConstants {
  static String uri = '${Constants.uri}/api/delivery';
}

class OrdersConstants {
  static String uri = '${Constants.uri}/api/order';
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
                  Navigator.pushReplacement(context,
                      MaterialPageRoute(builder: (_) => LoginDelivere()));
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
                onTap: () {},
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
                          const LoginDelivere(), // Naviguer vers la page de connexion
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
                "Ce numéro de téléphone est déjà associer à un utilisateur Veuillez réessayer avec une autre.",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -0.5),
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
                          color: Colors.yellow.shade900, letterSpacing: -0.5),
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
                    letterSpacing: -0.5),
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
                            const LoginDelivere() // Naviguer vers la page de connexion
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
                          color: Colors.red.shade900, letterSpacing: -0.5),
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
                    letterSpacing: -0.5),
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
                          color: Colors.red.shade900, letterSpacing: -0.5),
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
                    letterSpacing: -0.5),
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
                        builder: (context) => const HomeDelivere(
                            token: '') // Naviguer vers la page de connexion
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
                          color: Colors.green.shade900, letterSpacing: -0.5),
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
                    letterSpacing: -0.5),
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
                          const LoginDelivere(), // Naviguer vers la page de connexion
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
                    letterSpacing: -0.5),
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
                              color: Colors.grey.shade900, letterSpacing: -0.5),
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
                              color: Colors.grey.shade900, letterSpacing: -0.5),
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
                "Numéro de téléphone ou mot de passe incorrect, veuillez réessayer",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -0.5),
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

void showPhoneNotFoundDialog(BuildContext context) {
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
                "Aucun compte associé à ce numéro de téléphone.",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -0.5),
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
                          color: Colors.yellow.shade900, letterSpacing: -0.5),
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
                "Erreur de réseau, veuillez réessayer plus tard.",
                style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    letterSpacing: -0.5),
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
                          color: Colors.yellow.shade900, letterSpacing: -0.5),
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

import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:mycourse_app/bottomnav.dart';
import 'package:mycourse_app/services/socket_service.dart';
import 'package:mycourse_app/views/Store/login_store.dart';
import 'package:mycourse_app/views/livreur/home_delivere.dart';
import 'package:mycourse_app/views/livreur/login.dart';
import 'package:mycourse_app/views/users_views/authentification/loginUsers.dart';
import 'package:mycourse_app/views/visitor_views/acceuil/acceuil.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Menu extends StatefulWidget {
  const Menu({super.key});

  @override
  State<Menu> createState() => _MenuState();
}

class _MenuState extends State<Menu> {
  bool isExpired = false;
  bool isExpiredDelivere = false;
  String? tokenDelivere;
  String? token;

  @override
  void initState() {
    _checkToken();
    _checkTokenDelivere();
    print('ExpiredDelivere: $isExpiredDelivere');
    print('ExpiredUser: $isExpired');
    super.initState();
  }

  Future<void> _checkToken() async {
    final prefs = await SharedPreferences.getInstance();
    final soredToken =
        prefs.getString('user_token'); // Récupération du token stocké
    final userId = prefs.getString('user_id');
    if (soredToken != null && !JwtDecoder.isExpired(soredToken)) {
      await connectAndJoinRoom(soredToken, userId!, 'client');
      setState(() {
        isExpired = false;
        token = soredToken;
      });
    } else {
      // Si le token est expiré, rediriger vers la page de connexion
      setState(() {
        isExpired = true;
      });
    }
  }

  Future<void> _checkTokenDelivere() async {
    final prefs = await SharedPreferences.getInstance();
    final soredToken =
        prefs.getString('delivere_token'); // Récupération du token stocké
    final userId = prefs.getString('delivere_id');
    print(userId);
    if (soredToken != null && !JwtDecoder.isExpired(soredToken)) {
      await connectAndJoinRoom(soredToken, userId!, 'livreur');
      setState(() {
        isExpiredDelivere = false;
        tokenDelivere = soredToken;
      });
    } else {
      // Si le token est expiré, rediriger vers la page de connexion
      setState(() {
        isExpiredDelivere = true;
      });
    }
  }

  Future<void> connectAndJoinRoom(
      String token, String userId, String userType) async {
    final socketService = SocketService();

    // Établir la connexion si nécessaire
    if (!socketService.isConnected()) {
      socketService.connect();

      // Attendre que la connexion soit établie
      await Future.delayed(Duration(milliseconds: 500));
    }

    // Si le socket est connecté, essayer de rejoindre directement la room
    if (socketService.isConnected()) {
      socketService.joinDirectRoom(token, userType, userId);

      print("Socket initialisé pour $userType avec ID $userId");
    } else {
      print("Échec de la connexion socket");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => VisitorScreen()),
                );
              },
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.5),
                      spreadRadius: 5,
                      blurRadius: 7,
                      offset: const Offset(
                          0, 3), // Position de l'ombre (horizontal, vertical)
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Iconsax.user,
                      color: Colors.amber.shade600,
                      size: 35,
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Text("Visiteurs",
                        style: TextStyle(
                            color: Colors.amber.shade600,
                            fontSize: 15,
                            letterSpacing: -1)),
                  ],
                ),
              ),
            ),
            const SizedBox(
              width: 20,
            ),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => isExpired
                        ? LoginUsers()
                        : BottomNav(
                            token: token ?? '',
                          ),
                  ),
                );
              },
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.5),
                      spreadRadius: 5,
                      blurRadius: 7,
                      offset: const Offset(
                          0, 3), // Position de l'ombre (horizontal, vertical)
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Iconsax.user_tick,
                      color: Colors.amber.shade600,
                      size: 35,
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Text("Clients",
                        style: TextStyle(
                            color: Colors.amber.shade600,
                            fontSize: 15,
                            letterSpacing: -1))
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(
          height: 20,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginStore()),
                );
              },
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.5),
                      spreadRadius: 5,
                      blurRadius: 7,
                      offset: const Offset(
                          0, 3), // Position de l'ombre (horizontal, vertical)
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Iconsax.shop,
                      color: Colors.amber.shade600,
                      size: 35,
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Text("Supermarché",
                        style: TextStyle(
                            color: Colors.amber.shade600,
                            fontSize: 15,
                            letterSpacing: -1))
                  ],
                ),
              ),
            ),
            const SizedBox(
              width: 20,
            ),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => isExpiredDelivere
                          ? LoginDelivere()
                          : HomeDelivere(
                              token: tokenDelivere ?? '',
                            )),
                );
              },
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.5),
                      spreadRadius: 5,
                      blurRadius: 7,
                      offset: const Offset(
                          0, 3), // Position de l'ombre (horizontal, vertical)
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Iconsax.truck,
                      color: Colors.amber.shade600,
                      size: 35,
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Text("Livreurs",
                        style: TextStyle(
                            color: Colors.amber.shade600,
                            fontSize: 15,
                            letterSpacing: -1))
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

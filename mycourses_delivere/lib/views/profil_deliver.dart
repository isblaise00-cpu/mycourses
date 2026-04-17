import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:iconsax/iconsax.dart';
import 'package:mycourses_delivere/services/auth_service.dart';
import 'package:mycourses_delivere/services/order_service.dart';
import 'package:mycourses_delivere/utils/constants.dart';
import 'package:mycourses_delivere/views/course_completed.dart';
import 'package:mycourses_delivere/views/home_delivere.dart';
import 'package:mycourses_delivere/views/passwordReset/forgot_password_email_livreur.dart';

class ProfilDeliver extends StatefulWidget {
  const ProfilDeliver({super.key, required this.token});
  final String token;

  @override
  State<ProfilDeliver> createState() => _ProfilDeliverState();
}

class _ProfilDeliverState extends State<ProfilDeliver> {
  Map<String, dynamic>? userData;
  final OrderService _orderService = OrderService();
  final AuthService _authService = AuthService();
  late Future<List<Order>> _ordersFuture = Future.value([]);
  bool _isLoading = true;
  int _ordersCount = 0;
  int _allOrdersCount = 0;
  List<dynamic> favoritePlace = [];

  Future<void> fetchUserData() async {
    if (widget.token.isEmpty) {
      print("Aucun token fourni");
      Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => HomeDelivere(token: ''),
          ));
      return;
    }

    try {
      final url = Uri.parse('${DeliveryConstants.uri}/data');
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer ${widget.token}',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (mounted) {
          setState(() {
            userData = data['delivere'];
            print(userData);
            if (userData != null) {
              _ordersFuture =
                  _orderService.getDeliverEndOrdersDaily(userData!['id']);
              _ordersFuture.then((orders) {
                setState(() {
                  _ordersCount = orders.length;
                });
              });
              _ordersFuture =
                  _orderService.getDeliverEndOrdersAll(userData!['id']);
              _ordersFuture.then((orders) {
                setState(() {
                  _allOrdersCount = orders.length;
                });
              });
            }
            _isLoading = false;
          });
        }
      } else {
        print('Erreur: ${response.statusCode}');
        setState(() => _isLoading = false);
      }
    } catch (e) {
      print('Erreur réseau: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    fetchUserData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.amber.shade100,
          title: Text('Profil',
              style: TextStyle(
                  letterSpacing: -0.5,
                  fontWeight: FontWeight.bold,
                  fontSize: 16)),
        ),
        body: _isLoading
            ? Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: fetchUserData,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(children: [
                        Container(
                          height: MediaQuery.of(context).size.height * 0.18,
                          decoration: BoxDecoration(
                            color: Colors.amber.shade100,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 0),
                                  child: Row(
                                    children: [
                                      Container(
                                        decoration: BoxDecoration(
                                          color: Colors.amber.shade900,
                                          borderRadius:
                                              BorderRadius.circular(50),
                                        ),
                                        child: Padding(
                                          padding: EdgeInsets.all(5.0),
                                          child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(50),
                                              child: Image.network(
                                                '${Constants.uri}/images/${userData?['profil_photo_path'].replaceFirst('uploads/images/', '')}',
                                                fit: BoxFit.cover,
                                                height: 80,
                                                width: 80,
                                              )),
                                        ),
                                      ),
                                      SizedBox(width: 10),
                                      Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              widget.token.isNotEmpty &&
                                                      widget.token.isNotEmpty &&
                                                      userData != null
                                                  ? userData!['name']
                                                          ?.toString() ??
                                                      'Nom de l\'utilisateur'
                                                  : 'Nom de l\'utilisateur',
                                              style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  letterSpacing: -0.1),
                                              overflow: TextOverflow.ellipsis,
                                              maxLines: 1,
                                            ),
                                            Text(
                                              widget.token.isNotEmpty &&
                                                      widget.token.isNotEmpty &&
                                                      userData != null
                                                  ? userData!['phone']
                                                          ?.toString() ??
                                                      '+226 07010701'
                                                  : '+226 07010701',
                                              style: TextStyle(
                                                  letterSpacing: -1,
                                                  fontSize: 14),
                                            ),
                                            Text(
                                              widget.token.isNotEmpty &&
                                                      widget.token.isNotEmpty &&
                                                      userData != null
                                                  ? userData!['adresse'] ??
                                                      'Saaba'
                                                  : 'Saaba',
                                              style: TextStyle(
                                                  letterSpacing: -1,
                                                  fontSize: 14),
                                              overflow: TextOverflow.ellipsis,
                                              maxLines: 1,
                                            ),
                                            Text(
                                              widget.token.isNotEmpty &&
                                                      widget.token.isNotEmpty &&
                                                      userData != null
                                                  ? userData!['email'] ??
                                                      'support@qlluscom.com'
                                                  : 'support@qlluscom.com',
                                              style: TextStyle(
                                                  letterSpacing: -1,
                                                  fontSize: 14),
                                              overflow: TextOverflow.ellipsis,
                                              maxLines: 1,
                                            )
                                          ]),
                                      Spacer(),
                                      GestureDetector(
                                          onTap: () {
                                            if (widget.token.isNotEmpty &&
                                                widget.token.isNotEmpty &&
                                                userData != null) {
                                            } else {
                                              showNotConnectedDialog(context);
                                            }
                                          },
                                          child: Container(
                                              decoration: BoxDecoration(
                                                color: Colors.amber.shade900,
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: const Padding(
                                                padding: EdgeInsets.all(8.0),
                                                child: Text('Editer',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      letterSpacing: -0.5,
                                                      fontSize: 12,
                                                    )),
                                              )))
                                    ],
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                              left: 20, right: 20, top: 115),
                          child: Container(
                            height: 130,
                            width: MediaQuery.of(context).size.width,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.shade300,
                                  blurRadius: 3,
                                  spreadRadius: 2,
                                )
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 10),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 5),
                                  child: Text(
                                    'Statistiques journalier',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: -1),
                                  ),
                                ),
                                Divider(
                                    color: Colors.grey.shade700,
                                    thickness: 0.5,
                                    height: 3),
                                SizedBox(height: 10),
                                Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 20),
                                    child: Row(children: [
                                      Column(
                                        children: [
                                          Text(
                                            _ordersCount.toString(),
                                            style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: -1),
                                          ),
                                          Text(
                                            'Courses du jour',
                                            style: TextStyle(
                                                fontSize: 14,
                                                letterSpacing: -1,
                                                color: Colors.grey.shade700),
                                          ),
                                        ],
                                      ),
                                      Spacer(),
                                      Column(
                                        children: [
                                          Text(
                                            '${_ordersCount * 1000}F CFA',
                                            style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: -1),
                                          ),
                                          Text(
                                            'Recette du jour',
                                            style: TextStyle(
                                                fontSize: 14,
                                                letterSpacing: -1,
                                                color: Colors.grey.shade700),
                                          ),
                                        ],
                                      ),
                                      Spacer(),
                                      Column(
                                        children: [
                                          Text(
                                            '${_allOrdersCount * 1000}F CFA',
                                            style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: -1),
                                          ),
                                          Text(
                                            'Recette total',
                                            style: TextStyle(
                                                fontSize: 14,
                                                letterSpacing: -1,
                                                color: Colors.grey.shade700),
                                          ),
                                        ],
                                      ),
                                    ])),
                              ],
                            ),
                          ),
                        ),
                      ]),
                      SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Paramètres',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -1),
                            ),
                            Divider(
                                color: Colors.grey.shade700,
                                thickness: 0.5,
                                height: 3),
                            ListView(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              children: [
                                ListTile(
                                  visualDensity: VisualDensity(vertical: -2),
                                  leading: Icon(Iconsax.password_check),
                                  title: Text('Changer de mot de passe',
                                      style: TextStyle(
                                          letterSpacing: -1, fontSize: 14)),
                                  trailing: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.amber.shade100,
                                      borderRadius: BorderRadius.circular(50),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Icon(Iconsax.arrow_right,
                                          size: 20,
                                          color: Colors.amber.shade900),
                                    ),
                                  ),
                                  onTap: () {
                                    if (widget.token.isNotEmpty &&
                                        widget.token.isNotEmpty &&
                                        userData != null) {
                                    } else {
                                      showNotConnectedDialog(context);
                                    }
                                  },
                                ),
                                ListTile(
                                  visualDensity: VisualDensity(vertical: -2),
                                  leading: Icon(Iconsax.notification),
                                  title: Text('Notifications',
                                      style: TextStyle(
                                          letterSpacing: -1, fontSize: 14)),
                                  trailing: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.amber.shade100,
                                      borderRadius: BorderRadius.circular(50),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Icon(Iconsax.arrow_right,
                                          size: 20,
                                          color: Colors.amber.shade900),
                                    ),
                                  ),
                                  onTap: () {
                                    if (widget.token.isNotEmpty &&
                                        widget.token.isNotEmpty &&
                                        userData != null) {
                                    } else {
                                      showNotConnectedDialog(context);
                                    }
                                  },
                                ),
                                ListTile(
                                  visualDensity: VisualDensity(vertical: -2),
                                  leading: Icon(Iconsax.shopping_bag),
                                  title: Text('Courses terminées',
                                      style: TextStyle(
                                          letterSpacing: -1, fontSize: 14)),
                                  trailing: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.amber.shade100,
                                      borderRadius: BorderRadius.circular(50),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Icon(Iconsax.arrow_right,
                                          size: 20,
                                          color: Colors.amber.shade900),
                                    ),
                                  ),
                                  onTap: () {
                                    if (widget.token.isNotEmpty &&
                                        widget.token.isNotEmpty &&
                                        userData != null) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) =>
                                                CourseCompleted(
                                                  userId: userData?['id'],
                                                )),
                                      );
                                    } else {
                                      showNotConnectedDialog(context);
                                    }
                                  },
                                ),
                              ],
                            ),
                            SizedBox(height: 10),
                            const Text(
                              'Support',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -1),
                            ),
                            Divider(
                                color: Colors.grey.shade700,
                                thickness: 0.5,
                                height: 3),
                            ListView(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              children: [
                                ListTile(
                                  visualDensity: VisualDensity(vertical: -2),
                                  leading: Icon(Iconsax.info_circle),
                                  title: Text('A propos de nous',
                                      style: TextStyle(
                                          letterSpacing: -1, fontSize: 14)),
                                  trailing: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.amber.shade100,
                                      borderRadius: BorderRadius.circular(50),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Icon(Iconsax.arrow_right,
                                          size: 20,
                                          color: Colors.amber.shade900),
                                    ),
                                  ),
                                  onTap: () {
                                    if (widget.token.isNotEmpty &&
                                        widget.token.isNotEmpty &&
                                        userData != null) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) =>
                                                ForgotPasswordEmailDelivere()),
                                      );
                                    } else {
                                      showNotConnectedDialog(context);
                                    }
                                  },
                                ),
                                ListTile(
                                  visualDensity: VisualDensity(vertical: -2),
                                  leading: Icon(Iconsax.lock),
                                  title: Text('Politique de confidentialité',
                                      style: TextStyle(
                                          letterSpacing: -1, fontSize: 14)),
                                  trailing: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.amber.shade100,
                                      borderRadius: BorderRadius.circular(50),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Icon(Iconsax.arrow_right,
                                          size: 20,
                                          color: Colors.amber.shade900),
                                    ),
                                  ),
                                  onTap: () {
                                    if (widget.token.isNotEmpty &&
                                        widget.token.isNotEmpty &&
                                        userData != null) {
                                    } else {
                                      showNotConnectedDialog(context);
                                    }
                                  },
                                ),
                                ListTile(
                                  visualDensity: VisualDensity(vertical: -2),
                                  leading: Icon(Iconsax.shield_search),
                                  title: Text('Conditions d\'utilisation',
                                      style: TextStyle(
                                          letterSpacing: -1, fontSize: 14)),
                                  trailing: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.amber.shade100,
                                      borderRadius: BorderRadius.circular(50),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Icon(Iconsax.arrow_right,
                                          size: 20,
                                          color: Colors.amber.shade900),
                                    ),
                                  ),
                                  onTap: () {
                                    if (widget.token.isNotEmpty &&
                                        widget.token.isNotEmpty &&
                                        userData != null) {
                                    } else {
                                      showNotConnectedDialog(context);
                                    }
                                  },
                                ),
                                ListTile(
                                  visualDensity: VisualDensity(vertical: -2),
                                  leading: Icon(Iconsax.message_question),
                                  title: Text('FAQ',
                                      style: TextStyle(
                                          letterSpacing: -1, fontSize: 14)),
                                  trailing: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.amber.shade100,
                                      borderRadius: BorderRadius.circular(50),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Icon(Iconsax.arrow_right,
                                          size: 20,
                                          color: Colors.amber.shade900),
                                    ),
                                  ),
                                  onTap: () {
                                    if (widget.token.isNotEmpty &&
                                        widget.token.isNotEmpty &&
                                        userData != null) {
                                    } else {
                                      showNotConnectedDialog(context);
                                    }
                                  },
                                ),
                                ListTile(
                                  visualDensity: VisualDensity(vertical: -2),
                                  leading: Icon(Iconsax.mobile),
                                  title: Text('Contactez-nous',
                                      style: TextStyle(
                                          letterSpacing: -1, fontSize: 14)),
                                  trailing: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.amber.shade100,
                                      borderRadius: BorderRadius.circular(50),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Icon(Iconsax.arrow_right,
                                          size: 20,
                                          color: Colors.amber.shade900),
                                    ),
                                  ),
                                  onTap: () {
                                    if (widget.token.isNotEmpty &&
                                        widget.token.isNotEmpty &&
                                        userData != null) {
                                    } else {
                                      showNotConnectedDialog(context);
                                    }
                                  },
                                ),
                              ],
                            ),
                            SizedBox(height: 20),
                            SizedBox(
                              height: 50,
                              width: 400,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15.0),
                                    side: BorderSide(
                                        color: Colors.amber.shade900,
                                        width: 1.0),
                                  ),
                                ),
                                onPressed: () {
                                  showLogOutDialog(
                                    context,
                                    () async {
                                      return await _authService.signOutDelivere(
                                          context: context);
                                    },
                                  );
                                },
                                child: _isLoading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        "DECONNEXION",
                                        style: TextStyle(
                                            fontSize: 14.0,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.amber.shade900,
                                            letterSpacing: -1),
                                      ),
                              ),
                            ),
                            SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ));
  }
}

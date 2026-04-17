import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:iconsax/iconsax.dart';
import 'package:mycourse_app/components/pick_favorite_place.dart';
import 'package:mycourse_app/services/auth_service.dart';
import 'package:mycourse_app/services/order_service.dart';
import 'package:mycourse_app/utils/constant.dart';
import 'package:mycourse_app/views/users_views/editUser/edit_user.dart';
import 'package:mycourse_app/views/users_views/passwordReset/reset_password.dart';
import 'package:mycourse_app/views/users_views/profil/notification.dart';
import 'package:mycourse_app/views/users_views/profil/orders_list.dart';

class Profil extends StatefulWidget {
  const Profil({super.key, required this.token});
  final String token;

  @override
  State<Profil> createState() => _ProfilState();
}

class _ProfilState extends State<Profil> {
  Map<String, dynamic>? userData;
  final OrderService _orderService = OrderService();
  final AuthService _authService = AuthService();
  late Future<List<Order>> _ordersFuture = Future.value([]);

  bool _isLoading = true;
  int _ordersCount = 0;
  List<dynamic> favoritePlace = [];

  Future<void> fetchUserData() async {
    if (widget.token.isEmpty) {
      print("Aucun token fourni");
      return;
    }

    try {
      final url = Uri.parse('${UsersAuthConstants.uri}/user');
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
            userData = data['user'];
            if (userData != null)  {
              _ordersFuture = _orderService.getUserOrders(userData!['id']);
              _ordersFuture.then((orders) {
                setState(() {
                  _ordersCount = orders.length;
                });
              });
              
            }
            _isLoading = false;
          });
        }
        final favoritePlaces = await getFavoritePlace(userData!['id']);
if (mounted) {
  setState(() {
    favoritePlace = favoritePlaces;
    print('Lieux favoris: $favoritePlace');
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

  Future<List<dynamic>> getFavoritePlace(int userId) async {
  final url = Uri.parse('${FavoritePlaceConstants.uri}/places/$userId');
  try {
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer ${widget.token}',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['places'] ?? [];
    } else {
      print('Erreur : ${response.statusCode}');
      return [];
    }
  } catch (e) {
    print('Erreur lors de l\'appel API : $e');
    return [];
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
        body: _isLoading
            ? Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: fetchUserData,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [ Container(
                          height: MediaQuery.of(context).size.height * 0.20,
                          decoration: BoxDecoration(
                            color: Colors.amber.shade100,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Row(
                              children: [
                                Stack(
                                  children: [
                                    Container(
                                      height: 85,
                                      width: 85,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(50),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 2.5, vertical: 2),
                                      child: Container(
                                        height: 80,
                                        width: 80,
                                        decoration: BoxDecoration(
                                          color: Colors.amber.shade900,
                                          borderRadius: BorderRadius.circular(50),
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 7),
                                      child: Container(
                                        height: 70,
                                        width: 70,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(50),
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 22, vertical: 20),
                                      child: Icon(
                                        Iconsax.user,
                                        size: 40,
                                        color: Colors.amber.shade900,
                                      ),
                                    )
                                  ],
                                ),
                                SizedBox(width: 20),
                                Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.token.isNotEmpty &&
                                                widget.token.isNotEmpty &&
                                                userData != null
                                            ? userData!['name']?.toString() ??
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
                                            ? userData!['phone']?.toString() ??
                                                '+226 07010701'
                                            : '+226 07010701',
                                        style: TextStyle(
                                            letterSpacing: -1, fontSize: 14),
                                      ),
                                      Text(
                                        widget.token.isNotEmpty &&
                                                widget.token.isNotEmpty &&
                                                userData != null
                                            ? userData!['adresse'] ?? 'Saaba'
                                            : 'Saaba',
                                        style: TextStyle(
                                            letterSpacing: -1, fontSize: 14),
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
                                            letterSpacing: -1, fontSize: 14),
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
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) => EditUser(
                                                  userData: userData,
                                                  token: widget.token)),
                                        );
                                      } else {
                                        showNotConnectedDialog(context);
                                      }
                                    },
                                    child: Container(
                                      
                                        decoration: BoxDecoration(
                                          color: Colors.amber.shade900,
                                          borderRadius: BorderRadius.circular(5),
                                        ),
                                        child: const Padding(
                                            padding: EdgeInsets.all(5.0),
                                            child: Row(
                                              children: [
                                                Icon(Iconsax.edit,
                                                    size: 20,
                                                    color: Colors.white),
                                                SizedBox(width: 10),
                                                Text('Editer',
                                                    style: TextStyle(
                                                        color: Colors.white,
                                                        letterSpacing: -1,
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.bold)),
                                              ],
                                            ))))
                              ],
                            ),
                          ),
                        ),

                      Padding(
                        padding: const EdgeInsets.only(left: 20, right: 20, top: 145),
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
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                                child: Text(
                                  'Statistiques',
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
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                child: Row(
                                  children: [
                                    Column(
                                      children: [
                                        Text(
                                          '$_ordersCount',
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: -1),
                                        ),
                                        Text(
                                          'Commandes',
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
                                          '${favoritePlace.length}',
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: -1),
                                        ),
                                        Text(
                                          'Lieux favoris',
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
                                          '0',
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: -1),
                                        ),
                                        Text(
                                          'Notifications',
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
                     
                     ] ),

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
                                style: TextStyle(letterSpacing: -1, fontSize: 14)),
                            trailing: Container(
                              decoration: BoxDecoration(
                                color: Colors.amber.shade100,
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Icon(Iconsax.arrow_right, size: 20,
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
                                          ResetPassword(token: widget.token)),
                                );
                              } else {
                                showNotConnectedDialog(context);
                              }
                            },
                          ),
                          ListTile(
                            visualDensity: VisualDensity(vertical: -2),
                            leading: Icon(Iconsax.notification),
                            title: Text('Notifications',
                                style: TextStyle(letterSpacing: -1, fontSize: 14)),
                            trailing: Container(
                              decoration: BoxDecoration(
                                color: Colors.amber.shade100,
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Icon(Iconsax.arrow_right, size: 20,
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
                                          NotificationList(token: widget.token)),
                                );
                              } else {
                                showNotConnectedDialog(context);
                              }
                            },
                          ),
                          ListTile(
                            visualDensity: VisualDensity(vertical: -2),
                            leading: Icon(Iconsax.shopping_bag),
                            title: Text('Commandes',
                                style: TextStyle(letterSpacing: -1, fontSize: 14)),
                            trailing: Container(
                              decoration: BoxDecoration(
                                color: Colors.amber.shade100,
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Icon(Iconsax.arrow_right, size: 20,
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
                                          OrdersList(userId: userData!['id'],)),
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
                              'Lieux favoris',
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
                            leading: Icon(Iconsax.location),
                            title: Text('Définir un lieu favori',
                                style: TextStyle(letterSpacing: -1, fontSize: 14)),
                            trailing: Container(
                              decoration: BoxDecoration(
                                color: Colors.amber.shade100,
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Icon(Iconsax.arrow_right, size: 20,
                                    color: Colors.amber.shade900),
                              ),
                            ),
                            onTap:()  {
                               Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => PickFavoritePlace(userId: userData!['id'],),
                                ),
                              );

                            },
                          ),
                           ListTile(
                            visualDensity: VisualDensity(vertical: -2),
                            leading: Icon(Iconsax.map),
                            title: Text('Mes lieux favoris',
                                style: TextStyle(letterSpacing: -1, fontSize: 14)),
                            trailing: Container(
                              decoration: BoxDecoration(
                                color: Colors.amber.shade100,
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Icon(Iconsax.arrow_right,size: 20,
                                    color: Colors.amber.shade900),
                              ),
                            ),
                            onTap: () {
                              showModalBottomSheet(
                                        backgroundColor: Colors.white,
                                        context: context,
                                        shape: const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.only(
                                              topLeft: Radius.circular(15),
                                              topRight: Radius.circular(15)),
                                        ),
                                        builder: (BuildContext context) {
                                          return SizedBox(
                                              height: MediaQuery.of(context)
                                                      .size
                                                      .height *
                                                  0.8,
                                              child: Padding(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      vertical: 20,
                                                      horizontal: 15),
                                                  child: Column(children: [
                                                    Container(
                                                      height: 6,
                                                      width: 60,
                                                      decoration: BoxDecoration(
                                                          color: Colors.grey,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      20)),
                                                    ),
                                                    const SizedBox(
                                                      height: 30,
                                                    ),
                                                    Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          const Text(
                                                            "Mes lieux favoris",
                                                            style: TextStyle(
                                                                fontSize: 16,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                letterSpacing:
                                                                    -1),
                                                          ),
                                                          Divider(
                                                            color: Colors
                                                                .grey.shade600,
                                                            thickness: 0.5,
                                                            height: 3,
                                                          ),
                                                          const SizedBox(
                                                            height: 20,
                                                          ),
                                                         favoritePlace.isEmpty? Text('Aucun lieu favori enregistré', style: TextStyle(fontSize: 14, letterSpacing: -1),)
                                                          :SizedBox(
                                                            height: MediaQuery.of(
                                                                        context)
                                                                    .size
                                                                    .height *
                                                                0.4,
                                                            child: ListView
                                                                .builder(
                                                              itemCount:
                                                                  favoritePlace
                                                                      .length,
                                                              itemBuilder:
                                                                  (context,
                                                                      index) {
                                                                final listOf =
                                                                    favoritePlace[
                                                                        index];
                                                              
                                                                return ListTile(
                                                                 leading: Icon(Iconsax.location),
                                                                  title: Text(
                                                                    listOf['name'] ??
                                                                        "Nom inconnu",
                                                                    style: const TextStyle(
                                                                        fontSize:
                                                                            14,
                                                                       
                                                                        letterSpacing:
                                                                            -1),
                                                                  ),
                                                                  
                                                                );
                                                              },
                                                            ),
                                                          )
                                                        ])
                                                  ])));
                                        });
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
                                style: TextStyle(letterSpacing: -1, fontSize: 14)),
                            trailing: Container(
                              decoration: BoxDecoration(
                                color: Colors.amber.shade100,
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Icon(Iconsax.arrow_right, size: 20,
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
                                          ResetPassword(token: widget.token)),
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
                                style: TextStyle(letterSpacing: -1, fontSize: 14)),
                            trailing: Container(
                              decoration: BoxDecoration(
                                color: Colors.amber.shade100,
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Icon(Iconsax.arrow_right,size: 20,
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
                                style: TextStyle(letterSpacing: -1, fontSize: 14)),
                            trailing: Container(
                              decoration: BoxDecoration(
                                color: Colors.amber.shade100,
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Icon(Iconsax.arrow_right, size: 20,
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
                                style: TextStyle(letterSpacing: -1, fontSize: 14)),
                            trailing: Container(
                              decoration: BoxDecoration(
                                color: Colors.amber.shade100,
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Icon(Iconsax.arrow_right, size: 20,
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
                                style: TextStyle(letterSpacing: -1, fontSize: 14)),
                            trailing: Container(
                              decoration: BoxDecoration(
                                color: Colors.amber.shade100,
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Icon(Iconsax.arrow_right, size: 20,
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

                      SizedBox(height: 30),
                        SizedBox(
                  height: 50,
                  width: 400,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15.0),
                        side: BorderSide(color: Colors.amber.shade900, width: 1.0),
                      ),
                    ),
                   onPressed: () {
                                  showLogOutDialog(context, 
                                () async {
      return await _authService.signOutUser(context: context);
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
                        :  Text(
                            "DECONNEXION",
                            style: TextStyle(
                                fontSize: 14.0,
                                fontWeight: FontWeight.bold,
                                color: Colors.amber.shade900,
                                letterSpacing: -1),
                          ),
                  ),),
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

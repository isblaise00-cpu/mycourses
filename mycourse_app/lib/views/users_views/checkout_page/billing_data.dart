import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mycourse_app/bottomnav.dart';
import 'package:mycourse_app/components/paiement_webview.dart';
import 'package:mycourse_app/components/select_position.dart';
import 'package:mycourse_app/services/cart_service.dart';
import 'package:mycourse_app/services/order_service.dart';
import 'package:mycourse_app/services/paiement_service.dart';
import 'package:mycourse_app/utils/constant.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CheckoutPage extends StatefulWidget {
  final String token;
  final double lat;
  final double long;
  final int shopId;
  final double total;
  const CheckoutPage(
      {super.key,
      required this.token,
      required this.total,
      required this.lat,
      required this.long,
      required this.shopId});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  final OrderService _orderService = OrderService();

  bool isSwitchOn = false;
  Map<String, dynamic>? userData;
  String lat = "0.0";
  String long = "0.0";
  bool _isLoading = false;
  bool _isDriverLoading = false;
  int? _selectedDriverId;
  double com = 00;
  double livraison = 1500;
  List<dynamic> availableDrivers = [];
  List<dynamic> favoritePlace = [];

  @override
  void initState() {
    super.initState();
    fetchUserData();
    com = double.parse((widget.total * 0.08).toStringAsFixed(2));
  }

  Future<void> fetchUserData() async {
    if (widget.token != null && widget.token!.isNotEmpty) {
      try {
        final url =
            Uri.parse('${UsersAuthConstants.uri}/user'); // URL de votre API
        final response = await http.get(
          url,
          headers: {
            'Authorization':
                'Bearer ${widget.token}', // Envoyer le token dans l'en-tête
          },
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);

          // Vérifier si le widget est monté avant d'appeler setState
          if (mounted) {
            setState(() {
              userData = data['user'];
              print(userData);
            });
          }
          final favoritePlaces = await getFavoritePlace(userData!['id']);
          if (mounted) {
            setState(() {
              favoritePlace = favoritePlaces;
              print('Lieux favoris: $favoritePlace');
            });
          }
          setState(() {
            nameController.text = userData?['name'] ?? '';
            phoneController.text = userData?['phone'] ?? '';
            addressController.text = userData?['adresse'] ?? '';
          });
        } else {
          print('Erreur: ${response.statusCode}');
        }
      } catch (e) {
        print('Erreur réseau: $e');
      }
    } else {
      print("Aucun token fourni");
    }
  }

  Future<void> _handlePayment() async {
    if (isSwitchOn) {
      if (addressController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Veuillez entrer une adresse de livraison'),
            backgroundColor: Colors.red,
          ),
        );
        return; // Arrêter l'exécution si l'adresse est vide
      }
      if (_selectedDriverId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Veuillez selectionner un livreur',
                style: TextStyle(letterSpacing: -1, fontSize: 14)),
            backgroundColor: Colors.red,
          ),
        );
        return; // Arrêter l'exécution si aucun livreur n'est sélectionné
      }
    }
    setState(() {
      _isLoading = true;
    });

    try {
      final cartService = Provider.of<CartService>(context, listen: false);
      final cart = cartService.getCart();
      if (cart.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Votre panier est vide'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final articles = cart
          .map((item) => {
                "title": item['name'],
                "description": item['name'],
                "price": item['isSolde'] == 'oui'
                    ? double.parse(item['newPrice'].toString()) *
                        double.parse(item['quantity'].toString())
                    : double.parse(item['price'].toString()) *
                        double.parse(item['quantity'].toString())
              })
          .toList();

      final yengaPay =
          YengaPayService(apiKey: 'I39tPqDILIWT1xMdpeoGzNWvZ8lFq2tj');

      final response = await yengaPay.createPayment(
          organizationId: '10620754',
          projectId: '36788',
          amount:
              isSwitchOn ? widget.total + com + livraison : widget.total + com,
          reference: "REF${DateTime.now().millisecondsSinceEpoch}",
          articles: articles);

      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => PaymentWebView(
              paymentUrl: response.checkoutPageUrlWithPaymentToken,
              onSuccess: () {
                submitOrder();
                cartService.clearCart();
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => BottomNav(
                          token: widget.token,
                        )));
              },
              onFailure: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Paiement échoué'),
                    backgroundColor: Colors.red,
                  ),
                );
              },
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> submitOrder() async {
    final cartService = Provider.of<CartService>(context, listen: false);
    final cart = cartService.getCart();

    List<Map<String, dynamic>> products = cart.map((product) {
      return {
        'name': product['name'] ?? 'Inconnu',
        'price': product['isSolde'] == 'oui'
            ? product['newPrice'] ?? 0.0
            : product['price'] ?? 0.0,
        'rayon_id': product['rayon_id'] ?? 0,
        'categorie_id': product['categorie_id'] ?? 0,
        'nb': product['quantity'] ?? 1,
        'shop_id': product['shop_id'] ?? 0,
        'photoUrl': product['photo_id'] ?? '',
        'id': product['id'] ?? 0,
      };
    }).toList();

    final Map<String, dynamic> orderData = {
      'ref': 'CMD${DateTime.now().millisecondsSinceEpoch}',
      'users_id': userData?['id'], // Assure-toi que userData est défini
      'total': isSwitchOn ? widget.total + com + livraison : widget.total + com,
      'adresse': addressController.text,
      'livraison': isSwitchOn ? 'Oui' : 'Non',
      'code_retrait': isSwitchOn
          ? 'CMD_R${DateTime.now().millisecondsSinceEpoch}'
          : 'pas de livraison',
      'shop_id': widget.shopId,
      'statut': isSwitchOn ? 'livreur en attente' : 'sans livraison',
      'products': products,
      'client_latitude': lat,
      'client_longitude': long,
      'livreur_id': isSwitchOn ? _selectedDriverId : null,
    };

    try {
      _orderService.createOrder(orderData, context, widget.token);
    } catch (e) {
      print('Erreur lors de l\'envoi de la commande : $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: $e'),
          backgroundColor: Colors.red,
        ),
      );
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

  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.');
    }
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    return position;
  }

  Future<void> _getLocation() async {
    setState(() {
      _isLoading = true;
    });
    try {
      Position position = await _determinePosition();
      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);
      if (placemarks.isNotEmpty) {
        final Placemark pos = placemarks[0];
        setState(() {
          addressController.text = '${pos.name}, ${pos.street} ${pos.locality}';
          print('Adresse : ${addressController.text}');
        });
      }
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        addressController.text = 'Impossible de récupérer votre position';
      });
    }
    setState(() {
      _isLoading = false;
    });
  }

  Uint8List base64ToImage(String base64String) {
    if (base64String.contains(',')) {
      base64String = base64String.split(',')[1];
    }
    return base64Decode(base64String);
  }

  Future<void> getAvailableDriver() async {
    if (widget.token == null || widget.long == null || widget.lat == null) {
      print('Erreur : Token ou coordonnées manquantes');
      return;
    }
    try {
      final url = Uri.parse(
          '${DeliveryConstants.uri}/available-deliveres?longitude=${widget.long}&latitude=${widget.lat}'); // URL de l'API avec query params

      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            availableDrivers = data['drivers'];
            print("Users data : $availableDrivers");
            print(response.body);
          });
        }
      } else {
        print('Erreur HTTP: ${response.statusCode}');
        print(response.body);
      }
    } catch (e) {
      print('Erreur réseau: $e');
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cartService = Provider.of<CartService>(context);
    final cart = cartService.getCart();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },
              child: Container(
                decoration: BoxDecoration(
                    color: Colors.amber.shade900,
                    borderRadius: BorderRadius.circular(10)),
                child: const Padding(
                  padding: EdgeInsets.all(5.0),
                  child: Icon(Icons.keyboard_arrow_left_outlined,
                      color: Colors.white),
                ),
              ),
            ),
            SizedBox(width: 20),
            Text(
              'Informations de commmande',
              style: TextStyle(
                  letterSpacing: -1, fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Informations personnelles',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -1),
              ),
              SizedBox(
                height: 10,
              ),
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Column(
                    children: [
                      TextFormField(
                        enabled: false,
                        controller: nameController,
                        style: TextStyle(
                            color: Colors.grey.shade800,
                            fontSize: 14,
                            letterSpacing: -0.5),
                        decoration: InputDecoration(
                          contentPadding: EdgeInsets.symmetric(
                              vertical: 10, horizontal: 10),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          labelText: 'Nom complet',
                          labelStyle: TextStyle(
                              color: Colors.grey.shade800,
                              fontSize: 14,
                              letterSpacing: -0.5),
                          border: OutlineInputBorder(
                              borderSide: BorderSide.none,
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      SizedBox(height: 10),
                      TextFormField(
                        enabled: false,
                        style: TextStyle(
                            color: Colors.grey.shade800,
                            fontSize: 14,
                            letterSpacing: -0.5),
                        controller: phoneController,
                        decoration: InputDecoration(
                          contentPadding:
                              EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          labelText: 'Numéro de téléphone',
                          labelStyle: TextStyle(
                              color: Colors.grey.shade800,
                              fontSize: 14,
                              letterSpacing: -0.5),
                          border: OutlineInputBorder(
                              borderSide: BorderSide.none,
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.7,
                            child: TextFormField(
                              enabled: false,
                              style: TextStyle(
                                  color: Colors.grey.shade800,
                                  fontSize: 14,
                                  letterSpacing: -0.5),
                              controller:
                                  !_isLoading ? addressController : null,
                              decoration: InputDecoration(
                                contentPadding: EdgeInsets.symmetric(
                                    vertical: 8, horizontal: 10),
                                filled: true,
                                fillColor: Colors.grey.shade50,
                                labelText: 'Adresse de livraison',
                                labelStyle: TextStyle(
                                    color: Colors.grey.shade800,
                                    fontSize: 14,
                                    letterSpacing: -0.5),
                                border: OutlineInputBorder(
                                    borderSide: BorderSide.none,
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SelectPosition(),
                                ),
                              );

                              if (result != null && result is Map) {
                                setState(() {
                                  addressController.text =
                                      "${result['address']}";
                                  lat = "${result['latitude']}";
                                  long = "${result['longitude']}";
                                });
                              }
                            },
                            child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.amber.shade900,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Icon(Icons.map, color: Colors.white),
                                )),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      ExpansionTile(
                        expandedCrossAxisAlignment: CrossAxisAlignment.start,
                        visualDensity: VisualDensity(vertical: -1),
                        backgroundColor: Colors.grey.shade50,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        title: Text(
                          'Mes lieux favorie',
                          style: TextStyle(
                              fontSize: 14,
                              color: Colors.amber.shade900,
                              fontWeight: FontWeight.bold,
                              letterSpacing: -1),
                        ),
                        children: [
                          ListView.builder(
                            shrinkWrap: true,
                            itemCount: favoritePlace.length,
                            itemBuilder: (context, index) {
                              final place = favoritePlace[index];
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                child: ListTile(
                                  onTap: () {
                                    setState(() {
                                      addressController.text = place['name'];
                                      lat = place['lat'].toString();
                                      long = place['lng'].toString();
                                    });
                                  },
                                  leading: Icon(
                                    Icons.place,
                                    color: Colors.grey.shade700,
                                  ),
                                  title: Text(
                                    place['name'],
                                    style: TextStyle(
                                        fontSize: 14, letterSpacing: -1),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                height: 10,
              ),
              Text(
                "Détails de la commande",
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -1),
              ),
              SizedBox(
                height: 10,
              ),
              SizedBox(
                height: cart.length * 85.0,
                child: ListView.builder(
                  itemCount: cart.length,
                  itemBuilder: (context, index) {
                    var product = cart[index];
                    return Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        child: Column(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: Colors.grey.shade200,
                              ),
                              child: ListTile(
                                leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: Image.memory(
                                    base64Decode(product['photo_url']),
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                title: Text(
                                  product['name'],
                                  style: TextStyle(
                                      letterSpacing: -1,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Text(
                                    product['isSolde'] == 'oui'
                                        ? '${product['newPrice']} FCFA'
                                        : '${product['price']} FCFA',
                                    style: TextStyle(
                                        letterSpacing: -1, fontSize: 12),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                                trailing: Text('x${product['quantity']}',
                                    style: TextStyle(
                                        letterSpacing: -1,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                              ),
                            ),
                          ],
                        ));
                  },
                ),
              ),
              Row(
                children: [
                  Text(
                    'Me faire livrer',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -1),
                  ),
                  Spacer(),
                  CupertinoSwitch(
                    value: isSwitchOn,
                    onChanged: (value) {
                      setState(() {
                        isSwitchOn = value;
                        if (isSwitchOn) {
                          setState(() {
                            _isDriverLoading = true;
                          });
                          getAvailableDriver();
                          setState(() {
                            _isDriverLoading = false;
                          });
                        } else {
                          availableDrivers
                              .clear(); // Réinitialiser la liste si désactivé
                        }
                      });
                    },
                  ),
                ],
              ),
              Divider(),
              SizedBox(
                height: 10,
              ),

              _isDriverLoading
                  ? CircularProgressIndicator()
                  : Visibility(
                      visible: isSwitchOn,
                      child: availableDrivers.isEmpty
                          ? Column(
                              children: [
                                Center(
                                  child: Text(
                                    'Aucun conducteur disponible pour le moment',
                                    style: TextStyle(
                                        fontSize: 12,
                                        letterSpacing: -1,
                                        fontStyle: FontStyle.italic,
                                        color: Colors.grey.shade600),
                                  ),
                                ),
                                SizedBox(
                                  height: 30,
                                ),
                              ],
                            )
                          : Column(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Conducteurs disponibles :',
                                          style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: -1),
                                        ),
                                        SizedBox(
                                          height: 10,
                                        ),
                                        ListView.builder(
                                          shrinkWrap: true,
                                          itemCount: availableDrivers.length,
                                          itemBuilder: (context, index) {
                                            final driver =
                                                availableDrivers[index];
                                            final isSelected =
                                                _selectedDriverId ==
                                                    driver['id'];
                                            return Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 6),
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  color: Colors.grey.shade50,
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  border: isSelected
                                                      ? Border.all(
                                                          color: Colors
                                                              .amber.shade900,
                                                          width: 1.5)
                                                      : null,
                                                ),
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(3.0),
                                                  child: ListTile(
                                                    enabled:
                                                        _selectedDriverId !=
                                                            driver['id'],
                                                    onTap: () {
                                                      setState(() {
                                                        _selectedDriverId =
                                                            (_selectedDriverId ==
                                                                    driver[
                                                                        'id'])
                                                                ? null
                                                                : driver['id'];
                                                        print(
                                                            _selectedDriverId);
                                                      });
                                                    },
                                                    trailing: Container(
                                                      decoration: BoxDecoration(
                                                        color: Colors
                                                            .amber.shade900,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(50),
                                                      ),
                                                      child: Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .all(5.0),
                                                        child: Text(
                                                          'Choisir',
                                                          style: TextStyle(
                                                              color:
                                                                  Colors.white,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              letterSpacing:
                                                                  -1),
                                                        ),
                                                      ),
                                                    ),
                                                    leading: Image.memory(
                                                      base64ToImage(
                                                          driver['photo']),
                                                      width: 60,
                                                      height: 80,
                                                      fit: BoxFit.cover,
                                                    ),
                                                    title: Text(
                                                      driver['name'],
                                                      style: TextStyle(
                                                          fontSize: 15,
                                                          letterSpacing: -1,
                                                          fontWeight:
                                                              FontWeight.bold),
                                                    ),
                                                    subtitle: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          '${driver['modele']} - ${driver['imm']}',
                                                          style: TextStyle(
                                                              fontSize: 13,
                                                              letterSpacing:
                                                                  -1),
                                                        ),
                                                        /*   Text(
                                                          availableDrivers.isNotEmpty && cart.isNotEmpty
                                                    ? '${driver['distance'].toStringAsFixed(2)} km de ${cart[0]['shopName']}'
                                                    : 'Aucune information disponible',
                                                          style: TextStyle(
                                                              fontSize: 11,
                                                              letterSpacing: -1,
                                                              fontWeight:
                                                                  FontWeight.bold,
                                                              color: Colors.amber
                                                                  .shade900),
                                                        ),*/
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  height: 20,
                                )
                              ],
                            ),
                    ),
              // Bouton pour rechercher des conducteurs

              Row(
                children: [
                  Text(
                    'Commande totale :',
                    style: TextStyle(fontSize: 14, letterSpacing: -1),
                  ),
                  Spacer(),
                  Text(
                    '${widget.total} FCFA',
                    style: TextStyle(
                        fontSize: 14,
                        color: Colors.amber.shade900,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -1),
                  ),
                ],
              ),
              SizedBox(
                height: 10,
              ),
              Row(
                children: [
                  Text(
                    'Commision :',
                    style: TextStyle(fontSize: 14, letterSpacing: -1),
                  ),
                  Spacer(),
                  Text(
                    '$com FCFA',
                    style: TextStyle(
                        fontSize: 14,
                        color: Colors.amber.shade900,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -1),
                  ),
                ],
              ),
              SizedBox(
                height: 10,
              ),
              isSwitchOn
                  ? Row(
                      children: [
                        Text(
                          'Livraison :',
                          style: TextStyle(fontSize: 14, letterSpacing: -1),
                        ),
                        Spacer(),
                        Text(
                          '$livraison FCFA',
                          style: TextStyle(
                              fontSize: 14,
                              color: Colors.amber.shade900,
                              fontWeight: FontWeight.bold,
                              letterSpacing: -1),
                        ),
                      ],
                    )
                  : SizedBox(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        child: SizedBox(
          height: 50,
          width: 400,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber.shade900,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15.0),
              ),
            ),
            onPressed: _isLoading ? null : _handlePayment,
            child: _isLoading
                ? CircularProgressIndicator(
                    color: Colors.white,
                  )
                : Text(
                    isSwitchOn
                        ? "PAYER  ${widget.total + com + livraison} FCFA"
                        : "PAYER  ${widget.total + com} FCFA",
                    style: TextStyle(
                        fontSize: 16.0,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -1),
                  ),
          ),
        ),
      ),
    );
  }
}

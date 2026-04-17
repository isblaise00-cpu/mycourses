import 'dart:async';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:lottie/lottie.dart' hide Marker;
import 'package:mycourses_delivere/components/delivere_start_btn.dart';
import 'package:mycourses_delivere/services/auth_service.dart';
import 'package:mycourses_delivere/services/driver_location_update_service.dart';
import 'package:mycourses_delivere/services/notif_service.dart';
import 'package:mycourses_delivere/services/order_service.dart';
import 'package:mycourses_delivere/services/socket_service.dart';
import 'package:mycourses_delivere/utils/constants.dart';
import 'package:mycourses_delivere/views/course_requete.dart';
import 'package:mycourses_delivere/views/profil_deliver.dart';

class HomeDelivere extends StatefulWidget {
  const HomeDelivere({super.key, required this.token});
  final String token;
  @override
  State<HomeDelivere> createState() => _HomeDelivereState();
}

class _HomeDelivereState extends State<HomeDelivere> {
  late Future<List<Order>> _ordersFuture = Future.value([]);
  final OrderService _orderService = OrderService();
  final LocationService _locationService = LocationService();
  final AuthService authService = AuthService();
  final NotificationService notificationService = NotificationService();
  int _ordersCount = 0;
  Map<String, dynamic>? userData;
  String mapStyle = '';

  bool _isLoading = false;
  final Completer<GoogleMapController> _controller = Completer();
  static const LatLng _center = LatLng(12.3656600, -1.5338800);
  BitmapDescriptor customIcon = BitmapDescriptor.defaultMarker;
  late SocketService _socketService;
  Future<Position>?
      _positionFuture; // ✅ Future stocké une seule fois (nullable)

  void setCustomMapPin() async {
    try {
      BitmapDescriptor.asset(
              const ImageConfiguration(
                size: Size(48, 48),
              ),
              "assets/images/markers.png")
          .then((value) {
        setState(() {
          customIcon = value;
        });
      }).catchError((error) {
        print('Erreur lors du chargement du marqueur: $error');
        // Utiliser le marqueur par défaut en cas d'erreur
        setState(() {
          customIcon = BitmapDescriptor.defaultMarker;
        });
      });
    } catch (e) {
      print('Erreur lors de l\'initialisation du marqueur: $e');
      setState(() {
        customIcon = BitmapDescriptor.defaultMarker;
      });
    }
  }

  Future<void> fetchUserData() async {
    if (widget.token.isNotEmpty) {
      try {
        print(
            '🔑 Token utilisé: ${widget.token.substring(0, 20)}...'); // Log du début du token
        final url =
            Uri.parse('${DeliveryConstants.uri}/data'); // URL de votre API
        final response = await http.get(
          url,
          headers: {
            'Authorization':
                'Bearer ${widget.token}', // Envoyer le token dans l'en-tête
          },
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          print('✅ Données reçues: $data');
          if (mounted) {
            setState(() {
              userData = data['delivere'];
              print(
                  '✅ userData mis à jour: ${userData?['name']} (ID: ${userData?['id']})');
              _ordersFuture = _orderService.getDeliverOrders(userData!['id']);
              _ordersFuture.then((orders) {
                setState(() {
                  _ordersCount = orders.length;
                  print('✅ Nombre de commandes: $_ordersCount');
                });
              });
            });
          } else {
            print('⚠️ Widget non monté, impossible de mettre à jour userData');
          }
        } else if (response.statusCode == 403 || response.statusCode == 401) {
          // Token invalide ou expiré
          print('⚠️ Token expiré ou invalide (${response.statusCode})');
          await authService.signOutDelivere(context: context);
          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content:
                  Text('Votre session a expiré. Veuillez vous reconnecter.'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 3),
            ),
          );
        } else {
          print('Erreur: ${response.statusCode}');
          print('Réponse: ${response.body}');
        }
      } catch (e) {
        print('Erreur réseau: $e');
      }
    } else {
      print("Aucun token fourni");
    }
  }

  Future<void> _handleStatutChange(double latitude, double longitude) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final newStatus =
          userData?['disponibilite'] == 'actif' ? 'inactif' : 'actif';
      final url = Uri.parse(
          '${DeliveryConstants.uri}/update-status/${userData?['id']}');
      final response = await http.put(
        url,
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'availability': newStatus,
          'latitude': latitude,
          'longitude': longitude,
        }),
      );

      if (response.statusCode == 200) {
        setState(() {
          _isLoading = false;
        });
        await fetchUserData();
        if (!mounted) return;

        _isLoading
            ? Center(
                child: CircularProgressIndicator(
                  color: Colors.amber.shade900,
                ),
              )
            : ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    newStatus == 'actif'
                        ? 'Vous êtes actif pour vos courses'
                        : 'Vous êtes inactif pour vos courses',
                    style: TextStyle(
                      letterSpacing: -0.5,
                      fontSize: 14,
                      color: newStatus == 'actif' ? Colors.white : Colors.black,
                    ),
                  ),
                  duration: Duration(seconds: 2),
                  backgroundColor: newStatus == 'actif'
                      ? Colors.green.shade900
                      : Colors.grey.shade700,
                ),
              );
        _locationService.startTracking(userData?['id']);
      } else {
        print('Erreur HTTP: ${response.statusCode}');
        print(response.body);

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du changement de statut'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('Erreur réseau: $e');
    }
  }

  Future<Position> _determinePosition() async {
    print('📍 Début de _determinePosition()');
    bool serviceEnabled;
    LocationPermission permission;

    print('📍 Vérification si le service de localisation est activé...');
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    print(
        '📍 Service de localisation: ${serviceEnabled ? "activé" : "désactivé"}');
    if (!serviceEnabled) {
      print('❌ Service de localisation désactivé');
      return Future.error('Location services are disabled.');
    }

    print('📍 Vérification des permissions...');
    permission = await Geolocator.checkPermission();
    print('📍 Permission actuelle: $permission');

    if (permission == LocationPermission.denied) {
      print('📍 Demande de permission en cours...');
      permission = await Geolocator.requestPermission();
      print('📍 Permission après demande: $permission');
      if (permission == LocationPermission.denied) {
        print('❌ Permission de localisation refusée');
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      print('❌ Permission de localisation refusée définitivement');
      return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.');
    }

    try {
      print('📍 Récupération de la position GPS en cours...');
      // ✅ Ajouter un timeout de 10 secondes
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 10),
      );
      print(
          '✅ Position GPS obtenue: ${position.latitude}, ${position.longitude}');
      return position;
    } catch (e) {
      print('⚠️ Erreur GPS (timeout ou autre): $e');
      print('📍 Tentative de récupération de la dernière position connue...');

      try {
        Position? lastPosition = await Geolocator.getLastKnownPosition();
        if (lastPosition != null) {
          print(
              '✅ Dernière position connue: ${lastPosition.latitude}, ${lastPosition.longitude}');
          return lastPosition;
        }
      } catch (e) {
        print('⚠️ Impossible de récupérer la dernière position: $e');
      }

      // Si tout échoue, utiliser la position par défaut (Ouagadougou)
      print('📍 Utilisation de la position par défaut (Ouagadougou)');
      return Position(
        latitude: _center.latitude,
        longitude: _center.longitude,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        altitudeAccuracy: 0,
        heading: 0,
        headingAccuracy: 0,
        speed: 0,
        speedAccuracy: 0,
      );
    }
  }

  @override
  void initState() {
    super.initState();
    print('🚀 Initialisation de HomeDelivere');

    // ✅ Initialiser le Future de position UNE SEULE FOIS
    _positionFuture = _determinePosition();

    fetchUserData().then((_) {
      print('✅ fetchUserData terminé');
    });

    _socketService = SocketService();
    _socketService.listenForNewOrders((data) {
      print("Nouvelle commande reçue: $data");
      notificationService.showNotification(
        id: 0,
        title: 'Notification',
        body: 'Nouvelle commande',
        payload: 'données_optionnelles',
      );
      setState(() {
        print(userData!['id']);
        _ordersFuture = _orderService.getDeliverOrders(userData!['id']);
      });

      // Mettre à jour le compteur une fois les données récupérées
      _ordersFuture.then((orders) {
        setState(() {
          _ordersCount = orders.length;
        });
      });
    });
    setCustomMapPin();
    DefaultAssetBundle.of(context)
        .loadString('assets/map_style/map_style.json')
        .then((value) {
      setState(() {
        mapStyle = value;
      });
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print(
        '🔄 Build appelé - userData: ${userData != null ? "disponible" : "null"}');

    // Vérifier si _positionFuture est initialisé
    if (_positionFuture == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                color: Colors.amber.shade900,
              ),
              SizedBox(height: 20),
              Text(
                'Initialisation...',
                style: TextStyle(
                  fontSize: 14,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
        body: FutureBuilder<Position>(
            future: _positionFuture, // ✅ Utiliser le Future stocké
            builder: (context, snapshot) {
              print('📍 FutureBuilder - État: ${snapshot.connectionState}');
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(
                    child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      color: Colors.amber.shade900,
                    ),
                    SizedBox(height: 20),
                    Text('Chargement de la position...'),
                  ],
                ));
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (snapshot.hasData) {
                Position position = snapshot.data!;
                print(
                    '📍 Position obtenue: ${position.latitude}, ${position.longitude}');

                // Vérifier si userData est disponible
                if (userData == null) {
                  print('⏳ userData est null, affichage du loader...');
                  return Center(
                      child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(
                        color: Colors.amber.shade900,
                      ),
                      SizedBox(height: 20),
                      Text(
                        'Chargement de vos informations...',
                        style: TextStyle(
                          fontSize: 14,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ));
                }

                print('✅ Affichage de l\'interface principale');

                return Stack(
                  children: [
                    GoogleMap(
                      mapType: MapType.normal,
                      initialCameraPosition: CameraPosition(
                        target: LatLng(position.latitude, position.longitude),
                        zoom: 16.0,
                      ),
                      markers: <Marker>{
                        Marker(
                            markerId: MarkerId('user_location'),
                            position:
                                LatLng(position.latitude, position.longitude),
                            icon: customIcon),
                      },
                      myLocationButtonEnabled: false,
                      myLocationEnabled: true,
                      zoomControlsEnabled: false,
                      onMapCreated: (GoogleMapController controller) {
                        controller.setMapStyle(mapStyle);
                        if (!_controller.isCompleted) {
                          _controller.complete(controller);
                        }
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 40),
                      child: Row(
                        children: [
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.6,
                            child: Container(
                              decoration: BoxDecoration(
                                  color: Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(50)),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 8),
                                child: Text(
                                  userData?['disponibilite'] == 'actif'
                                      ? 'Vous êtes disponible. cliquez sur  STOP pour arrêter'
                                      : 'Vous êtes indisponible. cliquez sur START pour commencer',
                                  style: TextStyle(
                                    fontSize: 12,
                                    letterSpacing: -0.5,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),
                          Spacer(),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            ProfilDeliver(token: widget.token),
                                      ));
                                },
                                child: Stack(
                                  clipBehavior: Clip
                                      .none, // Permet à l’animation de dépasser
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        color: Colors.amber.shade900,
                                        borderRadius: BorderRadius.circular(50),
                                      ),
                                      child: Padding(
                                        padding: EdgeInsets.all(3.0),
                                        child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(50),
                                            child: Image.network(
                                              '${Constants.uri}/images/${userData?['profil_photo_path'].replaceFirst('uploads/images/', '')}',
                                              fit: BoxFit.cover,
                                              height: 40,
                                              width: 40,
                                            )),
                                      ),
                                    ),
                                    if (userData?['disponibilite'] == 'actif')
                                      Positioned(
                                        right:
                                            15, // Permet de faire dépasser à droite
                                        top:
                                            5, // Permet de faire dépasser en haut
                                        child: SizedBox(
                                          height:
                                              50, // Augmenté pour bien voir l’animation
                                          width: 50,
                                          child: Lottie.asset(
                                              'assets/animations/Animation - 1743449434582.json',
                                              height: 25,
                                              width: 25),
                                        ),
                                      )
                                  ],
                                ),
                              ),
                              SizedBox(width: 10),
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Stack(children: [
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => CourseRequete(
                                              deliverId: userData?['id'],
                                            ),
                                          ));
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                          color: Colors.amber.shade900,
                                          borderRadius:
                                              BorderRadius.circular(10)),
                                      child: const Padding(
                                        padding: EdgeInsets.all(8.0),
                                        child: Icon(
                                          Icons.delivery_dining,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(
                                        bottom: 20, left: 30),
                                    child: Container(
                                      padding: EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.black,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        _ordersCount.toString(),
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ]),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                    DelivereStartBtn(
                      color: userData?['disponibilite'] == 'actif'
                          ? Colors.red
                          : Colors.green.shade600,
                      ontap: () {
                        _handleStatutChange(
                            position.latitude, position.longitude);
                      },
                      text: userData?['disponibilite'] == 'actif'
                          ? 'STOP'
                          : 'START',
                    ),
                  ],
                );
              } else {
                return Center(child: Text('No data available'));
              }
            }));
  }
}

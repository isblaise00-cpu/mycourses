import 'dart:async';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' ;
import 'package:lottie/lottie.dart' hide Marker;
import 'package:mycourse_app/components/delivere_start_btn.dart';
import 'package:mycourse_app/services/auth_service.dart';
import 'package:mycourse_app/services/driver_location_update_service.dart';
import 'package:mycourse_app/services/notif_service.dart';
import 'package:mycourse_app/services/order_service.dart';
import 'package:mycourse_app/services/socket_service.dart';
import 'package:mycourse_app/utils/constant.dart';
import 'package:mycourse_app/views/livreur/course_requete.dart';
import 'package:mycourse_app/views/livreur/profil_deliver.dart';
import 'package:provider/provider.dart';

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
  int _ordersCount = 0;
  Map<String, dynamic>? userData;
  String mapStyle = '';

  bool _isLoading = false;
  final Completer<GoogleMapController> _controller = Completer();
  static const LatLng _center = LatLng(12.3656600, -1.5338800);
  BitmapDescriptor customIcon = BitmapDescriptor.defaultMarker;
  late SocketService _socketService;
  final notificationService = NotificationService();

  void setCustomMapPin() async {
    BitmapDescriptor.asset(
            const ImageConfiguration(
              size: Size(48, 48),
            ),
            "asset/markers.png")
        .then((value) {
      setState(() {
        customIcon = value;
      });
    });
  }

  Future<void> fetchUserData() async {
    if (widget.token != null && widget.token!.isNotEmpty) {
      try {
        final url = Uri.parse(
            '${DeliveryConstants.uri}/delivereData'); // URL de votre API
        final response = await http.get(
          url,
          headers: {
            'Authorization':
                'Bearer ${widget.token}', // Envoyer le token dans l'en-tête
          },
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (mounted) {
            setState(() {
              userData = data['delivere'];
              _ordersFuture = _orderService.getDeliverOrders(userData!['id']);
              _ordersFuture.then((orders) {
                setState(() {
                  _ordersCount = orders.length;
                });
              });
            });
          }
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

  Future<void> _handleStatutChange(double latitude, double longitude) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final newStatus =
          userData?['disponibilite'] == 'actif' ? 'inactif' : 'actif';
      final url = Uri.parse(
          '${DeliveryConstants.uri}/delivere/statuts/${userData?['id']}');
      final response = await http.patch(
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
        _isLoading = false;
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
                      letterSpacing: -1,
                      fontSize: 13,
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

  @override
  void initState() {
    super.initState();

    fetchUserData();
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
    _determinePosition();
    setCustomMapPin();
    DefaultAssetBundle.of(context)
        .loadString('asset/map_style/map_style.json')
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
    return Scaffold(
        body: FutureBuilder<Position>(
            future: _determinePosition(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(
                    child: CircularProgressIndicator(
                  color: Colors.amber.shade900,
                ));
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (snapshot.hasData) {
                Position position = snapshot.data!;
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
                          GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                  color: Colors.amber.shade900,
                                  borderRadius: BorderRadius.circular(10)),
                              child: const Padding(
                                padding: EdgeInsets.all(8.0),
                                child: Icon(
                                  Icons.keyboard_arrow_left_outlined,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          Spacer(),
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.5,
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
                                    letterSpacing: -1,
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
  clipBehavior: Clip.none, // Permet à l’animation de dépasser
  children: [
    Container(
      decoration: BoxDecoration(
        color: Colors.amber.shade900,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Padding(
        padding: EdgeInsets.all(8.0),
        child: Icon(
          Icons.person,
          color: Colors.white,
        ),
      ),
    ),
    if (userData?['disponibilite'] == 'actif') 
      Positioned(
        right: 15, // Permet de faire dépasser à droite
        top: 5,  // Permet de faire dépasser en haut
        child: SizedBox(
          height: 50, // Augmenté pour bien voir l’animation
          width: 50,
          child: Lottie.asset('asset/animation/Animation - 1743449434582.json',height: 25, width: 25),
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

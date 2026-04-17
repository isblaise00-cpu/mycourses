import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:mycourses_delivere/services/order_service.dart';
import 'package:mycourses_delivere/utils/constants.dart';
import 'package:mycourses_delivere/views/deliveBarcode.dart';

import 'package:url_launcher/url_launcher.dart';

class TripRoadToclient extends StatefulWidget {
  const TripRoadToclient({super.key, required this.order});

  final Order order;

  @override
  State<TripRoadToclient> createState() => _TripRoadToclientState();
}

class _TripRoadToclientState extends State<TripRoadToclient> {
  String mapStyle = '';
  final TextEditingController _codeController = TextEditingController();
  final Completer<GoogleMapController> _controller = Completer();

  // BitmapDescriptor customIcon = BitmapDescriptor.defaultMarker; // ✅ Plus nécessaire, myLocationEnabled gère l'affichage

  Set<Polyline> _polylines = {};
  List<LatLng> polylineCoordinates = [];
  PolylinePoints polylinePoints = PolylinePoints();

  StreamSubscription<Position>? positionStream;
  Position? currentPosition;

  late double clientLatitude;
  late double clientLongitude;

  late LatLng destination;

  String distance = '';
  String duration = '';

  // ✅ Pour éviter trop d'appels API
  DateTime? _lastDistanceUpdate;
  static const Duration _distanceUpdateInterval = Duration(seconds: 10);

  // ✅ Future stocké une seule fois
  Future<Position>? _positionFuture;
  static const LatLng _center = LatLng(12.3656600, -1.5338800);

  // ✅ Plus nécessaire, myLocationEnabled gère l'affichage automatiquement
  // void setCustomMapPin() async {
  //   BitmapDescriptor.asset(
  //           const ImageConfiguration(
  //             size: Size(48, 48),
  //           ),
  //           "asset/markers.png")
  //       .then((value) {
  //     setState(() {
  //       customIcon = value;
  //     });
  //   });
  // }

  bool isNearby = false;
  late Uri dialNumber;

  void checkProximity() {
    double parsedDistance =
        double.tryParse(distance.replaceAll(RegExp(r'[^\d.]'), '')) ??
            double.infinity;

    // Debug
    print("Distance brute: $distance");
    print("Distance parsée: $parsedDistance");

    if (distance.toLowerCase().contains("km")) {
      setState(() {
        isNearby = parsedDistance <= 0.02; // 50m en km
      });
      print("Est à proximité: $isNearby");
    }
  }

  Future<Position> _determinePosition() async {
    print('🚗 Début de _determinePosition() (TripRoadToClient)');
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      print('❌ Service de localisation désactivé - Position par défaut');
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

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        print('❌ Permission refusée - Position par défaut');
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

    if (permission == LocationPermission.deniedForever) {
      print('❌ Permission refusée définitivement - Position par défaut');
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

    try {
      print('🚗 Récupération de la position GPS...');
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 10), // ✅ Timeout de 10 secondes
      );
      print(
          '✅ Position GPS obtenue: ${position.latitude}, ${position.longitude}');
      return position;
    } catch (e) {
      print('⚠️ Erreur GPS: $e');
      try {
        Position? lastPosition = await Geolocator.getLastKnownPosition();
        if (lastPosition != null) {
          print('✅ Dernière position connue utilisée');
          return lastPosition;
        }
      } catch (e) {
        print('⚠️ Impossible de récupérer la dernière position');
      }

      print('📍 Utilisation de la position par défaut');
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

  Future<void> getPolylinePoints(LatLng start) async {
    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
      googleApiKey: google_api_key,
      request: PolylineRequest(
        origin: PointLatLng(start.latitude, start.longitude),
        destination: PointLatLng(destination.latitude, destination.longitude),
        mode: TravelMode.driving,
      ),
    );

    if (result.points.isNotEmpty) {
      polylineCoordinates.clear();
      for (var point in result.points) {
        polylineCoordinates.add(LatLng(point.latitude, point.longitude));
      }
      _updatePolylines();
    }
  }

  void _updatePolylines() {
    setState(() {
      _polylines.clear();
      _polylines.add(Polyline(
        polylineId: PolylineId('route'),
        color: Colors.amber.shade900,
        points: polylineCoordinates,
        width: 5,
      ));
    });
  }

  Future<void> calculateDistanceAndTime(LatLng start) async {
    try {
      // Utiliser l'API Distance Matrix de Google
      final response = await http.get(
          Uri.parse('https://maps.googleapis.com/maps/api/distancematrix/json?'
              'origins=${start.latitude},${start.longitude}'
              '&destinations=${destination.latitude},${destination.longitude}'
              '&mode=driving'
              '&key= $google_api_key' // Remplacez par votre clé API
              ));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          distance = data['rows'][0]['elements'][0]['distance']['text'];
          duration = data['rows'][0]['elements'][0]['duration']['text'];
        });
        checkProximity();
      }
    } catch (e) {
      print('Erreur lors du calcul de la distance : $e');
    }
  }

  void startLocationUpdates() {
    print('🚗 Démarrage du suivi de position en temps réel');
    positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // ✅ Met à jour tous les 10 mètres (optimisé)
      ),
    ).listen((Position position) async {
      // ✅ Mettre à jour la position sans setState (évite le rebuild de toute la page)
      currentPosition = position;
      print(
          '📍 Position mise à jour: ${position.latitude}, ${position.longitude}');

      // ✅ Mettre à jour la caméra de manière fluide (suit le livreur automatiquement)
      if (_controller.isCompleted) {
        final GoogleMapController controller = await _controller.future;
        // Utiliser animateCamera pour un mouvement fluide
        controller.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: LatLng(position.latitude, position.longitude),
              zoom: 16.0,
              bearing:
                  position.heading, // ✅ Oriente la carte selon la direction
              tilt: 45.0, // ✅ Vue en perspective (comme Google Maps)
            ),
          ),
        );
      }

      // ✅ Mettre à jour distance/durée seulement toutes les 10 secondes (throttling)
      final now = DateTime.now();
      if (_lastDistanceUpdate == null ||
          now.difference(_lastDistanceUpdate!) >= _distanceUpdateInterval) {
        _lastDistanceUpdate = now;
        print('🔄 Mise à jour de la distance et de la durée...');

        // Ne pas recalculer la polyline à chaque mouvement (elle ne change pas beaucoup)
        // Seulement recalculer la distance et le temps
        await calculateDistanceAndTime(
            LatLng(position.latitude, position.longitude));
      }
    });
  }

  @override
  void initState() {
    super.initState();
    print('🚗 Initialisation de TripRoadToClient');

    // ✅ Initialiser le Future de position UNE SEULE FOIS
    _positionFuture = _determinePosition();

    // setCustomMapPin(); // ✅ Plus nécessaire, myLocationEnabled gère l'affichage
    _positionFuture!.then((position) {
      setState(() {
        currentPosition = position;
        clientLatitude = widget.order.clientLatitude;
        clientLongitude = widget.order.clientLongitude;
        destination = LatLng(clientLatitude, clientLongitude);
      });
      dialNumber = Uri(
        scheme: 'tel',
        path: widget.order.products[0].userPhone,
      );
      print('Destination: $destination');
      print('depart: ${LatLng(position.latitude, position.longitude)}');
      getPolylinePoints(LatLng(position.latitude, position.longitude));
      calculateDistanceAndTime(LatLng(position.latitude, position.longitude));
      startLocationUpdates();
    });

    DefaultAssetBundle.of(context)
        .loadString('assets/map_style/map_style.json')
        .then((value) {
      setState(() {
        mapStyle = value;
      });
    });
  }

  Future<void> updateStatus(String status) async {
    try {
      final url = Uri.parse(
          '${DeliveryConstants.uri}/delivere/update/status/${widget.order.id}');
      final response = await http.patch(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'status': status}),
      );

      if (response.statusCode == 200) {
        print('status mise à jour avec succès');
      } else {
        print('Erreur HTTP: ${response.statusCode}');
        print(response.body);
      }
    } catch (e) {
      print('Erreur réseau: $e');
    }
  }

  Future<void> _callNumber() async {
    if (await canLaunch(dialNumber.toString())) {
      await launchUrl(dialNumber);
    } else {
      throw 'Impossible de lancer l\'appel : $dialNumber';
    }
  }

  @override
  void dispose() {
    positionStream?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
                child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  color: Colors.amber.shade900,
                ),
                SizedBox(height: 20),
                Text(
                  'Chargement de votre position...',
                  style: TextStyle(
                    fontSize: 14,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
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
                  markers: {
                    // ✅ Seulement le marqueur de destination (myLocation gère la position actuelle)
                    Marker(
                      markerId: const MarkerId('destination'),
                      position: destination,
                      icon: BitmapDescriptor.defaultMarkerWithHue(
                        BitmapDescriptor.hueRed,
                      ),
                      infoWindow: InfoWindow(
                        title: widget.order.products[0].userName,
                        snippet: 'Client',
                      ),
                    ),
                  },
                  polylines: _polylines,
                  myLocationButtonEnabled:
                      true, // ✅ Bouton de recentrage sur ma position
                  myLocationEnabled:
                      true, // ✅ Affiche automatiquement la position en temps réel (point bleu)
                  zoomControlsEnabled: false,
                  scrollGesturesEnabled: true,
                  zoomGesturesEnabled: true,
                  rotateGesturesEnabled: true,
                  tiltGesturesEnabled: true,
                  onMapCreated: (GoogleMapController controller) {
                    controller.setMapStyle(mapStyle);
                    if (!_controller.isCompleted) {
                      _controller.complete(controller);
                    }
                  },
                ),
                // Affichage distance et temps
                Positioned(
                  top: 70,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      constraints: BoxConstraints(
                        minWidth: 100,
                        maxWidth: MediaQuery.of(context).size.width * 0.5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade900,
                        borderRadius: BorderRadius.circular(50),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 20,
                        ),
                        child: Text(
                          distance.isEmpty ? 'Calcul...' : distance,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 125,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Iconsax.clock,
                            color: Colors.amber.shade900,
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            duration.isEmpty ? 'Calcul...' : duration,
                            style: TextStyle(
                              color: Colors.amber.shade900,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(15),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Section informations du client
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Avatar du client
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade200,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Icon(Icons.person,
                                          color: Colors.grey.shade700,
                                          size: 36),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  // Informations du client
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Nom du client
                                        Text(
                                          'Mr/Mme ${widget.order.products[0].userName}',
                                          style: TextStyle(
                                            color: Colors.amber.shade900,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: -0.5,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 6),
                                        // Adresse
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.location_on,
                                              color: Colors.grey.shade600,
                                              size: 16,
                                            ),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                widget.order.deliveryAdress,
                                                style: TextStyle(
                                                  color: Colors.grey.shade700,
                                                  fontSize: 13,
                                                  letterSpacing: -0.3,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        // Téléphone
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.phone,
                                              color: Colors.grey.shade600,
                                              size: 16,
                                            ),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                widget.order.products[0]
                                                    .userPhone,
                                                style: TextStyle(
                                                  color: Colors.grey.shade700,
                                                  fontSize: 13,
                                                  letterSpacing: -0.3,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  // Bouton Appeler
                                  ElevatedButton(
                                    onPressed: _callNumber,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.amber.shade900,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.phone,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              // Bouton de livraison
                              SizedBox(
                                height: 50,
                                width: double.infinity,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.amber.shade900,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 0,
                                  ),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => DeliverBarCode(
                                          orderId: widget.order.id,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: const [
                                      Icon(
                                        Iconsax.scan_barcode,
                                        size: 20,
                                        color: Colors.white,
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        "Livrer la commande",
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: -0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )))
              ],
            );
          } else {
            return Center(child: Text('No data available'));
          }
        },
      ),
    );
  }
}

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
import 'package:mycourses_delivere/views/barcode_scan.dart';

import 'package:url_launcher/url_launcher.dart';

class TripRoad extends StatefulWidget {
  const TripRoad({super.key, required this.order});

  final Order order;

  @override
  State<TripRoad> createState() => _TripRoadState();
}

class _TripRoadState extends State<TripRoad> {
  String mapStyle = '';
  final Completer<GoogleMapController> _controller = Completer();

  // BitmapDescriptor customIcon = BitmapDescriptor.defaultMarker; // ✅ Plus nécessaire, myLocationEnabled gère l'affichage

  Set<Polyline> _polylines = {};
  List<LatLng> polylineCoordinates = [];
  PolylinePoints polylinePoints = PolylinePoints();

  StreamSubscription<Position>? positionStream;
  Position? currentPosition;

  late double shopLatitude;
  late double shopLongitude;

  LatLng? destination;

  String distance = '';
  String duration = '';

  // Pour éviter trop d'appels API
  DateTime? _lastDistanceUpdate;
  static const Duration _distanceUpdateInterval =
      Duration(seconds: 10); // Mise à jour toutes les 10 secondes

  Future<Position>? _positionFuture; // ✅ Future stocké une seule fois
  static const LatLng _center =
      LatLng(12.3656600, -1.5338800); // Position par défaut

  // ✅ Plus nécessaire, myLocationEnabled gère l'affichage automatiquement
  // void setCustomMapPin() async {
  //   BitmapDescriptor.asset(
  //           const ImageConfiguration(
  //             size: Size(48, 48),
  //           ),
  //           "assets/images/markers.png")
  //       .then((value) {
  //     setState(() {
  //       customIcon = value;
  //     });
  //   });
  // }

  late Uri dialNumber;

  Future<Position> _determinePosition() async {
    print('🚗 Début de _determinePosition() (TripRoad)');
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
    if (destination == null) return; // Vérification de sécurité

    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
      googleApiKey: google_api_key,
      request: PolylineRequest(
        origin: PointLatLng(start.latitude, start.longitude),
        destination: PointLatLng(destination!.latitude, destination!.longitude),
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
    if (destination == null) return; // Vérification de sécurité

    try {
      // Utiliser l'API Distance Matrix de Google
      final response = await http.get(
          Uri.parse('https://maps.googleapis.com/maps/api/distancematrix/json?'
              'origins=${start.latitude},${start.longitude}'
              '&destinations=${destination!.latitude},${destination!.longitude}'
              '&mode=driving'
              '&key=$google_api_key' // Remplacez par votre clé API
              ));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          distance = data['rows'][0]['elements'][0]['distance']['text'];
          duration = data['rows'][0]['elements'][0]['duration']['text'];
        });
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
        distanceFilter: 10, // Met à jour tous les 10 mètres (optimisé)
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
    print('🚗 Initialisation de TripRoad');

    // ✅ Initialiser le Future de position UNE SEULE FOIS
    _positionFuture = _determinePosition();

    // setCustomMapPin(); // ✅ Plus nécessaire, myLocationEnabled gère l'affichage
    _positionFuture!.then((position) {
      setState(() {
        currentPosition = position;
        shopLatitude = widget.order.products[0].shopLatitude;
        shopLongitude = widget.order.products[0].shopLongitude;
        destination = LatLng(shopLatitude, shopLongitude);
      });
      dialNumber = Uri(scheme: 'tel', path: widget.order.products[0].shopPhone);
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
                    if (destination != null)
                      Marker(
                        markerId: const MarkerId('destination'),
                        position: destination!,
                        icon: BitmapDescriptor.defaultMarkerWithHue(
                          BitmapDescriptor.hueRed,
                        ),
                        infoWindow: InfoWindow(
                          title: widget.order.products[0].shopName,
                          snippet: 'Destination',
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
                              // Section informations du magasin
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Logo du magasin
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.network(
                                      "${Constants.uri}/images/${widget.order.products[0].shopLogo.replaceFirst('uploads/images/', '')}",
                                      fit: BoxFit.cover,
                                      width: 60,
                                      height: 60,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  // Informations du magasin
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Nom du magasin
                                        Text(
                                          widget.order.products[0].shopName,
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
                                                widget.order.products[0]
                                                    .shopAdress,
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
                                                    .shopPhone,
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
                              // Bouton de retrait de commande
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
                                        builder: (context) =>
                                            BarcodeScannerPage(
                                          order: widget.order,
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
                                        "Retrait de commande",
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
            return const Center(child: Text('No data available'));
          }
        },
      ),
    );
  }
}

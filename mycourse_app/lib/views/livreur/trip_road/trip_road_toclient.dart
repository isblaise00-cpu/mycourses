import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:mycourse_app/services/order_service.dart';
import 'package:mycourse_app/utils/constant.dart';
import 'package:mycourse_app/views/livreur/deliveBarcode.dart';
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
  BitmapDescriptor customIcon = BitmapDescriptor.defaultMarker;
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
    positionStream = Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5, // Met à jour tous les 5 mètres
      ),
    ).listen((Position position) async {
      setState(() {
        currentPosition = position;
      });

      // Mettre à jour la caméra
      final GoogleMapController controller = await _controller.future;
      controller.animateCamera(
        CameraUpdate.newLatLng(
          LatLng(position.latitude, position.longitude),
        ),
      );

      // Mettre à jour le tracé
      await getPolylinePoints(LatLng(position.latitude, position.longitude));
      await calculateDistanceAndTime(
          LatLng(position.latitude, position.longitude));
    });
  }

  @override
  void initState() {
    super.initState();
    setCustomMapPin();
    _determinePosition().then((position) {
      currentPosition = position;
      clientLatitude = widget.order.clientLatitude;
      clientLongitude = widget.order.clientLongitude;
      destination = LatLng(clientLatitude, clientLongitude);
      getPolylinePoints(LatLng(position.latitude, position.longitude));
      calculateDistanceAndTime(LatLng(position.latitude, position.longitude));
      startLocationUpdates();
      dialNumber = Uri(
        scheme: 'tel',
        path: widget.order.products[0].userPhone,
      );
      print('Destination: $destination');
      print('depart: ${LatLng(position.latitude, position.longitude)}');
    });
    DefaultAssetBundle.of(context)
        .loadString('asset/map_style/map_style.json')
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
                  markers: {
                    // Marqueur position actuelle
                    Marker(
                      markerId: MarkerId('current_location'),
                      position: LatLng(position.latitude, position.longitude),
                      icon: customIcon,
                    ),
                    // Marqueur destination
                    Marker(
                      markerId: MarkerId('destination'),
                      position: destination,
                      icon: BitmapDescriptor.defaultMarkerWithHue(
                        BitmapDescriptor.hueRed,
                      ),
                    ),
                  },
                  polylines: _polylines,
                  myLocationButtonEnabled: false,
                  myLocationEnabled: true,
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
                  left: 120,
                  right: 120,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.amber.shade900,
                      borderRadius: BorderRadius.circular(50),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 20,
                      ),
                      child: Center(
                          child: Text(distance,
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -1))),
                    ),
                  ),
                ),
                Positioned(
                  top: 125,
                  left: 150,
                  right: 150,
                  child: Row(
                    children: [
                      Icon(
                        Iconsax.clock,
                        color: Colors.amber.shade900,
                        size: 30,
                      ),
                      SizedBox(width: 5),
                      Text(duration,
                          style: TextStyle(
                              color: Colors.amber.shade900,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: -1)),
                    ],
                  ),
                ),

                Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          child: Column(
                            children: [
                              ListTile(
                                title: SizedBox(
                                  width: 150,
                                  child: Text(
                                      'Mr/Mme ${widget.order.products[0].userName}',
                                      style: TextStyle(
                                          color: Colors.amber.shade900,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: -1),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis),
                                ),
                                leading: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Icon(Icons.person,
                                        color: Colors.grey.shade700, size: 30),
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(height: 5),
                                    Row(
                                      children: [
                                        Icon(Icons.location_on,
                                            color: Colors.grey.shade700,
                                            size: 20),
                                        SizedBox(width: 5),
                                        SizedBox(
                                          width: 90,
                                          child: Text(
                                              widget.order.deliveryAdress,
                                              style: TextStyle(
                                                  color: Colors.grey.shade700,
                                                  fontSize: 14,
                                                  letterSpacing: -1),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 5),
                                    Row(
                                      children: [
                                        Icon(Icons.phone,
                                            color: Colors.grey.shade700,
                                            size: 20),
                                        SizedBox(width: 5),
                                        Text(widget.order.products[0].userPhone,
                                            style: TextStyle(
                                                color: Colors.grey.shade700,
                                                fontSize: 14,
                                                letterSpacing: -1)),
                                      ],
                                    ),
                                  ],
                                ),
                                trailing: ElevatedButton(
                                  onPressed: _callNumber,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.amber.shade900,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10.0),
                                    ),
                                  ),
                                  child: const Text(
                                    'Appeler',
                                    style: TextStyle(
                                        color: Colors.white,
                                        letterSpacing: -1,
                                        fontSize: 14),
                                  ),
                                ),
                              ),
                              SizedBox(height: 10),
                              SizedBox(
                                height: 50,
                                width: 400,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.amber.shade900,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15.0),
                                    ),
                                  ),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              DeliverBarCode(
                                                orderId: widget.order.id,
                                              )),
                                    );
                                  },
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Iconsax.scan_barcode,
                                        size: 20,
                                        color: Colors.white,
                                      ),
                                      SizedBox(
                                        width: 20,
                                      ),
                                      const Text(
                                        "Livrer la commande",
                                        style: TextStyle(
                                            fontSize: 16.0,
                                            color: Colors.white,
                                            letterSpacing: -1),
                                      ),
                                    ],
                                  ),
                                ),
                              )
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

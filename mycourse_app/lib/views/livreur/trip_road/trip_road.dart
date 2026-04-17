import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:mycourse_app/services/order_service.dart';
import 'package:mycourse_app/utils/constant.dart';
import 'package:mycourse_app/views/livreur/barcode_scan.dart';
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
 
  BitmapDescriptor customIcon = BitmapDescriptor.defaultMarker;

  Set<Polyline> _polylines = {};
  List<LatLng> polylineCoordinates = [];
  PolylinePoints polylinePoints = PolylinePoints();

  StreamSubscription<Position>? positionStream;
  Position? currentPosition;

  late double shopLatitude;
  late double shopLongitude;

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
late Uri dialNumber;
 

 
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
    positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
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
        .loadString('asset/map_style/map_style.json')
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
  
  Uint8List base64ToImage(String base64String) {
  if (base64String.contains(',')) {
    base64String = base64String.split(',')[1];
  }
  return base64Decode(base64String);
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
                      markerId: const MarkerId('current_location'),
                      position: LatLng(position.latitude, position.longitude),
                      icon: customIcon,
                    ),
                    // Marqueur destination
                    Marker(
                      markerId: const MarkerId('destination'),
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
                      boxShadow: const [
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
                              style: const TextStyle(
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
                      const SizedBox(width: 5),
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
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            child: Column(
                              children: [
                                ListTile(
                                    title: SizedBox(
                                      width: 150,
                                      child: Text(widget.order.products[0].shopName,
                                          style: TextStyle(
                                              color: Colors.amber.shade900,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: -1),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis),
                                    ),
                                    leading: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.memory(
                                        base64ToImage(widget.order.products[0].shopLogo),
                                        width: 60,
                                        height: 60,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: 5),
                                        Row(
                                          children: [
                                            Icon(Icons.location_on,
                                                color: Colors.grey.shade700,
                                                size: 20),
                                            const SizedBox(width: 5),
                                            SizedBox(
                                              width: 90,
                                              child: Text(
                                                  widget
                                                      .order.products[0].shopAdress,
                                                  style: TextStyle(
                                                      color: Colors.grey.shade700,
                                                      fontSize: 14,
                                                      letterSpacing: -1),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 5),
                                        Row(
                                          children: [
                                            Icon(Icons.phone,
                                                color: Colors.grey.shade700,
                                                size: 20),
                                            const SizedBox(width: 5),
                                            Text(
                                                widget
                                                    .order.products[0].shopPhone,
                                                style: TextStyle(
                                                    color: Colors.grey.shade700,
                                                    fontSize: 14,
                                                    letterSpacing: -1)),
                                          ],
                                        ),
                                      ],
                                    ),
                                    trailing:
                                    ElevatedButton(
                                      onPressed: _callNumber,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:  Colors.amber.shade900,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10.0),
                                      ),),
                                      child: const Text('Appeler', style: TextStyle(color: Colors.white, letterSpacing: -1, fontSize: 14),),
                                    ),
                                  ),
                                const SizedBox(height: 10),
                                
                               
                                 SizedBox(
                                        height: 50,
                                        width: 400,
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                Colors.amber.shade900,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(15.0),
                                            ),
                                          ),
                                          onPressed: () {
                                             Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => BarcodeScannerPage( order: widget.order,)),
                );
                                            
                                            
                                          },
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Icon(Iconsax.scan_barcode, size: 20,color: Colors.white,),
                                              SizedBox(width: 20,),
                                              const Text(
                                                "Retrait de commande",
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
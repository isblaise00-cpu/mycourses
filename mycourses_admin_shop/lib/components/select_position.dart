import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:iconsax/iconsax.dart';

class SelectPosition extends StatefulWidget {
  const SelectPosition({super.key});

  @override
  State<SelectPosition> createState() => _SelectPositionState();
}

class _SelectPositionState extends State<SelectPosition> {
  final _addressController = TextEditingController();
  LatLng? _selectedPosition;
  LatLng? _initialPosition;
  Set<Marker> _markers = {};
  String mapStyle = '';
  final Completer<GoogleMapController> _controller = Completer();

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
        'Location permissions are permanently denied, we cannot request permissions.',
      );
    }
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    setState(() {
      _initialPosition = LatLng(position.latitude, position.longitude);
      _markers = {
        Marker(
          markerId: MarkerId('initial_location'),
          position: _initialPosition!,
          infoWindow: InfoWindow(title: "Votre position"),
        ),
      };
    });
    return position;
  }

  Future<void> _getLocation() async {
    try {
      Position position = await _determinePosition();
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isNotEmpty) {
        final Placemark pos = placemarks[0];
        setState(() {
          _addressController.text =
              '${pos.name}, ${pos.administrativeArea}, ${pos.subAdministrativeArea}, ${pos.locality}';
          print('Adresse : ${_addressController.text}');
        });
      }
    } catch (e) {
      setState(() {
        _addressController.text = 'Impossible de récupérer votre position';
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Veuillez choisir votre position',
          style: TextStyle(
            fontSize: 16,
            letterSpacing: -1,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.grey.shade100,
      ),
      body: _initialPosition == null
          ? Center(
              child: CircularProgressIndicator(color: Colors.amber.shade900),
            )
          : Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: _initialPosition!,
                    zoom: 16.0,
                  ),
                  onTap: _onMapTapped,
                  markers: _markers,
                  myLocationButtonEnabled: false,
                  myLocationEnabled: true,
                  zoomControlsEnabled: false,
                  onMapCreated: (GoogleMapController controller) {
                    if (!_controller.isCompleted) {
                      // Vérifiez si le Completer est déjà complété
                      _controller.complete(controller);
                    }
                  },
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 40,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.82,
                        child: TextFormField(
                          enabled: false,
                          style: TextStyle(
                            letterSpacing: -0.5,
                            color: Colors.black,
                            fontSize: 14,
                          ),
                          controller: _addressController,
                          decoration: InputDecoration(
                            filled: true,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 10,
                            ),
                            prefixIcon: Icon(
                              Iconsax.map,
                              color: Colors.black87,
                            ),
                            labelText: "Adresse",
                            labelStyle: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 14,
                              letterSpacing: -1,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            fillColor: Colors.grey.shade300,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez entrer votre adresse';
                            }
                            return null;
                          },
                        ),
                      ),
                      GestureDetector(
                        onTap: _getLocation,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.amber.shade900,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Icon(
                              Icons.location_on_outlined,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 20,
                  left: 5,
                  child: SizedBox(
                    height: 50,
                    width: MediaQuery.of(context).size.width,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber.shade900,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15.0),
                        ),
                      ),
                      onPressed: () {
                        if (_selectedPosition != null ||
                            _initialPosition != null) {
                          LatLng positionToReturn =
                              _selectedPosition ?? _initialPosition!;
                          Navigator.pop(context, {
                            'address': _addressController.text,
                            'latitude': positionToReturn.latitude,
                            'longitude': positionToReturn.longitude,
                          });
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "Veuillez sélectionner une position.",
                              ),
                            ),
                          );
                        }
                      },
                      child: const Text(
                        'Confirmer ma position',
                        style: TextStyle(
                          fontSize: 16,
                          letterSpacing: -1,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  void _onMapTapped(LatLng position) async {
    setState(() {
      _selectedPosition = position;
      _markers = {
        Marker(
          markerId: MarkerId('selected_location'),
          position: position,
          infoWindow: InfoWindow(title: "Position choisie"),
        ),
      };
    });

    // Géocodage inverse pour obtenir l'adresse
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isNotEmpty) {
        final Placemark pos = placemarks[0];
        setState(() {
          _addressController.text =
              '${pos.name}, ${pos.administrativeArea}, ${pos.subAdministrativeArea}, ${pos.locality}';
          print('Adresse : ${_addressController.text}');
        });
      }
    } catch (e) {
      setState(() {
        _addressController.text = 'Impossible de récupérer l\'adresse';
        print('Erreur de géocodage : $e');
      });
    }
  }
}

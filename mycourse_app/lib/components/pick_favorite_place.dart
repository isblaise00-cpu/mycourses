import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:iconsax/iconsax.dart';
import 'package:mycourse_app/utils/constant.dart';
import 'package:http/http.dart' as http;

class PickFavoritePlace extends StatefulWidget {
  const PickFavoritePlace({super.key, required this.userId});
  final int userId;

  @override
  State<PickFavoritePlace> createState() => _PickFavoritePlaceState();
}

class _PickFavoritePlaceState extends State<PickFavoritePlace> {
  final _addressController = TextEditingController();
  final _searchfieldController = TextEditingController();
  LatLng? _selectedPosition;
  LatLng? _initialPosition;
  bool _isLoading = false;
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
          'Location permissions are permanently denied, we cannot request permissions.');
    }
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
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
      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);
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

  Future<void> _saveThisPlace(String name, double lng, double lat) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final url = Uri.parse('${FavoritePlaceConstants.uri}/register');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'name': name,
          'lng': lng,
          'lat': lat,
          'userId': widget.userId,
        }),
      );
      if (response.statusCode == 201) {
        if (mounted) {
          showSuccessDialogPlaceAdded(context);
        }
      } 
      else if (response.statusCode == 401) {
        if (mounted) {
          showUsedNetworkDialog(context);
        }
      }
         else if (response.statusCode == 409) {
        if (mounted) {
         showAllReadyExistPlaceDialog(context);
        }
        
      } else {
        if (mounted) {
          showUsedNetworkDialog(context);
        }
      }
    } catch (e) {
      if (mounted) {
        showUsedNetworkDialog(context);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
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
         
          title:  Row(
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
                      child: Icon(
                        Icons.keyboard_arrow_left_outlined,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              const SizedBox(
                width: 10,
              ),
              Text(
                'Veuillez choisir votre position',
                style: TextStyle(
                    fontSize: 16, letterSpacing: -1, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          backgroundColor: Colors.grey.shade100,
        ),
        body: _initialPosition == null
            ? Center(
                child: CircularProgressIndicator(
                color: Colors.amber.shade900,
              ))
            : Stack(children: [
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 40),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.82,
                        child: TextFormField(
                          enabled: false,
                          style: TextStyle(
                              letterSpacing: -1,
                              color: Colors.black,
                              fontSize: 14),
                          controller: _addressController,
                          decoration: InputDecoration(
                              filled: true,
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 10),
                              prefixIcon: Icon(
                                Iconsax.map,
                                color: Colors.black87,
                              ),
                              labelText: "Adresse",
                              labelStyle: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 14,
                                  letterSpacing: -1),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                              fillColor: Colors.grey.shade300),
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
                              child: Icon(Icons.location_on_outlined,
                                  color: Colors.white),
                            )),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 100),
                  child: SizedBox(
                    height: 50,
                    child: GooglePlaceAutoCompleteTextField(
                      textStyle: TextStyle(
                        letterSpacing: -1,
                        color: Colors.black,
                        fontSize: 14,
                      ),
                      boxDecoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      textEditingController: _searchfieldController,
                      googleAPIKey: google_api_key,
                      inputDecoration: InputDecoration(
                        filled: true,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 10),
                        prefixIcon: Icon(
                          Iconsax.search_favorite,
                          color: Colors.black87,
                        ),
                        labelText: "Rechercher une adresse....",
                        labelStyle: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 14,
                            letterSpacing: -1),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                        fillColor: Colors.grey.shade300,
                      ),
                      debounceTime:
                          800, // Add a small delay to reduce API calls
                      isLatLngRequired: true,
                      getPlaceDetailWithLatLng: (Prediction prediction) {
                        // When a place is selected
                        if (prediction.lat != null && prediction.lng != null) {
                          LatLng selectedLocation = LatLng(
                            double.parse(prediction.lat!),
                            double.parse(prediction.lng!),
                          );

                          setState(() {
                            _selectedPosition = selectedLocation;
                            _markers = {
                              Marker(
                                markerId: MarkerId('searched_location'),
                                position: selectedLocation,
                                infoWindow:
                                    InfoWindow(title: "Position recherchée"),
                              ),
                            };
                            _addressController.text =
                                prediction.description ?? '';
                          });

                          // Move camera to the selected location
                          _controller.future.then((controller) {
                            controller.animateCamera(
                              CameraUpdate.newLatLng(selectedLocation),
                            );
                          });
                        }
                      },
                      itemClick: (Prediction prediction) {
                        _searchfieldController.text =
                            prediction.description ?? '';
                      },
                    ),
                  ),
                ),
                Positioned(
                  bottom: 20,
                  left: 5,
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
                      onPressed: () {
                        if (_selectedPosition != null ||
                            _initialPosition != null) {
                          LatLng positionToReturn =
                              _selectedPosition ?? _initialPosition!;
                          _saveThisPlace(
                            _addressController.text,
                            positionToReturn.longitude,
                            positionToReturn.latitude,
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(
                                    "Veuillez sélectionner une position.")),
                          );
                        }
                      },
                      child: const Text(
                        'Confirmer ma position',
                        style: TextStyle(
                            fontSize: 16,
                            letterSpacing: -1,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ]));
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
      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);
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

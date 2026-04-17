import 'package:geolocator/geolocator.dart';

import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:mycourses_delivere/utils/constants.dart';

class LocationService {
  final double distanceThreshold = 10.0;
  Position? _lastPosition;

  Stream<Position> trackUserLocation() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).where((Position position) {
      if (_lastPosition == null) {
        _lastPosition = position;
        return true;
      }

      double distance = Geolocator.distanceBetween(
        _lastPosition!.latitude,
        _lastPosition!.longitude,
        position.latitude,
        position.longitude,
      );

      if (distance >= distanceThreshold) {
        _lastPosition = position;
        return true;
      }
      return false;
    });
  }

  Future<void> updateServerLocation(Position position, int id) async {
    try {
      final url =
          Uri.parse('${DeliveryConstants.uri}/delivere/update/position/$id');
      final response = await http.patch(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'latitude': position.latitude,
          'longitude': position.longitude,
        }),
      );

      if (response.statusCode == 200) {
        print('Position mise à jour avec succès');
      } else {
        print('Erreur HTTP: ${response.statusCode}');
        print(response.body);
      }
    } catch (e) {
      print('Erreur réseau: $e');
    }
  }

  void startTracking(int id) {
    trackUserLocation().listen((Position position) {
      updateServerLocation(position, id);
    });
  }
}

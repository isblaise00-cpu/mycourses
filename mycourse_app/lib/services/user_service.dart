import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:mycourse_app/utils/constant.dart';

class RayonService {
  // Fonction pour récupérer les rayons depuis l'API
  Future<List<dynamic>> fetchRayons(String shopId) async {
    final response = await http.get(Uri.parse('${RayConstants.uri}/$shopId'));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      if (data.isNotEmpty) {
        return data; // Retourner les données si trouvées
      } else {
        print('Aucun rayon trouvé.');
        return [];
      }
    } else {
      throw Exception('Échec de la récupération des rayons');
    }
  }
}

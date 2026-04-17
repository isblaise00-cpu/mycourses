// lib/services/rayon_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mycourses_admin_shop/utils/constants.dart';
import '../models/rayon.dart';

class RayonService {
  Future<List<Rayon>> fetchBySecteur(int secteurId) async {
    final uri = Uri.parse('${RayConstants.uri}/secteur/$secteurId');
    final resp = await http.get(uri);

    if (resp.statusCode == 200) {
      final List<dynamic> body = jsonDecode(resp.body)['rayons'];
      return body.map((e) => Rayon.fromJson(e)).toList();
    } else if (resp.statusCode == 404) {
      throw Exception("Secteur introuvable");
    } else {
      throw Exception("Erreur serveur");
    }
  }
}

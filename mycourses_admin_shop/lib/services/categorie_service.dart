// lib/services/categorie_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mycourses_admin_shop/models/categorie.dart';
import 'package:mycourses_admin_shop/utils/constants.dart';

class CategorieService {
  /// Récupère toutes les catégories d'un rayon donné
  Future<List<Categorie>> fetchCategories(int rayonId) async {
    final response = await http.get(
      Uri.parse('${CategoryConstants.uri}/rayon/$rayonId'),

      headers: {'Content-Type': 'application/json; charset=UTF-8'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> list = jsonDecode(response.body)['categories'];
      return list.map((e) => Categorie.fromJson(e)).toList();
    } else if (response.statusCode == 404) {
      throw Exception('Rayon introuvable');
    } else {
      throw Exception('Erreur serveur ${response.statusCode}');
    }
  }

  /// Récupère **toutes** les catégories (si tu as une route globale)
  Future<List<Categorie>> fetchAll() async {
    final response = await http.get(
      Uri.parse('${CategoryConstants.uri}/all'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> list = jsonDecode(response.body)['categories'];
      return list.map((e) => Categorie.fromJson(e)).toList();
    }
    throw Exception('Erreur ${response.statusCode}');
  }
}

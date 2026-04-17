// lib/models/categorie.dart
class Categorie {
  final int id;
  final String name;
  final int rayonId;
  final String rayonName;
  final String secteurName;

  Categorie({
    required this.id,
    required this.name,
    required this.rayonId,
    required this.rayonName,
    required this.secteurName,
  });

  factory Categorie.fromJson(Map<String, dynamic> json) => Categorie(
    id: int.parse(json['id'].toString()),
    rayonId: int.parse(json['rayon_id'].toString()),
    name: json['name'],

    rayonName: json['rayon_name'],
    secteurName: json['secteur_name'],
  );
}

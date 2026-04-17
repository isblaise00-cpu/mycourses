// lib/models/rayon.dart
class Rayon {
  final int id;
  final String name;
  final int secteurId;
  final String secteurName;

  Rayon({
    required this.id,
    required this.name,
    required this.secteurId,
    required this.secteurName,
  });

  factory Rayon.fromJson(Map<String, dynamic> json) => Rayon(
    id: int.parse(json['id'].toString()),
    secteurId: int.parse(json['secteur_id'].toString()),
    name: json['name'],

    secteurName: json['secteur_name'],
  );
}

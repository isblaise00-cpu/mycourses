class Produit {
  final int id;
  final String name;
  final String? description;
  final double price;
  final int stock;
  final int securite;
  final int rayonId;
  final int categorieId;
  final String? photoUrl;
  final String? imgPath;
  final bool isSolde;
  final double? newPrice;

  Produit({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    required this.stock,
    required this.securite,
    required this.rayonId,
    required this.categorieId,
    this.photoUrl,
    this.imgPath,
    this.isSolde = false,
    this.newPrice,
  });

  factory Produit.fromJson(Map<String, dynamic> j) => Produit(
    id: j['id'],
    name: j['name'] ?? '',
    description: j['description'],
    price: double.tryParse(j['price'].toString()) ?? 0,
    stock: int.tryParse(j['stock'].toString()) ?? 0,
    securite: int.tryParse(j['securite'].toString()) ?? 0,

    rayonId: int.parse(j['rayon_id'].toString()),
    categorieId: int.parse(j['categorie_id'].toString()),
    photoUrl: j['photo_url'],
    imgPath: j['image_path'],
    isSolde: j['isSolde'] == 'oui',
    newPrice: double.tryParse(j['newPrice'].toString()),
  );
}

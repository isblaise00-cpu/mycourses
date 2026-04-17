import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mycourses_admin_shop/models/produit.dart';
import 'package:mycourses_admin_shop/utils/constants.dart';

class ProductService {
  // ----------- Helpers -----------

  Future<String?> _getToken() async {
    return (await SharedPreferences.getInstance()).getString('shop_token');
  }

  Future<String?> _getShopId() async {
    return (await SharedPreferences.getInstance()).getString('shop_id');
  }

  Map<String, String> _headers(String token) => {
    'Content-Type': 'application/json; charset=UTF-8',
    'Authorization': 'Bearer $token',
  };

  // ----------- GET : Produits du shop -----------
  Future<List<Produit>> getProductsByStore() async {
    final shopId = await _getShopId();
    final token = await _getToken();

    if (shopId == null || token == null) {
      throw Exception("Shop ID ou token manquant");
    }

    final res = await http.get(
      Uri.parse('${ProductConstants.uri}/store/$shopId'),
      headers: _headers(token),
    );

    if (res.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(res.body);
      return jsonList.map((e) => Produit.fromJson(e)).toList();
    } else {
      throw Exception("Erreur ${res.statusCode} : ${res.body}");
    }
  }

  // ----------- POST : Ajouter un produit -----------
  Future<bool> addProduct({
    required String name,
    required String description,
    required double price,
    required int stock,
    required int securite,
    required String rayonId,
    required String categorieId,
    required bool isSolde,
    double? newPrice,
    required File imageFile,
  }) async {
    final token = await _getToken();
    final shopId = await _getShopId();

    if (token == null || shopId == null) return false;

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${ProductConstants.uri}/add-mobile'),
    );

    request.headers['Authorization'] = 'Bearer $token';

    request.fields.addAll({
      'shopId': shopId,
      'name': name,
      'description': description,
      'price': price.toString(),
      'stock': stock.toString(),
      'securite': securite.toString(),
      'rayon': rayonId,
      'categorieId': categorieId,
      'isSolde': isSolde ? 'oui' : 'non',
      if (newPrice != null) 'newPrice': newPrice.toString(),
    });

    final mimeType = _getMimeType(imageFile.path);
    request.files.add(
      await http.MultipartFile.fromPath(
        'image',
        imageFile.path,
        contentType: MediaType.parse(mimeType),
      ),
    );

    final streamedRes = await request.send();
    final res = await http.Response.fromStream(streamedRes);

    return res.statusCode == 201;
  }

  // ----------- PUT : Modifier un produit -----------
  Future<bool> updateProduct({
    required String productId,
    required String name,
    required String description,
    required double price,
    required int stock,
    required int securite,
    required String rayon,
    required String categorieId,
    required bool isSolde,
    double? newPrice,
    File? imageFile,
  }) async {
    final token = await _getToken();
    if (token == null) return false;

    final request = http.MultipartRequest(
      'PUT',
      Uri.parse('${ProductConstants.uri}/update-mobile/$productId'),
    );

    request.headers['Authorization'] = 'Bearer $token';

    request.fields.addAll({
      'name': name,
      'description': description,
      'price': price.toString(),
      'stock': stock.toString(),
      'securite': securite.toString(),
      'rayon': rayon,
      'categorieId': categorieId,
      'isSolde': isSolde ? 'oui' : 'non',
      if (newPrice != null) 'newPrice': newPrice.toString(),
    });

    if (imageFile != null) {
      final mimeType = _getMimeType(imageFile.path);
      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          imageFile.path,
          contentType: MediaType.parse(mimeType),
        ),
      );
    }

    final streamedRes = await request.send();
    final res = await http.Response.fromStream(streamedRes);

    return res.statusCode == 200;
  }

  // ----------- DELETE : Supprimer un produit -----------
  Future<bool> deleteProduct(String productId) async {
    final token = await _getToken();
    if (token == null) return false;

    final res = await http.delete(
      Uri.parse('${ProductConstants.uri}/delete/$productId'),
      headers: _headers(token),
    );

    return res.statusCode == 200;
  }

  // ----------- Image Picker -----------
  Future<File?> pickImageFromGallery() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    return picked != null ? File(picked.path) : null;
  }

  Future<File?> takePhoto() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.camera);
    return picked != null ? File(picked.path) : null;
  }

  // ----------- Outils -----------
  String _getMimeType(String path) {
    final ext = path.split('.').last.toLowerCase();
    switch (ext) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }
}

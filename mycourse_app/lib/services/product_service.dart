import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/constant.dart';
import 'package:http_parser/http_parser.dart';

class ProductService {
  // Récupérer le token d'authentification du shop
  Future<String?> _getAuthToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('shop_token');
      print('🔑 Token récupéré: ${token != null ? "Présent" : "Absent"}');
      return token;
    } catch (e) {
      print('❌ Erreur récupération token: $e');
      return null;
    }
  }

  // Récupérer l'ID du shop
  Future<String?> _getShopId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final shopId = prefs.getString('shop_id');
      print('🏪 Shop ID récupéré: ${shopId ?? "Absent"}');
      return shopId;
    } catch (e) {
      print('❌ Erreur récupération shop_id: $e');
      return null;
    }
  }

  // Récupérer tous les produits d'un shop
  Future<List<Map<String, dynamic>>> getProductsByStore() async {
    print('🚀 Début récupération produits par shop');

    try {
      final shopId = await _getShopId();
      if (shopId == null) {
        print('❌ Shop ID manquant - impossible de récupérer les produits');
        throw Exception('Shop ID non trouvé');
      }

      print('📡 Envoi requête GET vers: ${ProductConstants.uri}/$shopId');

      final response = await http.get(
        Uri.parse('${ProductConstants.uri}/products/shop/$shopId'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
      );

      print('📊 Statut de la réponse: ${response.statusCode}');
      print(
          '📄 Corps de la réponse: ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}...');

      if (response.statusCode == 200) {
        final List<dynamic> jsonResponse = jsonDecode(response.body);
        final products = List<Map<String, dynamic>>.from(jsonResponse);
        print('✅ ${products.length} produits récupérés avec succès');

        // Log des premiers produits pour debug
        if (products.isNotEmpty) {
          print('📦 Premier produit: ${products.first}');
        }

        return products;
      } else {
        print('❌ Erreur récupération produits: ${response.statusCode}');
        print('❌ Message d\'erreur: ${response.body}');
        throw Exception(
            'Erreur lors de la récupération des produits: ${response.statusCode}');
      }
    } catch (e) {
      print('💥 Erreur réseau récupération produits: $e');
      throw Exception('Erreur réseau: $e');
    }
  }

  // Ajouter un nouveau produit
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
    print('🚀 Début ajout produit: $name');

    try {
      final token = await _getAuthToken();
      final shopId = await _getShopId();

      if (token == null || shopId == null) {
        print('❌ Token ou shop_id manquant');
        return false;
      }

      print(
          '📡 Envoi requête POST vers: ${ProductConstants.uri}/addproductsForMobile');
      print('🔍 Données à envoyer:');
      print('   - shopId: $shopId');
      print('   - rayonId: $rayonId');
      print('   - name: $name');
      print('   - price: $price');
      print('   - categorieId: $categorieId');
      print('   - stock: $stock');
      print('   - securite: $securite');
      print('   - isSolde: $isSolde');
      if (newPrice != null) print('   - newPrice: $newPrice');

      // Créer la requête multipart
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${ProductConstants.uri}/addproductsForMobile'),
      );

      // Ajouter les headers
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Content-Type'] = 'multipart/form-data';

      // Ajouter les champs texte
      request.fields['shopId'] = shopId;
      request.fields['name'] = name;
      request.fields['description'] = description;
      request.fields['price'] = price.toString();
      request.fields['stock'] = stock.toString();
      request.fields['securite'] = securite.toString();
      request.fields['rayon'] = rayonId;
      request.fields['categorieId'] = categorieId;
      request.fields['isSolde'] = isSolde ? 'oui' : 'non';

      if (isSolde && newPrice != null) {
        request.fields['newPrice'] = newPrice.toString();
      }

      // Vérifier que le fichier existe
      if (!await imageFile.exists()) {
        print('❌ Le fichier image n\'existe pas: ${imageFile.path}');
        return false;
      }

      // Traitement de l'image
      print('📸 Traitement de l\'image: ${imageFile.path}');
      final extension = imageFile.path.split('.').last.toLowerCase();
      print('📄 Extension de l\'image: $extension');

      // Déterminer le MIME type basé sur l'extension
      String mimeType;
      String finalExtension;

      switch (extension) {
        case 'jpg':
        case 'jpeg':
          mimeType = 'image/jpeg';
          finalExtension = '.jpg';
          break;
        case 'png':
          mimeType = 'image/png';
          finalExtension = '.png';
          break;
        case 'webp':
          mimeType = 'image/webp';
          finalExtension = '.webp';
          break;
        default:
          // Par défaut, traiter comme JPEG
          mimeType = 'image/jpeg';
          finalExtension = '.jpg';
          print('⚠️ Extension inconnue, traitement comme JPEG');
      }

      print('🎯 MIME type déterminé: $mimeType');
      print('📄 Extension finale: $finalExtension');

      // Générer un nom de fichier unique
      final fileName =
          'mobile_${DateTime.now().millisecondsSinceEpoch}$finalExtension';

      // Ajouter le fichier image à la requête
      try {
        final multipartFile = await http.MultipartFile.fromPath(
          'img_mob', // Nom du champ attendu par le backend
          imageFile.path,
          filename: fileName,
          contentType: MediaType.parse(mimeType),
        );

        request.files.add(multipartFile);
        print('✅ Fichier image ajouté à la requête: $fileName');
        print('📏 Taille du fichier: ${await imageFile.length()} bytes');
      } catch (e) {
        print('❌ Erreur lors de l\'ajout du fichier: $e');
        return false;
      }

      // Debug: afficher tous les champs de la requête
      print('📤 Champs de la requête:');
      request.fields.forEach((key, value) {
        print('   - $key: $value');
      });

      print('📤 Fichiers de la requête:');
      for (var file in request.files) {
        print('   - ${file.field}: ${file.filename} (${file.contentType})');
      }

      // Envoyer la requête
      print('📤 Envoi de la requête...');
      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Timeout: La requête a pris trop de temps');
        },
      );

      final response = await http.Response.fromStream(streamedResponse);

      print('📊 Statut de la réponse: ${response.statusCode}');
      print('📄 Corps de la réponse: ${response.body}');

      // Debug: afficher les headers de réponse
      print('📋 Headers de réponse:');
      response.headers.forEach((key, value) {
        print('   - $key: $value');
      });

      if (response.statusCode == 201) {
        print('✅ Produit ajouté avec succès');

        // Parser la réponse pour récupérer l'ID du produit
        try {
          final responseData = json.decode(response.body);
          print('🆔 ID du nouveau produit: ${responseData['productId']}');
        } catch (e) {
          print('⚠️ Impossible de parser la réponse JSON: $e');
        }

        return true;
      } else {
        print('❌ Erreur ajout produit: ${response.statusCode}');
        print('❌ Message d\'erreur: ${response.body}');

        // Essayer de parser le message d'erreur
        try {
          final errorData = json.decode(response.body);
          print('❌ Message d\'erreur détaillé: ${errorData['message']}');
        } catch (e) {
          print('⚠️ Impossible de parser le message d\'erreur');
        }

        return false;
      }
    } catch (e) {
      print('💥 Erreur réseau ajout produit: $e');
      print('💥 Type d\'erreur: ${e.runtimeType}');

      if (e is SocketException) {
        print('🌐 Erreur de connexion réseau');
      } else if (e is TimeoutException) {
        print('⏰ Timeout de la requête');
      } else if (e is FormatException) {
        print('📝 Erreur de format des données');
      }

      return false;
    }
  }

  // Mettre à jour un produit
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
    print('🚀 Début mise à jour produit: $productId');

    try {
      final token = await _getAuthToken();

      if (token == null) {
        print('❌ Token manquant');
        return false;
      }

      print(
          '📡 Envoi requête PUT vers: ${ProductConstants.uri}/edit/$productId');

      // Créer la requête multipart
      var request = http.MultipartRequest(
        'PUT',
        Uri.parse('${ProductConstants.uri}/edit/$productId'),
      );

      // Ajouter les headers
      request.headers['Authorization'] = 'Bearer $token';

      // Ajouter les champs texte
      request.fields['name'] = name;
      request.fields['description'] = description;
      request.fields['price'] = price.toString();
      request.fields['stock'] = stock.toString();
      request.fields['securite'] = securite.toString();
      request.fields['rayon'] = rayon;
      request.fields['categorieId'] = categorieId;
      request.fields['isSolde'] = isSolde ? 'oui' : 'non';
      if (newPrice != null) {
        request.fields['newPrice'] = newPrice.toString();
      }

      // Ajouter l'image si fournie
      if (imageFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'image',
            imageFile.path,
          ),
        );
      }

      print('📤 Envoi de la requête...');
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('📊 Statut de la réponse: ${response.statusCode}');
      print('📄 Corps de la réponse: ${response.body}');

      if (response.statusCode == 200) {
        print('✅ Produit mis à jour avec succès');
        return true;
      } else {
        print('❌ Erreur mise à jour produit: ${response.statusCode}');
        print('❌ Message d\'erreur: ${response.body}');
        return false;
      }
    } catch (e) {
      print('💥 Erreur réseau mise à jour produit: $e');
      return false;
    }
  }

  // Supprimer un produit
  Future<bool> deleteProduct(String productId) async {
    print('🚀 Début suppression produit: $productId');

    try {
      final token = await _getAuthToken();

      if (token == null) {
        print('❌ Token manquant');
        return false;
      }

      print(
          '📡 Envoi requête DELETE vers: ${ProductConstants.uri}/delete/$productId');

      final response = await http.delete(
        Uri.parse('${ProductConstants.uri}/delete/$productId'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      );

      print('📊 Statut de la réponse: ${response.statusCode}');
      print('📄 Corps de la réponse: ${response.body}');

      if (response.statusCode == 200) {
        print('✅ Produit supprimé avec succès');
        return true;
      } else {
        print('❌ Erreur suppression produit: ${response.statusCode}');
        print('❌ Message d\'erreur: ${response.body}');
        return false;
      }
    } catch (e) {
      print('💥 Erreur réseau suppression produit: $e');
      return false;
    }
  }

  // Sélectionner une image depuis la galerie
  Future<File?> pickImageFromGallery() async {
    print('📸 Sélection image depuis la galerie');
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);

      if (image != null) {
        print('✅ Image sélectionnée: ${image.path}');
        return File(image.path);
      } else {
        print('❌ Aucune image sélectionnée');
        return null;
      }
    } catch (e) {
      print('💥 Erreur sélection image galerie: $e');
      return null;
    }
  }

  // Prendre une photo avec l'appareil photo
  Future<File?> takePhoto() async {
    print('📸 Prise de photo avec l\'appareil photo');
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.camera);

      if (image != null) {
        print('✅ Photo prise: ${image.path}');
        return File(image.path);
      } else {
        print('❌ Aucune photo prise');
        return null;
      }
    } catch (e) {
      print('💥 Erreur prise de photo: $e');
      return null;
    }
  }
}

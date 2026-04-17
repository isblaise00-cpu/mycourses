import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:convert';
import 'dart:math' as math;
import '../Utils/colors.dart';
import '../Utils/admin_styles.dart';

import '../config/size_config.dart';
import 'package:mycourse_app/services/product_service.dart';
import 'package:mycourse_app/services/rayon_service.dart';
import 'package:mycourse_app/services/categorie_service.dart';
import 'ajouter_produit_page.dart';

class ProduitsPage extends StatefulWidget {
  const ProduitsPage({super.key});

  @override
  State<ProduitsPage> createState() => _ProduitsPageState();
}

class _ProduitsPageState extends State<ProduitsPage> {
  String? selectedRayonFilter;
  String? selectedCategorieFilter;
  bool showOnlyRupture = false;
  final ProductService _productService = ProductService();
  final RayonService _rayonService = RayonService();
  final CategorieService _categoryService = CategorieService();
  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _rayons = [];
  List<Map<String, dynamic>> _categories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    print('🚀 ProduitsPage initialisée');
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    print('🔄 Début chargement des produits dans ProduitsPage');
    try {
      setState(() {
        _isLoading = true;
      });

      print('📡 Chargement des données en parallèle...');

      // Charger les produits, rayons et catégories en parallèle
      final futures = await Future.wait([
        _productService.getProductsByStore(),
        _rayonService.getRayons(),
        _categoryService.getCategories(),
      ]);

      print('📊 Données récupérées:');
      print('   - Produits: ${futures[0]?.length ?? 0} éléments');
      print('   - Rayons: ${futures[1]?.length ?? 0} éléments');
      print('   - Catégories: ${futures[2]?.length ?? 0} éléments');

      setState(() {
        _products = futures[0]!;
        _rayons = futures[1]!;
        _categories = futures[2]!;
        _isLoading = false;
      });

      print('✅ Chargement terminé avec succès');
      print('📦 Produits chargés: ${_products.length}');
      print('🏷️ Rayons chargés: ${_rayons.length}');
      print('📂 Catégories chargées: ${_categories.length}');

      // Log détaillé des images pour chaque produit
      print('\n🔍 === DÉTAIL DES IMAGES DES PRODUITS ===');
      for (int i = 0; i < _products.length; i++) {
        final product = _products[i];
        final name = product['name']?.toString() ?? 'Produit ${i + 1}';

        print('\n📦 $name:');

        // Vérifier photo_url
        final photoUrl = product['photo_url']?.toString();
        if (photoUrl != null && photoUrl.isNotEmpty) {
          print(
              '   ✅ photo_url: ${photoUrl.substring(0, math.min(50, photoUrl.length))}... (${photoUrl.length} chars)');
        } else {
          print('   ❌ photo_url: NON DISPONIBLE');
        }

        // Vérifier img_mob
        final imgMob = product['img_mob']?.toString();
        if (imgMob != null && imgMob.isNotEmpty) {
          print(
              '   ✅ img_mob: ${imgMob.substring(0, math.min(50, imgMob.length))}... (${imgMob.length} chars)');
        } else {
          print('   ❌ img_mob: NON DISPONIBLE');
        }

        // Image qui sera utilisée
        final selectedImage = _getProductImage(product);
        if (selectedImage != null) {
          String source = selectedImage == photoUrl ? 'photo_url' : 'img_mob';
          print('   🎯 Image sélectionnée: $source');
        } else {
          print('   ⚠️ Aucune image - icône par défaut');
        }
      }
      print('\n🔍 === FIN DU DÉTAIL DES IMAGES ===\n');
    } catch (e) {
      print('❌ Erreur lors du chargement des produits: $e');
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: $e'),
          backgroundColor: MyAppColor.errorColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    print('🏗️ Construction de l\'interface ProduitsPage');
    print(
        '📊 État actuel: isLoading=$_isLoading, produits=${_products.length}');

    SizeConfig().init(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Produits",
                  style: AdminStyles.navTitleStyle.copyWith(
                    fontSize: 20,
                    letterSpacing: -1,
                  ),
                ),
                Text(
                  "Gérez votre inventaire de produits",
                  style: AdminStyles.bodySecondaryStyle.copyWith(
                    fontSize: 12,
                  ),
                ),
                SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AjouterProduitPage(),
                        ),
                      );
                      if (result == true) {
                        _loadProducts(); // Recharger les produits
                      }
                    },
                    icon: const Icon(Iconsax.add),
                    label: const Text("Nouveau Produit"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MyAppColor.amberPrimary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: SizeConfig.blockSizeVertical * 4),

            // Filtres
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: MyAppColor.cardColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Filtres",
                    style: AdminStyles.sectionTitleStyle.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 15),
                  Column(
                    children: [
                      CustomDropdown<String>(
                        initialItem: selectedRayonFilter ?? 'Tous les rayons',
                        items: ['Tous les rayons', ..._getUniqueRayons()],
                        decoration: CustomDropdownDecoration(
                          headerStyle: AdminStyles.bodyStyle.copyWith(
                            letterSpacing: -0.5,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          listItemStyle: AdminStyles.bodyStyle.copyWith(
                            letterSpacing: -0.5,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          closedBorderRadius: BorderRadius.circular(12),
                          expandedBorderRadius: BorderRadius.circular(12),
                          closedFillColor: MyAppColor.surfaceColor,
                          expandedFillColor: Colors.white,
                          closedBorder: Border.all(color: Colors.grey.shade300),
                          expandedBorder: Border.all(color: Colors.amber),
                        ),
                        onChanged: (value) {
                          setState(() {
                            selectedRayonFilter =
                                value == 'Tous les rayons' ? null : value;
                            selectedCategorieFilter = null;
                          });
                        },
                      ),
                      SizedBox(height: 15),
                      CustomDropdown<String>(
                        initialItem:
                            selectedCategorieFilter ?? 'Toutes les catégories',
                        decoration: CustomDropdownDecoration(
                          headerStyle: AdminStyles.bodyStyle.copyWith(
                            letterSpacing: -0.5,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          listItemStyle: AdminStyles.bodyStyle.copyWith(
                            letterSpacing: -0.5,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          closedBorderRadius: BorderRadius.circular(12),
                          expandedBorderRadius: BorderRadius.circular(12),
                          closedFillColor: MyAppColor.surfaceColor,
                          expandedFillColor: Colors.white,
                          closedBorder: Border.all(color: Colors.grey.shade300),
                          expandedBorder: Border.all(color: Colors.amber),
                        ),
                        items: [
                          'Toutes les catégories',
                          ..._getFilteredCategories()
                        ],
                        onChanged: (value) {
                          setState(() {
                            selectedCategorieFilter =
                                value == 'Toutes les catégories' ? null : value;
                          });
                        },
                      ),
                      SizedBox(height: 15),
                      CheckboxListTile(
                        title: Text(
                          'Rupture de stock',
                          style: AdminStyles.bodyStyle.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        value: showOnlyRupture,
                        onChanged: (value) {
                          setState(() {
                            showOnlyRupture = value ?? false;
                          });
                        },
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: SizeConfig.blockSizeVertical * 4),

            // Statistiques des produits
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: MyAppColor.cardColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildStatItem(
                    'Total Produits',
                    _getFilteredProducts().length.toString(),
                    Iconsax.box,
                    MyAppColor.amberPrimary,
                  ),
                  SizedBox(height: 20),
                  _buildStatItem(
                    'En Stock',
                    _getFilteredProducts()
                        .where((p) => int.parse(p['stock'].toString()) > 0)
                        .length
                        .toString(),
                    Iconsax.tick_circle,
                    MyAppColor.successColor,
                  ),
                  SizedBox(height: 20),
                  _buildStatItem(
                    'Rupture',
                    _getFilteredProducts()
                        .where((p) => int.parse(p['stock'].toString()) == 0)
                        .length
                        .toString(),
                    Iconsax.warning_2,
                    MyAppColor.errorColor,
                  ),
                  SizedBox(height: 20),
                  _buildStatItem(
                    'Valeur Stock',
                    '${_calculateStockValue().toStringAsFixed(0)} F CFA',
                    Iconsax.dollar_circle,
                    MyAppColor.infoColor,
                  ),
                ],
              ),
            ),
            SizedBox(height: SizeConfig.blockSizeVertical * 4),

            // Grille des produits
            Builder(
              builder: (context) {
                print(
                    '🔍 Vérification de l\'état d\'affichage: isLoading=$_isLoading, produits=${_products.length}');
                return Container();
              },
            ),
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_getFilteredProducts().isEmpty)
              Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        'Aucun produit trouvé',
                        style: AdminStyles.bodySecondaryStyle.copyWith(
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Produits totaux: ${_products.length}',
                        style: AdminStyles.bodySecondaryStyle.copyWith(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 1,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  childAspectRatio: 0.9,
                ),
                itemCount: _getFilteredProducts().length,
                itemBuilder: (context, index) {
                  return _buildProduitCard(_getFilteredProducts()[index]);
                },
              ),
          ],
        ),
      ),
    );
  }

  List<String> _getUniqueRayons() {
    return _rayons
        .map((r) => r['name']?.toString() ?? '')
        .where((r) => r.isNotEmpty)
        .toList();
  }

  List<String> _getFilteredCategories() {
    if (selectedRayonFilter == null) {
      return _categories
          .map((c) => c['name']?.toString() ?? '')
          .where((c) => c.isNotEmpty)
          .toList();
    }

    // Trouver l'ID du rayon sélectionné
    final selectedRayon = _rayons.firstWhere(
      (r) => r['name']?.toString() == selectedRayonFilter,
      orElse: () => {},
    );
    final rayonId = selectedRayon['id']?.toString();

    if (rayonId == null) return [];

    // Filtrer les catégories par rayon
    return _categories
        .where((c) => c['rayon_id']?.toString() == rayonId)
        .map((c) => c['name']?.toString() ?? '')
        .where((c) => c.isNotEmpty)
        .toList();
  }

  List<Map<String, dynamic>> _getFilteredProducts() {
    print('🔍 Début filtrage des produits');
    print('📦 Produits totaux: ${_products.length}');

    List<Map<String, dynamic>> filtered = _products;

    if (selectedRayonFilter != null) {
      print('🏷️ Filtrage par rayon: $selectedRayonFilter');
      // Trouver l'ID du rayon sélectionné
      final selectedRayon = _rayons.firstWhere(
        (r) => r['name']?.toString() == selectedRayonFilter,
        orElse: () => {},
      );
      final rayonId = selectedRayon['id']?.toString();
      print('🆔 ID rayon trouvé: $rayonId');

      if (rayonId != null) {
        filtered = filtered
            .where((p) => p['rayon_id']?.toString() == rayonId)
            .toList();
        print('📊 Produits après filtrage rayon: ${filtered.length}');
      }
    }

    if (selectedCategorieFilter != null) {
      print('📂 Filtrage par catégorie: $selectedCategorieFilter');
      // Trouver l'ID de la catégorie sélectionnée
      final selectedCategorie = _categories.firstWhere(
        (c) => c['name']?.toString() == selectedCategorieFilter,
        orElse: () => {},
      );
      final categorieId = selectedCategorie['id']?.toString();
      print('🆔 ID catégorie trouvé: $categorieId');

      if (categorieId != null) {
        filtered = filtered
            .where((p) => p['categorie_id']?.toString() == categorieId)
            .toList();
        print('📊 Produits après filtrage catégorie: ${filtered.length}');
      }
    }

    if (showOnlyRupture) {
      print('⚠️ Filtrage rupture de stock');
      filtered =
          filtered.where((p) => int.parse(p['stock'].toString()) == 0).toList();
      print('📊 Produits en rupture: ${filtered.length}');
    }

    print('✅ Filtrage terminé: ${filtered.length} produits affichés');
    return filtered;
  }

  double _calculateStockValue() {
    return _getFilteredProducts().fold(0.0, (sum, product) {
      final price = double.tryParse(product['price']?.toString() ?? '0') ?? 0.0;
      final stock = int.tryParse(product['stock']?.toString() ?? '0') ?? 0;
      return sum + (price * stock);
    });
  }

  Widget _buildStatItem(
      String title, String value, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 15),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: AdminStyles.headingStyle.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              title,
              style: AdminStyles.bodySecondaryStyle.copyWith(
                fontSize: 12,
                letterSpacing: -0.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String? _getProductImage(Map<String, dynamic> product) {
    // Prioriser photo_url s'il existe et n'est pas vide
    final photoUrl = product['photo_url']?.toString();
    if (photoUrl != null && photoUrl.trim().isNotEmpty) {
      print('🎯 Utilisation de photo_url pour le produit ${product['name']}');
      return photoUrl;
    }

    // Si photo_url n'est pas fourni, utiliser img_mob
    final imgMob = product['img_mob']?.toString();
    if (imgMob != null && imgMob.trim().isNotEmpty) {
      print('🎯 Utilisation de img_mob pour le produit ${product['name']}');
      return imgMob;
    }

    // Aucune image disponible
    print('⚠️ Aucune image disponible pour le produit ${product['name']}');
    return null;
  }

// === NOUVELLES FONCTIONS À AJOUTER ===

// Fonction pour nettoyer et normaliser les données base64
  String _normalizeBase64Data(String imageData) {
    print('🧹 Normalisation des données base64...');
    print('📊 Données originales - Longueur: ${imageData.length}');
    print(
        '🔍 Début: ${imageData.substring(0, math.min(50, imageData.length))}...');

    String cleanData = imageData.trim();

    // Supprimer le préfixe data:image si présent
    if (cleanData.startsWith('data:image/')) {
      final commaIndex = cleanData.indexOf(',');
      if (commaIndex != -1 && commaIndex < cleanData.length - 1) {
        cleanData = cleanData.substring(commaIndex + 1);
        print('🔧 Préfixe data:image supprimé');
      }
    }

    // Supprimer tous les espaces, retours à la ligne, etc.
    cleanData = cleanData.replaceAll(RegExp(r'\s+'), '');

    print('✨ Données nettoyées - Longueur: ${cleanData.length}');
    return cleanData;
  }

// Fonction pour valider les données base64
  bool _isValidBase64(String data) {
    // Vérifier la longueur minimale
    if (data.length < 100) {
      print('❌ Données trop courtes: ${data.length} caractères');
      return false;
    }

    // Vérifier les caractères valides pour base64
    final base64Regex = RegExp(r'^[A-Za-z0-9+/]*={0,2}$');
    if (!base64Regex.hasMatch(data)) {
      print('❌ Caractères invalides détectés dans les données base64');
      return false;
    }

    // Vérifier que c'est bien une image (signatures communes)
    if (!_hasValidImageSignature(data)) {
      print('❌ Signature d\'image non reconnue');
      return false;
    }

    return true;
  }

// Fonction pour vérifier les signatures d'images communes
  bool _hasValidImageSignature(String base64Data) {
    // JPEG: commence par /9j/
    if (base64Data.startsWith('/9j/')) {
      print('✅ Signature JPEG détectée');
      return true;
    }

    // PNG: commence par iVBORw0KGgo
    if (base64Data.startsWith('iVBORw0KGgo')) {
      print('✅ Signature PNG détectée');
      return true;
    }

    // WEBP: commence par UklGR
    if (base64Data.startsWith('UklGR')) {
      print('✅ Signature WEBP détectée');
      return true;
    }

    // GIF: commence par R0lGOD
    if (base64Data.startsWith('R0lGOD')) {
      print('✅ Signature GIF détectée');
      return true;
    }

    // BMP: commence par Qk
    if (base64Data.startsWith('Qk')) {
      print('✅ Signature BMP détectée');
      return true;
    }

    print('⚠️ Signature d\'image non reconnue, tentative quand même...');
    return true; // Permissif pour accepter d'autres formats
  }

// Fonction pour corriger le padding base64
  String _fixBase64Padding(String data) {
    final remainder = data.length % 4;
    if (remainder == 0) {
      return data;
    }

    final padding = 4 - remainder;
    final result = data + ('=' * padding);
    print('🔧 Padding corrigé: ajout de $padding caractères "="');
    return result;
  }

// Fonction pour vérifier la validité des bytes d'image
  bool _isValidImageBytes(Uint8List bytes) {
    if (bytes.length < 10) return false;

    // Vérifier les signatures d'image dans les bytes
    // JPEG: FF D8 FF
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      print('✅ Signature JPEG confirmée dans les bytes');
      return true;
    }

    // PNG: 89 50 4E 47 0D 0A 1A 0A
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47 &&
        bytes[4] == 0x0D &&
        bytes[5] == 0x0A &&
        bytes[6] == 0x1A &&
        bytes[7] == 0x0A) {
      print('✅ Signature PNG confirmée dans les bytes');
      return true;
    }

    // WEBP: 52 49 46 46 ... 57 45 42 50
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      print('✅ Signature WEBP confirmée dans les bytes');
      return true;
    }

    return false;
  }

// === REMPLACER LA FONCTION _buildProductImage EXISTANTE ===
  Widget _buildProductImage(String imageData, String categorieName) {
    print('🖼️ === DÉBUT CONSTRUCTION IMAGE ===');
    print('📊 Longueur données reçues: ${imageData.length} caractères');
    print(
        '🔍 Aperçu début: ${imageData.substring(0, math.min(30, imageData.length))}...');

    try {
      // Étape 1: Normaliser les données
      String normalizedData = _normalizeBase64Data(imageData);

      // Étape 2: Valider les données
      if (!_isValidBase64(normalizedData)) {
        print('❌ Données base64 invalides après normalisation');
        return _buildErrorIcon(categorieName);
      }

      // Étape 3: Corriger le padding
      String paddedData = _fixBase64Padding(normalizedData);

      // Étape 4: Décoder les données
      print('🔄 Tentative de décodage base64...');
      final bytes = base64Decode(paddedData);
      print('✅ Décodage réussi: ${bytes.length} bytes');

      // Étape 5: Vérifier que les bytes constituent une image valide
      if (bytes.isEmpty) {
        print('❌ Données décodées vides');
        return _buildErrorIcon(categorieName);
      }

      // Vérification des signatures d'image dans les bytes
      if (!_isValidImageBytes(bytes)) {
        print(
            '⚠️ Signature d\'image suspecte dans les bytes, tentative d\'affichage quand même');
      }

      print('✅ Image prête à être affichée');
      print('🖼️ === FIN CONSTRUCTION IMAGE ===');

      // Étape 6: Créer le widget Image.memory avec gestion d'erreur
      return Image.memory(
        bytes,
        fit: BoxFit.cover,
        width: double.infinity,
        gaplessPlayback: true, // Pour un affichage plus fluide
        errorBuilder: (context, error, stackTrace) {
          print('❌ Erreur lors de l\'affichage: $error');
          print('📊 Stack trace: $stackTrace');
          return _buildErrorIcon(categorieName);
        },
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded) {
            return child;
          }
          return AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            child: child,
          );
        },
      );
    } catch (e, stackTrace) {
      print('❌ Exception lors de la construction de l\'image: $e');
      print('📊 Stack trace: $stackTrace');
      print('📄 Type d\'exception: ${e.runtimeType}');

      if (e is FormatException) {
        print('🔍 Erreur de format - données base64 corrompues');
      } else if (e is ArgumentError) {
        print('🔍 Erreur d\'argument - données invalides');
      }

      return _buildErrorIcon(categorieName);
    }
  }

// === REMPLACER LA FONCTION _buildErrorIcon EXISTANTE ===
  Widget _buildErrorIcon(String categorieName) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: MyAppColor.amberPrimary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _getIconForProduit(categorieName),
            size: 50,
            color: MyAppColor.amberPrimary.withOpacity(0.7),
          ),
          SizedBox(height: 8),
          Text(
            'Image non\ndisponible',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: MyAppColor.amberPrimary.withOpacity(0.7),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

// === AJOUTER CETTE FONCTION SI ELLE N'EXISTE PAS ===
  IconData _getIconForProduit(String categorieName) {
    switch (categorieName.toLowerCase()) {
      case 'alimentation':
      case 'nourriture':
      case 'alimentaire':
        return Iconsax.cake;
      case 'boisson':
      case 'boissons':
        return Iconsax.cup;
      case 'électronique':
      case 'electronique':
      case 'high-tech':
        return Iconsax.mobile;
      case 'vêtement':
      case 'vetement':
      case 'textile':
      case 'mode':
        return Iconsax.bag_2;
      case 'cosmétique':
      case 'cosmetique':
      case 'beauté':
      case 'beaute':
        return Iconsax.heart;
      case 'sport':
      case 'fitness':
        return Iconsax.activity;
      case 'maison':
      case 'décoration':
      case 'decoration':
        return Iconsax.home;
      case 'livre':
      case 'livres':
      case 'lecture':
        return Iconsax.book;
      case 'jouet':
      case 'jouets':
      case 'jeux':
        return Iconsax.game;
      case 'santé':
      case 'sante':
      case 'médical':
      case 'medical':
        return Iconsax.health;
      default:
        return Iconsax.box;
    }
  }

  Widget _buildProduitCard(Map<String, dynamic> product) {
    final name = product['name']?.toString() ?? 'Nom inconnu';
    final categorieName =
        product['categorieName']?.toString() ?? 'Catégorie inconnue';
    final price = double.tryParse(product['price']?.toString() ?? '0') ?? 0.0;
    final stock = int.tryParse(product['stock']?.toString() ?? '0') ?? 0;
    final photoUrl = _getProductImage(product);
    final isSolde = product['isSolde']?.toString() == 'oui';
    final newPrice = double.tryParse(product['newPrice']?.toString() ?? '0');

    return Container(
      decoration: BoxDecoration(
        color: MyAppColor.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Image du produit
          Expanded(
            flex: 2,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: MyAppColor.amberPrimary.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: photoUrl != null && photoUrl.isNotEmpty
                  ? ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                      child: _buildProductImage(photoUrl, categorieName),
                    )
                  : _buildErrorIcon(categorieName),
            ),
          ),

          // Informations du produit
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: AdminStyles.cardTitleStyle.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 2),
                  Text(
                    categorieName,
                    style: AdminStyles.bodySecondaryStyle.copyWith(
                      fontSize: 11,
                    ),
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (isSolde && newPrice != null) ...[
                            Text(
                              '${price.toStringAsFixed(0)} F CFA',
                              style: AdminStyles.priceStyle.copyWith(
                                fontSize: 12,
                                decoration: TextDecoration.lineThrough,
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              '${newPrice.toStringAsFixed(0)} F CFA',
                              style: AdminStyles.priceStyle.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: MyAppColor.errorColor,
                              ),
                            ),
                          ] else
                            Text(
                              '${price.toStringAsFixed(0)} F CFA',
                              style: AdminStyles.priceStyle.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -1,
                              ),
                            ),
                        ],
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: stock > 0
                              ? MyAppColor.successColor.withOpacity(0.1)
                              : MyAppColor.errorColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Stock: $stock',
                          style: AdminStyles.bodyStyle.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: stock > 0
                                ? MyAppColor.successColor
                                : MyAppColor.errorColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                            width: MediaQuery.of(context).size.width * 0.25,
                            decoration: BoxDecoration(
                              color: MyAppColor.amberPrimary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: IconButton(
                              onPressed: () {
                                _showProduitDetails(product);
                              },
                              icon: Icon(
                                Iconsax.eye,
                                color: MyAppColor.amberPrimary,
                                size: 18,
                              ),
                            )),
                        Container(
                          width: MediaQuery.of(context).size.width * 0.25,
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 98, 142, 236)
                                .withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: IconButton(
                            onPressed: () {
                              _showEditProduitDialog(product);
                            },
                            icon: Icon(
                              Iconsax.edit,
                              color: MyAppColor.infoColor,
                              size: 18,
                            ),
                          ),
                        ),
                        Container(
                          width: MediaQuery.of(context).size.width * 0.25,
                          decoration: BoxDecoration(
                            color: MyAppColor.errorColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: IconButton(
                            onPressed: () {
                              _showDeleteProduitDialog(product);
                            },
                            icon: Icon(
                              Iconsax.trash,
                              color: MyAppColor.errorColor,
                              size: 18,
                            ),
                          ),
                        ),
                      ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditProduitDialog(Map<String, dynamic> product) {
    // Implémentation similaire à _showAddProduitDialog mais avec les données pré-remplies
    // et appel à _productService.updateProduct
  }

  void _showProduitDetails(Map<String, dynamic> product) {
    final name = product['name']?.toString() ?? 'Nom inconnu';
    final description =
        product['description']?.toString() ?? 'Aucune description';
    final categorieName =
        product['categorieName']?.toString() ?? 'Catégorie inconnue';
    final rayonName = product['rayonName']?.toString() ?? 'Rayon inconnu';
    final price = double.tryParse(product['price']?.toString() ?? '0') ?? 0.0;
    final stock = int.tryParse(product['stock']?.toString() ?? '0') ?? 0;
    final securite = int.tryParse(product['securite']?.toString() ?? '0') ?? 0;
    final photoUrl = _getProductImage(product);
    final isSolde = product['isSolde']?.toString() == 'oui';
    final newPrice = double.tryParse(product['newPrice']?.toString() ?? '0');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Détails du Produit',
          style: AdminStyles.headingStyle,
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (photoUrl != null && photoUrl.isNotEmpty)
                Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: _buildProductImage(photoUrl, categorieName),
                  ),
                ),
              SizedBox(height: 16),
              _buildDetailRow('Nom', name),
              _buildDetailRow('Description', description),
              _buildDetailRow('Catégorie', categorieName),
              _buildDetailRow('Rayon', rayonName),
              _buildDetailRow('Prix', '${price.toStringAsFixed(0)} F CFA'),
              if (isSolde && newPrice != null)
                _buildDetailRow('Prix promotionnel',
                    '${newPrice.toStringAsFixed(0)} F CFA'),
              _buildDetailRow('Stock', stock.toString()),
              _buildDetailRow('Stock de sécurité', securite.toString()),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Fermer', style: AdminStyles.buttonStyle),
          ),
        ],
      ),
    );
  }

  void _showDeleteProduitDialog(Map<String, dynamic> product) {
    final name = product['name']?.toString() ?? 'Nom inconnu';
    final productId = product['id']?.toString() ?? '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Supprimer le produit',
          style: AdminStyles.headingStyle,
        ),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer le produit "$name" ?',
          style: AdminStyles.bodyStyle,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler', style: AdminStyles.buttonStyle),
          ),
          TextButton(
            onPressed: () async {
              try {
                await _productService.deleteProduct(productId);
                Navigator.pop(context);
                _loadProducts();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Produit supprimé avec succès'),
                    backgroundColor: MyAppColor.successColor,
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Erreur: $e'),
                    backgroundColor: MyAppColor.errorColor,
                  ),
                );
              }
            },
            child: Text(
              'Supprimer',
              style: AdminStyles.buttonStyle.copyWith(
                color: MyAppColor.errorColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: AdminStyles.cardTitleStyle.copyWith(
                fontWeight: FontWeight.w600,
                color: MyAppColor.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AdminStyles.bodyStyle,
            ),
          ),
        ],
      ),
    );
  }
}

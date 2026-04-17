import 'package:flutter/material.dart';
import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../Utils/colors.dart';
import '../Utils/admin_styles.dart';

import '../config/size_config.dart';
import 'package:mycourse_app/services/product_service.dart';
import 'package:mycourse_app/services/rayon_service.dart';
import 'package:mycourse_app/services/categorie_service.dart';

class AjouterProduitPage extends StatefulWidget {
  const AjouterProduitPage({super.key});

  @override
  State<AjouterProduitPage> createState() => _AjouterProduitPageState();
}

class _AjouterProduitPageState extends State<AjouterProduitPage> {
  final _formKey = GlobalKey<FormState>();
  final ProductService _productService = ProductService();
  final RayonService _rayonService = RayonService();
  final CategorieService _categoryService = CategorieService();

  // Contrôleurs des champs
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();
  final TextEditingController _securiteController = TextEditingController();
  final TextEditingController _newPriceController = TextEditingController();

  // Variables d'état
  String? selectedRayon;
  String? selectedCategorie;
  bool isSolde = false;
  File? selectedImage;
  bool _isLoading = false;
  bool _isLoadingData = true;

  List<Map<String, dynamic>> _rayons = [];
  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _filteredCategories = [];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _securiteController.dispose();
    _newPriceController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    print('🚀 Début de la soumission du formulaire');

    // Valider le formulaire
    if (!_formKey.currentState!.validate()) {
      print('❌ Validation du formulaire échouée');
      return;
    }

    // Vérifier les sélections obligatoires
    if (selectedRayon == null || selectedRayon == 'Sélectionner un rayon') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un rayon'),
          backgroundColor: MyAppColor.errorColor,
        ),
      );
      return;
    }

    if (selectedCategorie == null ||
        selectedCategorie == 'Sélectionner une catégorie') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner une catégorie'),
          backgroundColor: MyAppColor.errorColor,
        ),
      );
      return;
    }

    // Vérifier l'image
    if (selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner une image pour le produit'),
          backgroundColor: MyAppColor.errorColor,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      print('📝 Préparation des données du produit');

      // Trouver les IDs du rayon et de la catégorie
      final selectedRayonData = _rayons.firstWhere(
        (r) => r['name']?.toString() == selectedRayon,
        orElse: () => {},
      );
      final rayonId = selectedRayonData['id']?.toString();

      final selectedCategorieData = _filteredCategories.firstWhere(
        (c) => c['name']?.toString() == selectedCategorie,
        orElse: () => {},
      );
      final categorieId = selectedCategorieData['id']?.toString();

      if (rayonId == null || categorieId == null) {
        throw Exception(
            'Impossible de récupérer les IDs du rayon ou de la catégorie');
      }

      print('🆔 IDs récupérés:');
      print('   - Rayon ID: $rayonId');
      print('   - Catégorie ID: $categorieId');

      // Préparer les données du produit
      final productData = {
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'price': double.parse(_priceController.text),
        'stock': int.parse(_stockController.text),
        'securite': int.parse(_securiteController.text),
        'rayonId': rayonId,
        'categorieId': categorieId,
        'isSolde': isSolde,
        'newPrice': isSolde && _newPriceController.text.isNotEmpty
            ? double.parse(_newPriceController.text)
            : null,
      };

      print('📦 Données du produit préparées:');
      print('   - Nom: ${productData['name']}');
      print('   - Prix: ${productData['price']}');
      print('   - Stock: ${productData['stock']}');
      print('   - En solde: ${productData['isSolde']}');

      // Ajouter le produit via le service
      print('📡 Envoi de la requête d\'ajout du produit...');
      final result = await _productService.addProduct(
        name: productData['name'] as String,
        description: productData['description'] as String,
        price: productData['price'] as double,
        stock: productData['stock'] as int,
        securite: productData['securite'] as int,
        rayonId: rayonId,
        categorieId: categorieId,
        isSolde: productData['isSolde'] as bool,
        newPrice: productData['newPrice'] as double?,
        imageFile: selectedImage!,
      );

      print('✅ Produit ajouté avec succès');
      print('📊 Résultat: $result');

      // Afficher un message de succès
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('Produit "${productData['name']}" ajouté avec succès !'),
          backgroundColor: MyAppColor.successColor,
          duration: const Duration(seconds: 3),
        ),
      );

      // Retourner à la page précédente avec un indicateur de succès
      Navigator.pop(context, true);
    } catch (e) {
      print('❌ Erreur lors de l\'ajout du produit: $e');

      setState(() {
        _isLoading = false;
      });

      // Afficher l'erreur à l'utilisateur
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de l\'ajout du produit: $e'),
          backgroundColor: MyAppColor.errorColor,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  Future<void> _loadInitialData() async {
    try {
      setState(() {
        _isLoadingData = true;
      });

      // Charger les rayons et catégories en parallèle
      final futures = await Future.wait([
        _rayonService.getRayons(),
        _categoryService.getCategories(),
      ]);

      setState(() {
        _rayons = (futures[0] as List<Map<String, dynamic>>?)!;
        _categories = (futures[1] as List<Map<String, dynamic>>?)!;
        _isLoadingData = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingData = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors du chargement des données: $e'),
          backgroundColor: MyAppColor.errorColor,
        ),
      );
    }
  }

  void _onRayonChanged(String? rayonName) {
    setState(() {
      selectedRayon = rayonName;
      selectedCategorie = null; // Réinitialiser la catégorie

      if (rayonName != null && rayonName != 'Sélectionner un rayon') {
        // Trouver l'ID du rayon sélectionné
        final selectedRayonData = _rayons.firstWhere(
          (r) => r['name']?.toString() == rayonName,
          orElse: () => {},
        );
        final rayonId = selectedRayonData['id']?.toString();

        if (rayonId != null) {
          // Filtrer les catégories par rayon
          _filteredCategories = _categories
              .where((c) => c['rayon_id']?.toString() == rayonId)
              .toList();
        }
      } else {
        _filteredCategories = [];
      }
    });
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      print('📸 Image sélectionnée depuis la galerie:');
      print('   - Chemin: ${image.path}');
      print('   - Nom: ${image.name}');
      print('   - Taille: ${await image.length()} bytes');

      setState(() {
        selectedImage = File(image.path);
      });

      print('✅ Image assignée à selectedImage');
    } else {
      print('❌ Aucune image sélectionnée depuis la galerie');
    }
  }

  Future<void> _takePhoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);

    if (image != null) {
      print('📸 Photo prise avec l\'appareil photo:');
      print('   - Chemin: ${image.path}');
      print('   - Nom: ${image.name}');
      print('   - Taille: ${await image.length()} bytes');

      setState(() {
        selectedImage = File(image.path);
      });

      print('✅ Photo assignée à selectedImage');
    } else {
      print('❌ Aucune photo prise');
    }
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    return Scaffold(
      backgroundColor: MyAppColor.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Nouveau Produit',
          style: AdminStyles.navTitleStyle.copyWith(
            fontSize: 18,
          ),
        ),
        backgroundColor: MyAppColor.cardColor,
        foregroundColor: MyAppColor.textPrimary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoadingData
          ? const Center(
              child: CircularProgressIndicator(
                color: MyAppColor.amberPrimary,
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Nouveau produit",
                          style: AdminStyles.navTitleStyle.copyWith(
                            fontSize: 20,
                            letterSpacing: -1,
                          ),
                        ),
                        Text(
                          "Remplissez les informations du produit",
                          style: AdminStyles.bodySecondaryStyle.copyWith(
                            fontSize: 12,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: SizeConfig.blockSizeVertical * 4),

                    // Formulaire
                    Container(
                      padding: const EdgeInsets.all(24),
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
                          SizedBox(height: 24),

                          // Image du produit
                          _buildImageSection(),
                          SizedBox(height: 16),

                          // Informations de base
                          _buildBasicInfoSection(),
                          SizedBox(height: 16),

                          // Catégorisation
                          _buildCategorizationSection(),
                          SizedBox(height: 16),

                          // Prix et stock
                          _buildPricingSection(),
                          SizedBox(height: 30),

                          // Boutons d'action
                          _buildActionButtons(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildImageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Image du produit",
          style: AdminStyles.subheadingStyle.copyWith(
            fontSize: 14,
          ),
        ),
        SizedBox(height: 12),
        if (selectedImage != null)
          Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border:
                  Border.all(color: MyAppColor.amberPrimary.withOpacity(0.3)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                selectedImage!,
                fit: BoxFit.cover,
              ),
            ),
          )
        else
          Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              color: MyAppColor.amberPrimary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: MyAppColor.amberPrimary.withOpacity(0.3),
                style: BorderStyle.solid,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Iconsax.image,
                  size: 48,
                  color: MyAppColor.amberPrimary,
                ),
                SizedBox(height: 12),
                Text(
                  'Aucune image sélectionnée',
                  style: AdminStyles.bodySecondaryStyle,
                ),
              ],
            ),
          ),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Iconsax.gallery),
                label: const Text('Galerie'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: MyAppColor.infoColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _takePhoto,
                icon: const Icon(Iconsax.camera),
                label: const Text('Photo'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: MyAppColor.amberPrimary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBasicInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Informations de base",
          style: AdminStyles.subheadingStyle.copyWith(
            fontSize: 14,
          ),
        ),
        SizedBox(height: 16),

        // Nom du produit
        TextFormField(
          style: AdminStyles.bodyStyle.copyWith(
            letterSpacing: -0.5,
            fontSize: 14,
          ),
          controller: _nameController,
          decoration: InputDecoration(
            labelText: 'Nom du produit',
            labelStyle: TextStyle(
                letterSpacing: -0.5, fontSize: 14, color: Colors.grey.shade700),
            hintText: 'Ex: Chemise en coton',
            filled: true,
            fillColor: MyAppColor.backgroundColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
            prefixIcon: const Icon(Iconsax.box),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Le nom du produit est requis';
            }
            return null;
          },
        ),
        SizedBox(height: 16),

        // Description
        TextFormField(
          style: AdminStyles.bodyStyle.copyWith(
            letterSpacing: -0.5,
            fontSize: 14,
          ),
          controller: _descriptionController,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: 'Description',
            labelStyle: TextStyle(
                letterSpacing: -0.5, fontSize: 14, color: Colors.grey.shade700),
            hintText: 'Description détaillée du produit...',
            filled: true,
            fillColor: MyAppColor.backgroundColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            prefixIcon: const Icon(Iconsax.document_text),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'La description est requise';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildCategorizationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Catégorisation",
          style: AdminStyles.subheadingStyle.copyWith(
            fontSize: 14,
          ),
        ),
        SizedBox(height: 16),

        // Rayon
        CustomDropdown<String>(
          initialItem: selectedRayon ?? 'Sélectionner un rayon',
          items: [
            'Sélectionner un rayon',
            ..._rayons
                .map((r) => r['name']?.toString() ?? '')
                .where((r) => r.isNotEmpty)
          ],
          onChanged: _onRayonChanged,
          decoration: CustomDropdownDecoration(
            headerStyle: AdminStyles.bodyStyle.copyWith(
              letterSpacing: -0.5,
              fontSize: 14,
            ),
            listItemStyle: AdminStyles.bodyStyle.copyWith(
              letterSpacing: -0.5,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            closedBorderRadius: BorderRadius.circular(12),
            expandedBorderRadius: BorderRadius.circular(12),
            closedFillColor: MyAppColor.backgroundColor,
            expandedFillColor: Colors.white,
            closedBorder: Border.all(color: Colors.grey.shade300),
            expandedBorder: Border.all(color: Colors.amber),
          ),
        ),
        SizedBox(height: 16),

        // Catégorie
        CustomDropdown<String>(
          initialItem: selectedCategorie ?? 'Sélectionner une catégorie',
          items: [
            'Sélectionner une catégorie',
            ..._filteredCategories
                .map((c) => c['name']?.toString() ?? '')
                .where((c) => c.isNotEmpty)
          ],
          onChanged: (value) {
            setState(() {
              selectedCategorie = value;
            });
          },
          decoration: CustomDropdownDecoration(
            headerStyle: AdminStyles.bodyStyle.copyWith(
              letterSpacing: -0.5,
              fontSize: 14,
            ),
            listItemStyle: AdminStyles.bodyStyle.copyWith(
              letterSpacing: -0.5,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            closedBorderRadius: BorderRadius.circular(12),
            expandedBorderRadius: BorderRadius.circular(12),
            closedFillColor: MyAppColor.backgroundColor,
            expandedFillColor: Colors.white,
            closedBorder: Border.all(color: Colors.grey.shade300),
            expandedBorder: Border.all(color: Colors.amber),
          ),
        ),
      ],
    );
  }

  Widget _buildPricingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Prix et stock",
          style: AdminStyles.subheadingStyle.copyWith(
            fontSize: 14,
          ),
        ),
        SizedBox(height: 16),

        // Prix
        TextFormField(
          style: AdminStyles.bodyStyle.copyWith(
            letterSpacing: -0.5,
            fontSize: 14,
          ),
          controller: _priceController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Prix (F CFA)',
            hintText: 'Ex: 15000',
            filled: true,
            fillColor: MyAppColor.backgroundColor,
            labelStyle: TextStyle(
                letterSpacing: -0.5, fontSize: 14, color: Colors.grey.shade700),
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            prefixIcon: const Icon(Iconsax.money),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Le prix est requis';
            }
            if (double.tryParse(value) == null) {
              return 'Veuillez entrer un prix valide';
            }
            return null;
          },
        ),
        SizedBox(height: 16),

        // Stock et sécurité
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _stockController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Stock',
                  hintText: 'Ex: 50',
                  filled: true,
                  fillColor: MyAppColor.backgroundColor,
                  labelStyle: TextStyle(
                      letterSpacing: -0.5,
                      fontSize: 12,
                      color: Colors.grey.shade700),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  prefixIcon: const Icon(Iconsax.box_1),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Le stock est requis';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Veuillez entrer un nombre valide';
                  }
                  return null;
                },
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: _securiteController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Stock de sécurité',
                  hintText: 'Ex: 5',
                  filled: true,
                  fillColor: MyAppColor.backgroundColor,
                  labelStyle: TextStyle(
                      letterSpacing: -0.5,
                      fontSize: 12,
                      color: Colors.grey.shade700),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  prefixIcon: const Icon(Iconsax.shield_tick),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Le stock de sécurité est requis';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Veuillez entrer un nombre valide';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
        SizedBox(height: 5),

        // Solde
        CheckboxListTile(
          title: Text(
            'Produit en solde',
            style: AdminStyles.bodyStyle.copyWith(
              letterSpacing: -0.5,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          value: isSolde,
          onChanged: (value) {
            setState(() {
              isSolde = value ?? false;
            });
          },
          controlAffinity: ListTileControlAffinity.leading,
          activeColor: MyAppColor.amberPrimary,
        ),

        if (isSolde) ...[
          SizedBox(height: 5),
          TextFormField(
            controller: _newPriceController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Nouveau prix (F CFA)',
              hintText: 'Ex: 12000',
              filled: true,
              fillColor: MyAppColor.backgroundColor,
              labelStyle: TextStyle(
                  letterSpacing: -0.5,
                  fontSize: 12,
                  color: Colors.grey.shade700),
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Iconsax.money_send),
            ),
            validator: (value) {
              if (isSolde && (value == null || value.trim().isEmpty)) {
                return 'Le nouveau prix est requis pour un produit en solde';
              }
              if (value != null &&
                  value.trim().isNotEmpty &&
                  double.tryParse(value) == null) {
                return 'Veuillez entrer un prix valide';
              }
              return null;
            },
          ),
        ],
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: _isLoading ? null : () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: MyAppColor.backgroundColor,
              foregroundColor: MyAppColor.textPrimary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Annuler',
              style: AdminStyles.buttonStyle.copyWith(
                color: MyAppColor.textPrimary,
              ),
            ),
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _isLoading ? null : _submitForm,
            style: ElevatedButton.styleFrom(
              backgroundColor: MyAppColor.amberPrimary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    'Ajouter',
                    style: AdminStyles.buttonStyle,
                  ),
          ),
        ),
      ],
    );
  }
}

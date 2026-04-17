import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:mycourses_admin_shop/models/categorie.dart';
import 'package:mycourses_admin_shop/models/produit.dart';
import 'package:mycourses_admin_shop/models/rayon.dart';
import 'package:mycourses_admin_shop/services/categorie_service.dart';
import 'package:mycourses_admin_shop/services/product_service.dart';
import 'package:mycourses_admin_shop/services/rayon_service.dart';
import 'package:mycourses_admin_shop/services/shared_pref_helper.dart';
import 'package:mycourses_admin_shop/utils/constants.dart';

class ModifierProduitPage extends StatefulWidget {
  final Produit produit;

  const ModifierProduitPage({super.key, required this.produit});

  @override
  State<ModifierProduitPage> createState() => _ModifierProduitPageState();
}

class _ModifierProduitPageState extends State<ModifierProduitPage> {
  /* ---------------- Services ---------------- */
  final _productService = ProductService();
  final _rayonService = RayonService();
  final _categorieService = CategorieService();

  /* ---------------- UI ---------------- */
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  final _securiteCtrl = TextEditingController();
  final _newPriceCtrl = TextEditingController();

  /* ---------------- Data ---------------- */
  List<Rayon> _rayons = [];
  List<Categorie> _filteredCats = [];

  String? _selectedRayon;
  String? _selectedCategorie;
  bool _isSolde = false;
  File? _newImage;
  bool _isLoading = false;
  bool _isLoadingData = true;
  bool _isDeleting = false;

  /* ========================================================== */
  /*                         INIT                               */
  /* ========================================================== */
  @override
  void initState() {
    super.initState();
    _initializeFields();
    _loadData();
  }

  void _initializeFields() {
    // Pré-remplir les champs avec les données du produit
    _nameCtrl.text = widget.produit.name;
    _descCtrl.text = widget.produit.description ?? '';
    _priceCtrl.text = widget.produit.price.toString();
    _stockCtrl.text = widget.produit.stock.toString();
    _securiteCtrl.text = widget.produit.securite.toString();
    _isSolde = widget.produit.isSolde;
    if (widget.produit.newPrice != null) {
      _newPriceCtrl.text = widget.produit.newPrice.toString();
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    _securiteCtrl.dispose();
    _newPriceCtrl.dispose();
    super.dispose();
  }

  /* ========================================================== */
  /*                        LOADERS                             */
  /* ========================================================== */
  Future<void> _loadData() async {
    setState(() => _isLoadingData = true);
    try {
      final secteurId = await Prefs.getSecteurId();
      if (secteurId != null) {
        _rayons = await _rayonService.fetchBySecteur(secteurId);
      }

      // Trouver et sélectionner le rayon et la catégorie actuels
      final currentRayon = _rayons.firstWhere(
        (r) => r.id == widget.produit.rayonId,
        orElse: () => _rayons.isNotEmpty
            ? _rayons.first
            : Rayon(id: 0, name: '', secteurId: 0, secteurName: ''),
      );

      if (currentRayon.id != 0) {
        _selectedRayon = currentRayon.name;
        // Charger les catégories pour ce rayon
        final rayonCategories = await _categorieService.fetchCategories(
          currentRayon.id,
        );
        _filteredCats = rayonCategories;

        final currentCategorie = rayonCategories.firstWhere(
          (c) => c.id == widget.produit.categorieId,
          orElse: () => rayonCategories.isNotEmpty
              ? rayonCategories.first
              : Categorie(
                  id: 0,
                  name: '',
                  rayonId: 0,
                  rayonName: '',
                  secteurName: '',
                ),
        );

        if (currentCategorie.id != 0) {
          _selectedCategorie = currentCategorie.name;
        }
      }

      print(
        '✅ Données chargées - Rayon: $_selectedRayon, Catégorie: $_selectedCategorie',
      );
    } catch (e) {
      _showSnack('Erreur chargement : $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoadingData = false);
    }
  }

  Future<void> _onRayonChanged(String? rayonNom) async {
    setState(() {
      _selectedRayon = rayonNom;
      _selectedCategorie = null;
      _filteredCats = [];
    });

    if (_selectedRayon == null) return;

    final rayonId = _rayons.firstWhere((r) => r.name == _selectedRayon).id;
    try {
      final list = await _categorieService.fetchCategories(rayonId);
      if (mounted) {
        setState(() {
          _filteredCats = list;
        });
      }
    } catch (e) {
      _showSnack('Catégories non chargées : $e', isError: true);
    }
  }

  void _showSnack(String msg, {bool isError = false}) =>
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: isError ? Colors.red : Colors.green,
        ),
      );

  /* ========================================================== */
  /*                     IMAGE PICKER                           */
  /* ========================================================== */
  Future<void> _pickImage(ImageSource src) async {
    final picked = await ImagePicker().pickImage(source: src);
    if (picked != null) setState(() => _newImage = File(picked.path));
  }

  /* ========================================================== */
  /*                      SUBMIT                                */
  /* ========================================================== */
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedRayon == null || _selectedCategorie == null) {
      _showSnack('Rayon et catégorie obligatoires', isError: true);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final rayonId = _rayons
          .firstWhere((r) => r.name == _selectedRayon)
          .id
          .toString();
      final categorieId = _filteredCats
          .firstWhere((c) => c.name == _selectedCategorie)
          .id
          .toString();

      final success = await _productService.updateProduct(
        productId: widget.produit.id.toString(),
        name: _nameCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        price: double.parse(_priceCtrl.text),
        stock: int.parse(_stockCtrl.text),
        securite: int.parse(_securiteCtrl.text),
        rayon: rayonId,
        categorieId: categorieId,
        isSolde: _isSolde,
        newPrice: _isSolde && _newPriceCtrl.text.isNotEmpty
            ? double.parse(_newPriceCtrl.text)
            : null,
        imageFile: _newImage,
      );

      if (success && mounted) {
        _showSnack('Produit modifié ✅');
        Navigator.pop(context, true);
      } else {
        throw Exception('Échec serveur');
      }
    } catch (e) {
      _showSnack('Erreur : $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /* ========================================================== */
  /*                      DELETE                                */
  /* ========================================================== */
  Future<void> _showDeleteDialog() async {
    final confirmed = await showDialog<bool>(
      barrierColor: Colors.black.withOpacity(0.5),

      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Icon(Iconsax.warning_2, color: Colors.red, size: 24),
              ),
            ),
            SizedBox(width: 12),
            Text(
              'Supprimer le produit',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Êtes-vous sûr de vouloir supprimer ce produit ?',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.5,
              ),
            ),
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.produit.name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.red.shade700,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Stock: ${widget.produit.stock} • Prix: ${widget.produit.price.toStringAsFixed(0)} F CFA',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.red.shade600,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
            Text(
              '⚠️ Cette action est irréversible',
              style: TextStyle(
                color: Colors.red.shade700,
                fontWeight: FontWeight.w500,
                fontSize: 12,
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Annuler',
              style: TextStyle(
                fontSize: 14,
                color: Colors.black,
                fontWeight: FontWeight.w400,
                letterSpacing: -0.5,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Supprimer',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                letterSpacing: -0.5,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      _deleteProduct();
    }
  }

  Future<void> _deleteProduct() async {
    setState(() => _isDeleting = true);
    try {
      final success = await _productService.deleteProduct(
        widget.produit.id.toString(),
      );

      if (success && mounted) {
        _showSnack('Produit supprimé ✅');
        Navigator.pop(context, true);
      } else {
        throw Exception('Échec de la suppression');
      }
    } catch (e) {
      _showSnack('Erreur suppression : $e', isError: true);
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Modifier le produit',
          style: TextStyle(fontSize: 16, letterSpacing: -0.5),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            onPressed: _isDeleting ? null : _showDeleteDialog,
            icon: _isDeleting
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.red,
                    ),
                  )
                : Icon(Iconsax.trash, color: Colors.red),
            tooltip: 'Supprimer le produit',
          ),
        ],
      ),
      body: _isLoadingData
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: Colors.amber.shade900,
                    strokeWidth: 3,
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Chargement des données...',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Récupération des informations du produit',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Formulaire
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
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
                          _imageSection(),
                          const SizedBox(height: 20),
                          _basicSection(),
                          const SizedBox(height: 20),
                          _categorizationSection(),
                          const SizedBox(height: 20),
                          _pricingSection(),
                          const SizedBox(height: 30),
                          _actionButtons(),
                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _imageSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Text('Image du produit', style: TextStyle(fontSize: 14)),
          Spacer(),
          if (_newImage == null && _hasExistingImage())
            Text(
              'Image actuelle',
              style: TextStyle(
                fontSize: 12,
                color: Colors.green.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Container(
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          color: Colors.amberAccent.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.amberAccent.withOpacity(0.5)),
        ),
        child: _buildImageWidget(),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _pickImage(ImageSource.gallery),
              icon: const Icon(Iconsax.gallery),
              label: Text(_newImage != null ? 'Changer' : 'Galerie'),
              style: _buttonStyle(Colors.amber.shade900),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _pickImage(ImageSource.camera),
              icon: const Icon(Iconsax.camera),
              label: const Text('Photo'),
              style: _buttonStyle(Colors.blue),
            ),
          ),
        ],
      ),
    ],
  );

  // Méthode helper pour vérifier si une image existe
  bool _hasExistingImage() {
    return (widget.produit.photoUrl != null &&
            widget.produit.photoUrl!.isNotEmpty) ||
        (widget.produit.imgPath != null && widget.produit.imgPath!.isNotEmpty);
  }

  // Méthode helper pour obtenir le chemin d'image prioritaire
  String? _getImagePath() {
    // Priorité : imgPath d'abord, puis photoUrl
    if (widget.produit.imgPath != null && widget.produit.imgPath!.isNotEmpty) {
      return widget.produit.imgPath;
    }
    if (widget.produit.photoUrl != null &&
        widget.produit.photoUrl!.isNotEmpty) {
      return widget.produit.photoUrl;
    }
    return null;
  }

  // Méthode pour construire le widget image
  Widget _buildImageWidget() {
    // Si une nouvelle image est sélectionnée
    if (_newImage != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(_newImage!, fit: BoxFit.cover),
      );
    }

    // Récupérer le chemin d'image existant
    String? imagePath = _getImagePath();

    if (imagePath != null) {
      return _buildNetworkImage(imagePath);
    }

    // Aucune image disponible
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Iconsax.image, size: 48, color: Colors.amber.shade900),
        const SizedBox(height: 8),
        Text('Aucune image', style: TextStyle(color: Colors.amber.shade900)),
      ],
    );
  }

  // Méthode pour construire l'image réseau avec gestion d'erreur
  Widget _buildNetworkImage(String imagePath) {
    try {
      // Nettoyer le chemin d'image
      String cleanPath = imagePath.replaceAll('uploads/images/', '');
      String imageUrl = Uri.encodeFull('${Constants.uri}/images/$cleanPath');

      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                    : null,
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            print('Erreur de chargement image: $error'); // Debug
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 48, color: Colors.red.shade400),
                const SizedBox(height: 8),
                Text(
                  'Erreur de chargement',
                  style: TextStyle(color: Colors.red.shade400, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  'Chemin: $cleanPath',
                  style: TextStyle(color: Colors.grey, fontSize: 10),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            );
          },
        ),
      );
    } catch (e) {
      print('Exception lors de la construction de l\'image: $e'); // Debug
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error, size: 48, color: Colors.red),
          const SizedBox(height: 8),
          Text('Erreur technique', style: TextStyle(color: Colors.red)),
        ],
      );
    }
  }

  Widget _basicSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Informations de base',
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      Divider(),
      const SizedBox(height: 16),
      TextFormField(
        style: TextStyle(fontSize: 14, letterSpacing: -0.2),
        controller: _nameCtrl,
        decoration: _inputDec('Nom du produit', Iconsax.box),
        validator: (v) => v!.trim().isEmpty ? 'Requis' : null,
      ),
      const SizedBox(height: 16),
      TextFormField(
        style: TextStyle(fontSize: 14, letterSpacing: -0.2),
        controller: _descCtrl,
        maxLines: 3,
        decoration: _inputDec('Description', Iconsax.document_text),
        validator: (v) => v!.trim().isEmpty ? 'Requis' : null,
      ),
    ],
  );

  Widget _categorizationSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Catégorisation',
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      Divider(),
      const SizedBox(height: 16),
      _rayonDropdown(),
      const SizedBox(height: 16),
      _categorieDropdown(),
    ],
  );

  Widget _pricingSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Prix et stock',
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      Divider(),
      const SizedBox(height: 16),
      TextFormField(
        style: TextStyle(fontSize: 14, letterSpacing: -0.2),
        controller: _priceCtrl,
        keyboardType: TextInputType.number,
        decoration: _inputDec('Prix (F CFA)', Iconsax.money),
        validator: (v) => double.tryParse(v!) == null ? 'Prix invalide' : null,
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: TextFormField(
              style: TextStyle(fontSize: 14, letterSpacing: -0.2),
              controller: _stockCtrl,
              keyboardType: TextInputType.number,
              decoration: _inputDec('Stock', Iconsax.box_1),
              validator: (v) =>
                  int.tryParse(v!) == null ? 'Entier requis' : null,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: TextFormField(
              style: TextStyle(fontSize: 14, letterSpacing: -0.2),
              controller: _securiteCtrl,
              keyboardType: TextInputType.number,
              decoration: _inputDec('Stock sécurité', Iconsax.shield_tick),
              validator: (v) =>
                  int.tryParse(v!) == null ? 'Entier requis' : null,
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      CheckboxListTile(
        title: const Text('Produit en solde', style: TextStyle(fontSize: 14)),
        value: _isSolde,
        onChanged: (v) => setState(() => _isSolde = v ?? false),
        activeColor: Colors.amber,
      ),
      if (_isSolde) ...[
        const SizedBox(height: 8),
        TextFormField(
          controller: _newPriceCtrl,
          keyboardType: TextInputType.number,
          decoration: _inputDec('Nouveau prix (F CFA)', Iconsax.money_send),
          validator: (v) =>
              _isSolde && (v == null || double.tryParse(v) == null)
              ? 'Prix solde invalide'
              : null,
        ),
      ],
    ],
  );

  Widget _actionButtons() => Row(
    children: [
      Expanded(
        child: ElevatedButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          style: _buttonStyle(Colors.grey[300]!),
          child: const Text('Annuler', style: TextStyle(color: Colors.black87)),
        ),
      ),
      const SizedBox(width: 16),
      Expanded(
        child: ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          style: _buttonStyle(Colors.amber.shade900),
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Modifier'),
        ),
      ),
    ],
  );

  /* ----------- Dropdowns avec gestion listes vides ----------- */
  Widget _rayonDropdown() {
    final hasData = _rayons.isNotEmpty;
    final items = hasData
        ? _rayons.map((r) => r.name).toList()
        : ['Aucun rayon'];
    final String initial = hasData && _selectedRayon != null
        ? _selectedRayon!
        : (hasData ? items.first : 'Aucun rayon');

    return CustomDropdown<String>(
      initialItem: initial,
      items: items,
      enabled: hasData,
      decoration: _dropdownDec(),
      onChanged: hasData ? _onRayonChanged : null,
    );
  }

  Widget _categorieDropdown() {
    final hasData = _filteredCats.isNotEmpty;
    final items = hasData
        ? _filteredCats.map((c) => c.name).toList()
        : ['Aucune catégorie'];
    final String initial = hasData && _selectedCategorie != null
        ? _selectedCategorie!
        : (hasData ? items.first : 'Aucune catégorie');

    return CustomDropdown<String>(
      initialItem: initial,
      items: items,
      enabled: hasData,
      decoration: _dropdownDec(),
      onChanged: hasData ? (v) => setState(() => _selectedCategorie = v) : null,
    );
  }

  /* ---------------- Décoration partagée ---------------- */
  CustomDropdownDecoration _dropdownDec() => CustomDropdownDecoration(
    headerStyle: const TextStyle(letterSpacing: -0.5, fontSize: 14),
    listItemStyle: const TextStyle(
      letterSpacing: -0.2,
      fontSize: 12,
      fontWeight: FontWeight.w600,
    ),
    closedBorderRadius: BorderRadius.circular(15),
    expandedBorderRadius: BorderRadius.circular(15),
    closedFillColor: Colors.white,
    expandedFillColor: Colors.white,
    expandedBorder: Border.all(color: Colors.grey.shade500),
  );

  InputDecoration _inputDec(String label, IconData icon) => InputDecoration(
    labelStyle: TextStyle(fontSize: 14),
    labelText: label,
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide.none,
    ),
    prefixIcon: Icon(icon, size: 20),
    contentPadding: const EdgeInsets.symmetric(vertical: 15),
  );

  ButtonStyle _buttonStyle(Color color) => ElevatedButton.styleFrom(
    backgroundColor: color,
    foregroundColor: Colors.white,
    padding: const EdgeInsets.symmetric(vertical: 16),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  );
}

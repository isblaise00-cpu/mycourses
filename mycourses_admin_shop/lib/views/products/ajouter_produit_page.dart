import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:mycourses_admin_shop/models/categorie.dart';
import 'package:mycourses_admin_shop/models/rayon.dart';
import 'package:mycourses_admin_shop/services/categorie_service.dart';
import 'package:mycourses_admin_shop/services/product_service.dart';
import 'package:mycourses_admin_shop/services/rayon_service.dart';
import 'package:mycourses_admin_shop/services/shared_pref_helper.dart';

class AjouterProduitPage extends StatefulWidget {
  const AjouterProduitPage({super.key});

  @override
  State<AjouterProduitPage> createState() => _AjouterProduitPageState();
}

class _AjouterProduitPageState extends State<AjouterProduitPage> {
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
  List<Categorie> _categories = [];
  List<Categorie> _filteredCats = [];

  String? _selectedRayon;
  String? _selectedCategorie;
  bool _isSolde = false;
  File? _image;
  bool _isLoading = false;
  bool _isLoadingData = true;

  /* ========================================================== */
  /*                         INIT                               */
  /* ========================================================== */
  @override
  void initState() {
    super.initState();
    _loadData();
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
      _categories = await _categorieService.fetchAll();
      // Alimente aussi la liste filtrée utilisée par le dropdown catégories
      _filteredCats = List.from(_categories);
      // Assainit les sélections si elles ne correspondent plus aux listes
      if (_selectedRayon != null &&
          !_rayons.any((r) => r.name == _selectedRayon)) {
        _selectedRayon = null;
      }
      if (_selectedCategorie != null &&
          !_categories.any((c) => c.name == _selectedCategorie)) {
        _selectedCategorie = null;
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur chargement : $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoadingData = false);
    }
  }

  Future<void> _onRayonChanged(String? rayonNom) async {
    setState(() {
      _selectedRayon = rayonNom;
      _selectedCategorie = null;
      _categories = [];
      _filteredCats = [];
    });

    if (_selectedRayon == null) return;

    final rayonId = _rayons.firstWhere((r) => r.name == _selectedRayon).id;
    try {
      final list = await _categorieService.fetchCategories(rayonId);
      if (mounted) {
        setState(() {
          _categories = list;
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
    if (picked != null) setState(() => _image = File(picked.path));
  }

  /* ========================================================== */
  /*                      SUBMIT                                */
  /* ========================================================== */
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez choisir une image'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (_selectedRayon == null || _selectedCategorie == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Rayon et catégorie obligatoires'),
          backgroundColor: Colors.red,
        ),
      );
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

      final success = await _productService.addProduct(
        name: _nameCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        price: double.parse(_priceCtrl.text),
        stock: int.parse(_stockCtrl.text),
        securite: int.parse(_securiteCtrl.text),
        rayonId: rayonId,
        categorieId: categorieId,
        isSolde: _isSolde,
        newPrice: _isSolde && _newPriceCtrl.text.isNotEmpty
            ? double.parse(_newPriceCtrl.text)
            : null,
        imageFile: _image!,
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Produit ajouté ✅'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      } else {
        throw Exception('');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Nouveau produit',
          style: TextStyle(fontSize: 16, letterSpacing: -0.5),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left),
          onPressed: () => Navigator.pop(context),
        ),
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
                    'Récupération des rayons et catégories',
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
      const Text('Image du produit', style: TextStyle(fontSize: 14)),
      const SizedBox(height: 12),
      Container(
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          color: Colors.amberAccent.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.amberAccent.withOpacity(0.5)),
        ),
        child: _image != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(_image!, fit: BoxFit.cover),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Iconsax.image, size: 48, color: Colors.amber.shade900),
                  const SizedBox(height: 8),
                  Text(
                    'Aucune image',
                    style: TextStyle(color: Colors.amber.shade900),
                  ),
                ],
              ),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _pickImage(ImageSource.gallery),
              icon: const Icon(Iconsax.gallery),
              label: const Text('Galerie'),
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
              : const Text('Ajouter'),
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
    final String initial = hasData
        ? (items.contains(_selectedRayon) ? _selectedRayon! : items.first)
        : 'Aucun rayon';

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
    final String initial = hasData
        ? (items.contains(_selectedCategorie)
              ? _selectedCategorie!
              : items.first)
        : 'Aucune catégorie';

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

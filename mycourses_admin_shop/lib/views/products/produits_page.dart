import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:mycourses_admin_shop/components/product_card.dart';
import 'package:mycourses_admin_shop/models/produit.dart';
import 'package:mycourses_admin_shop/models/rayon.dart';
import 'package:mycourses_admin_shop/models/categorie.dart';
import 'package:mycourses_admin_shop/services/categorie_service.dart';
import 'package:mycourses_admin_shop/services/product_service.dart';
import 'package:mycourses_admin_shop/services/rayon_service.dart';
import 'package:mycourses_admin_shop/services/shared_pref_helper.dart';
import 'package:mycourses_admin_shop/utils/price_formatter.dart';
import 'package:mycourses_admin_shop/views/products/ajouter_produit_page.dart';

class ProduitsPage extends StatefulWidget {
  const ProduitsPage({Key? key}) : super(key: key);

  @override
  State<ProduitsPage> createState() => _ProduitsPageState();
}

class _ProduitsPageState extends State<ProduitsPage> {
  /* --- Services --- */
  final _productService = ProductService();
  final _rayonService = RayonService();
  final _categorieService = CategorieService();

  /* --- Data --- */
  int? _secteurId;
  List<Produit> _products = [];
  List<Rayon> _rayons = [];
  List<Categorie> _categories = [];

  /* --- Filtres --- */
  String? _selectedRayon;
  String? _selectedCategorie;
  bool _onlyRupture = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  /* --- UI --- */
  bool _isLoading = true;

  /* ---------------------------------------------------------- */
  /* ----------------------  LOADERS  ------------------------- */
  /* ---------------------------------------------------------- */
  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      _secteurId = await Prefs.getSecteurId();

      final futures = <Future>[
        _productService.getProductsByStore(),
        if (_secteurId != null) _rayonService.fetchBySecteur(_secteurId!),
        _categorieService.fetchAll(), // charge toutes les catégories au départ
      ];
      final res = await Future.wait(futures);
      int idx = 0;
      _products = res[idx++] as List<Produit>;
      _rayons = _secteurId != null ? res[idx++] as List<Rayon> : [];
      _categories = res[idx++] as List<Categorie>;
      // Sanitize selected values if they are no longer present
      if (_selectedRayon != null &&
          !_rayons.any((r) => r.name == _selectedRayon)) {
        _selectedRayon = null;
      }
      if (_selectedCategorie != null &&
          !_categories.any((c) => c.name == _selectedCategorie)) {
        _selectedCategorie = null;
      }
      // Diagnostic: montrer combien de produits ont été chargés
      if (mounted) {
        _showSnack('Produits chargés: ${_products.length}');
        print(_products);
      }
    } catch (e) {
      _showSnack('Erreur : $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<Produit> get _filtered {
    var list = _products
        .toList(); // Créer une copie pour éviter les modifications

    print('🔍 Filtrage en cours...');
    print('📊 Produits initiaux: ${list.length}');
    print('🏷️ Rayon sélectionné: $_selectedRayon');
    print('📂 Catégorie sélectionnée: $_selectedCategorie');
    print('⚠️ Rupture uniquement: $_onlyRupture');

    // Filtre par rayon
    if (_selectedRayon != null && _selectedRayon != 'Tous les rayons') {
      final matchingRayons = _rayons
          .where((r) => r.name == _selectedRayon)
          .toList();
      if (matchingRayons.isNotEmpty) {
        final rayonId = matchingRayons.first.id;
        list = list.where((p) => p.rayonId == rayonId).toList();
        print('📦 Après filtre rayon: ${list.length} produits');
      }
    }

    // Filtre par catégorie
    if (_selectedCategorie != null &&
        _selectedCategorie != 'Toutes les catégories') {
      final matchingCats = _categories
          .where((c) => c.name == _selectedCategorie)
          .toList();
      if (matchingCats.isNotEmpty) {
        final catId = matchingCats.first.id;
        list = list.where((p) => p.categorieId == catId).toList();
        print('🗂️ Après filtre catégorie: ${list.length} produits');
      }
    }

    // Filtre rupture de stock
    if (_onlyRupture) {
      list = list.where((p) => p.stock <= 0).toList();
      print('⚠️ Après filtre rupture: ${list.length} produits');
    }

    print('✅ Filtrage terminé: ${list.length} produits affichés');
    return list;
  }

  List<String> get _rayonNames => [..._rayons.map((r) => r.name)];

  List<String> get _categorieNames => [..._categories.map((c) => c.name)];

  bool get _hasActiveFilters {
    return (_selectedRayon != null && _selectedRayon != 'Tous les rayons') ||
        (_selectedCategorie != null &&
            _selectedCategorie != 'Toutes les catégories') ||
        _onlyRupture;
  }

  /* ----------  GESTION CHANGEMENT RAYON  ---------- */
  Future<void> _onRayonChanged(String? rayonNom) async {
    if (rayonNom == null || rayonNom == 'Tous les rayons') {
      setState(() {
        _selectedRayon = null;
        _selectedCategorie = null;
        _categories = [];
      });
      // Recharger toutes les catégories
      try {
        final list = await _categorieService.fetchAll();
        setState(() => _categories = list);
      } catch (e) {
        _showSnack(
          'Erreur lors du chargement des catégories : $e',
          isError: true,
        );
      }
      return;
    }

    setState(() {
      _selectedRayon = rayonNom;
      _selectedCategorie = null;
      _categories = [];
    });

    try {
      final matchingRayons = _rayons.where((r) => r.name == rayonNom).toList();
      if (matchingRayons.isEmpty) {
        _showSnack('Rayon non trouvé', isError: true);
        return;
      }

      final rayonId = matchingRayons.first.id;
      final list = await _categorieService.fetchCategories(rayonId);
      setState(() => _categories = list);

      print(
        '✅ Catégories chargées pour le rayon "$rayonNom": ${list.length} catégories',
      );
    } catch (e) {
      print('❌ Erreur chargement catégories: $e');
      _showSnack('Catégories non chargées : $e', isError: true);
    }
  }

  /* ----------  RÉINITIALISER FILTRES  ---------- */
  Future<void> _resetFilters() async {
    setState(() {
      _selectedRayon = null;
      _selectedCategorie = null;
      _onlyRupture = false;
    });

    // Recharger toutes les catégories
    try {
      final list = await _categorieService.fetchAll();
      setState(() => _categories = list);
      _showSnack('Filtres réinitialisés');
    } catch (e) {
      _showSnack('Erreur lors de la réinitialisation : $e', isError: true);
    }
  }

  /* ========================================================== */
  /*                        UI HELPERS                          */
  /* ========================================================== */
  void _showSnack(String msg, {bool isError = false}) =>
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: isError ? Colors.red : Colors.green,
        ),
      );

  /* ---------------------------------------------------------- */
  /* ---------------------  BUILD  ---------------------------- */
  /* ---------------------------------------------------------- */
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /* ---------------  HEADER  --------------- */
            _Header(
              onAdded: () async {
                final ok = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(builder: (_) => const AjouterProduitPage()),
                );
                if (ok == true) _loadData();
              },
            ),
            const SizedBox(height: 20),

            /* ---------------  FILTRES  -------------- */
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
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
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Filtres',
                            style: TextStyle(
                              fontSize: 14,
                              letterSpacing: -0.2,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (_hasActiveFilters) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.amber.shade100,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.amber.shade300,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                '${_filtered.length}',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.amber.shade700,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (_hasActiveFilters)
                        TextButton(
                          onPressed: _resetFilters,
                          child: Text(
                            'Réinitialiser',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.amber.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  _buildRayonDropdown(),
                  const SizedBox(height: 15),
                  _buildCategorieDropdown(),
                  CheckboxListTile(
                    title: const Text(
                      'Rupture de stock',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    value: _onlyRupture,
                    onChanged: (v) => setState(() => _onlyRupture = v ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            /* ---------------  STATS  ---------------- */
            _Stats(products: _filtered),
            const SizedBox(height: 20),

            /* ---------------  GRID  ----------------- */
            if (_isLoading)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      color: Colors.amber.shade900,
                      strokeWidth: 3,
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Chargement des produits...',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Récupération de l\'inventaire en cours',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              )
            else if (_products.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Text(
                    'Aucun produit disponible',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
            else if (_filtered.isEmpty && _hasActiveFilters)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Column(
                    children: [
                      Icon(Icons.filter_alt_off, size: 48, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'Aucun produit ne correspond aux filtres',
                        style: TextStyle(color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  childAspectRatio: 0.65,
                ),
                itemCount: _filtered.length,
                itemBuilder: (_, i) =>
                    ProductCard(produit: _filtered[i], onRefresh: _loadData),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRayonDropdown() {
    final hasData = _rayons.isNotEmpty;

    if (!hasData) {
      return CustomDropdown<String>(
        initialItem: 'Aucun rayon',
        items: ['Aucun rayon'],
        enabled: false,
        decoration: _customDropdownDecoration(),
        onChanged: null,
      );
    }

    // Ajouter une option "Tous les rayons" au début
    final items = ['Tous les rayons', ..._rayonNames];
    final String initial =
        _selectedRayon != null && items.contains(_selectedRayon)
        ? _selectedRayon!
        : 'Tous les rayons';

    return CustomDropdown<String>(
      initialItem: initial,
      items: items,
      enabled: true,
      decoration: _customDropdownDecoration(),
      onChanged: (value) {
        if (value == 'Tous les rayons') {
          setState(() {
            _selectedRayon = null;
            _selectedCategorie = null;
            _categories = [];
          });
          // Recharger toutes les catégories
          _categorieService.fetchAll().then((cats) {
            setState(() => _categories = cats);
          });
        } else {
          _onRayonChanged(value);
        }
      },
    );
  }

  Widget _buildCategorieDropdown() {
    final hasData = _categories.isNotEmpty;

    if (!hasData) {
      return CustomDropdown<String>(
        initialItem: 'Aucune catégorie',
        items: ['Aucune catégorie'],
        enabled: false,
        decoration: _customDropdownDecoration(),
        onChanged: null,
      );
    }

    // Ajouter une option "Toutes les catégories" au début
    final items = ['Toutes les catégories', ..._categorieNames];
    final String initial =
        _selectedCategorie != null && items.contains(_selectedCategorie)
        ? _selectedCategorie!
        : 'Toutes les catégories';

    return CustomDropdown<String>(
      initialItem: initial,
      items: items,
      enabled: true,
      decoration: _customDropdownDecoration(),
      onChanged: (value) {
        setState(() {
          _selectedCategorie = value == 'Toutes les catégories' ? null : value;
        });
      },
    );
  }

  CustomDropdownDecoration _customDropdownDecoration() {
    return CustomDropdownDecoration(
      headerStyle: const TextStyle(
        letterSpacing: -0.5,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      listItemStyle: const TextStyle(
        letterSpacing: -0.2,
        fontSize: 12,
        fontWeight: FontWeight.w400,
      ),
      closedBorderRadius: BorderRadius.circular(12),
      expandedBorderRadius: BorderRadius.circular(12),
      closedFillColor: Colors.white,
      expandedFillColor: Colors.white,
      closedBorder: Border.all(color: Colors.grey.withOpacity(0.3)),
      expandedBorder: Border.all(color: Colors.blue),
    );
  }
}

/* -------------------------------------------------------------------------- */
/* ----------------------------  WIDGETS EXTRAITS  -------------------------- */
/* -------------------------------------------------------------------------- */

class _Header extends StatelessWidget {
  final VoidCallback onAdded;
  const _Header({required this.onAdded});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Produits",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w400,
            letterSpacing: -0.5,
          ),
        ),
        Text(
          "Gérez votre inventaire",
          style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: onAdded,
            icon: const Icon(Iconsax.add),
            label: const Text("Nouveau Produit"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber.shade900,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Stats extends StatelessWidget {
  final List<Produit> products;
  const _Stats({required this.products});

  double get _stockValue => products.fold(0, (s, p) => s + (p.price * p.stock));

  @override
  Widget build(BuildContext context) {
    final enStock = products.where((p) => p.stock > 0).length;
    final rupture = products.where((p) => p.stock == 0).length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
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
          _StatItem(
            label: 'Total',
            value: products.length.toString(),
            icon: Iconsax.box,
            color: Colors.amber,
          ),
          const SizedBox(height: 20),
          _StatItem(
            label: 'En Stock',
            value: enStock.toString(),
            icon: Iconsax.tick_circle,
            color: Colors.green,
          ),
          const SizedBox(height: 20),
          _StatItem(
            label: 'Rupture',
            value: rupture.toString(),
            icon: Iconsax.warning_2,
            color: Colors.red,
          ),
          const SizedBox(height: 20),
          _StatItem(
            label: 'Valeur Stock',
            value: formatTotalValue(_stockValue),
            icon: Iconsax.dollar_circle,
            color: Colors.blue,
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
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
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

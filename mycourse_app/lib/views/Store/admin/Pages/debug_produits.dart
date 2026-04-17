import 'package:flutter/material.dart';
import 'package:mycourse_app/services/product_service.dart';
import 'package:mycourse_app/services/rayon_service.dart';
import 'package:mycourse_app/services/categorie_service.dart';

class DebugProduitsPage extends StatefulWidget {
  const DebugProduitsPage({super.key});

  @override
  State<DebugProduitsPage> createState() => _DebugProduitsPageState();
}

class _DebugProduitsPageState extends State<DebugProduitsPage> {
  final ProductService _productService = ProductService();
  final RayonService _rayonService = RayonService();
  final CategorieService _categoryService = CategorieService();

  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _rayons = [];
  List<Map<String, dynamic>> _categories = [];
  bool _isLoading = false;
  String _debugInfo = '';

  @override
  void initState() {
    super.initState();
    _testServices();
  }

  Future<void> _testServices() async {
    setState(() {
      _isLoading = true;
      _debugInfo = 'Début des tests...\n';
    });

    try {
      // Test 1: Récupération des rayons
      _debugInfo += '🔍 Test 1: Récupération des rayons...\n';
      final rayons = await _rayonService.getRayons();
      if (rayons != null) {
        _rayons = rayons;
        _debugInfo += '✅ ${rayons.length} rayons récupérés\n';
      } else {
        _debugInfo += '❌ Échec récupération rayons\n';
      }

      // Test 2: Récupération des catégories
      _debugInfo += '🔍 Test 2: Récupération des catégories...\n';
      final categories = await _categoryService.getCategories();
      if (categories != null) {
        _categories = categories;
        _debugInfo += '✅ ${categories.length} catégories récupérées\n';
      } else {
        _debugInfo += '❌ Échec récupération catégories\n';
      }

      // Test 3: Récupération des produits
      _debugInfo += '🔍 Test 3: Récupération des produits...\n';
      final products = await _productService.getProductsByStore();
      _products = products;
      _debugInfo += '✅ ${products.length} produits récupérés\n';

      // Affichage des détails
      if (_products.isNotEmpty) {
        _debugInfo += '\n📦 Premier produit:\n';
        _debugInfo += '  - ID: ${_products.first['id']}\n';
        _debugInfo += '  - Nom: ${_products.first['name']}\n';
        _debugInfo += '  - Prix: ${_products.first['price']}\n';
        _debugInfo += '  - Stock: ${_products.first['stock']}\n';
        _debugInfo += '  - Rayon ID: ${_products.first['rayon_id']}\n';
        _debugInfo += '  - Catégorie ID: ${_products.first['categorie_id']}\n';
      }

      if (_rayons.isNotEmpty) {
        _debugInfo += '\n🏷️ Rayons disponibles:\n';
        for (var rayon in _rayons) {
          _debugInfo += '  - ${rayon['id']}: ${rayon['name']}\n';
        }
      }

      if (_categories.isNotEmpty) {
        _debugInfo += '\n📂 Catégories disponibles:\n';
        for (var categorie in _categories) {
          _debugInfo +=
              '  - ${categorie['id']}: ${categorie['name']} (Rayon: ${categorie['rayon_id']})\n';
        }
      }
    } catch (e) {
      _debugInfo += '❌ Erreur: $e\n';
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Debug Produits'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ElevatedButton(
                  onPressed: _isLoading ? null : _testServices,
                  child: Text(
                      _isLoading ? 'Test en cours...' : 'Relancer les tests'),
                ),
                const SizedBox(width: 16),
                if (_isLoading) const CircularProgressIndicator(),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Informations de débogage:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _debugInfo,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Résumé:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Produits: ${_products.length}'),
            Text('Rayons: ${_rayons.length}'),
            Text('Catégories: ${_categories.length}'),
          ],
        ),
      ),
    );
  }
}

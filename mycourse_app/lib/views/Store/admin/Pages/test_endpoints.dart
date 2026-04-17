import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../utils/constant.dart';

class TestEndpointsPage extends StatefulWidget {
  const TestEndpointsPage({super.key});

  @override
  State<TestEndpointsPage> createState() => _TestEndpointsPageState();
}

class _TestEndpointsPageState extends State<TestEndpointsPage> {
  String _debugInfo = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _testAllEndpoints();
  }

  Future<String?> _getShopId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('shop_id');
  }

  Future<void> _testAllEndpoints() async {
    setState(() {
      _isLoading = true;
      _debugInfo = '🔍 Test de tous les endpoints...\n\n';
    });

    final shopId = await _getShopId();
    if (shopId == null) {
      _debugInfo += '❌ Shop ID manquant\n';
      setState(() {
        _isLoading = false;
      });
      return;
    }

    _debugInfo += '🏪 Shop ID: $shopId\n\n';

    // Test 1: Rayons
    await _testEndpoint('Rayons', '${RayConstants.uri}/$shopId');

    // Test 2: Catégories
    await _testEndpoint('Catégories', '${CategoryConstants.uri}/$shopId');

    // Test 3: Produits - Endpoint 1
    await _testEndpoint(
        'Produits (Endpoint 1)', '${ProductConstants.uri}/$shopId');

    // Test 4: Produits - Endpoint 2
    await _testEndpoint(
        'Produits (Endpoint 2)', '${ProductConstants.uri}/shop/$shopId');

    // Test 5: Produits - Endpoint 3
    await _testEndpoint(
        'Produits (Endpoint 3)', '${ProductConstants.uri}/all/$shopId');

    // Test 6: Produits - Endpoint 4
    await _testEndpoint(
        'Produits (Endpoint 4)', '${ProductConstants.uri}/store/$shopId');

    // Test 7: Produits - Endpoint 5
    await _testEndpoint(
        'Produits (Endpoint 5)', '${ProductConstants.uri}/list/$shopId');

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _testEndpoint(String name, String url) async {
    _debugInfo += '🔍 Test $name...\n';
    _debugInfo += '📡 URL: $url\n';

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
      );

      _debugInfo += '📊 Statut: ${response.statusCode}\n';

      if (response.statusCode == 200) {
        _debugInfo += '✅ SUCCÈS - Endpoint fonctionne\n';
        try {
          final data = response.body;
          if (data.isNotEmpty) {
            _debugInfo += '📄 Données reçues: ${data.length} caractères\n';
            if (data.length > 100) {
              _debugInfo += '📄 Aperçu: ${data.substring(0, 100)}...\n';
            } else {
              _debugInfo += '📄 Contenu: $data\n';
            }
          } else {
            _debugInfo += '📄 Données: Liste vide\n';
          }
        } catch (e) {
          _debugInfo += '📄 Erreur parsing JSON: $e\n';
        }
      } else if (response.statusCode == 404) {
        _debugInfo += '❌ 404 - Endpoint non trouvé\n';
      } else if (response.statusCode == 401) {
        _debugInfo += '❌ 401 - Non autorisé\n';
      } else if (response.statusCode == 500) {
        _debugInfo += '❌ 500 - Erreur serveur\n';
      } else {
        _debugInfo += '❌ ${response.statusCode} - Erreur\n';
        _debugInfo += '📄 Réponse: ${response.body}\n';
      }
    } catch (e) {
      _debugInfo += '💥 Erreur réseau: $e\n';
    }

    _debugInfo += '\n';
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Endpoints'),
        backgroundColor: Colors.blue,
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
                  onPressed: _isLoading ? null : _testAllEndpoints,
                  child: Text(
                      _isLoading ? 'Test en cours...' : 'Relancer les tests'),
                ),
                const SizedBox(width: 16),
                if (_isLoading) const CircularProgressIndicator(),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Résultats des tests:',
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
          ],
        ),
      ),
    );
  }
}

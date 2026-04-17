import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:mycourses_admin_shop/components/header_action_items.dart';
import 'package:mycourses_admin_shop/models/produit.dart';
import 'package:mycourses_admin_shop/services/auth_service.dart';
import 'package:mycourses_admin_shop/services/product_service.dart';
import 'package:mycourses_admin_shop/services/shop_service.dart';
import 'package:mycourses_admin_shop/utils/price_formatter.dart';
import 'package:mycourses_admin_shop/views/orders/commandes_page.dart';
import 'package:mycourses_admin_shop/views/products/produits_page.dart';
import 'package:mycourses_admin_shop/views/profil/profil_page.dart';

class MyDashboard extends StatefulWidget {
  const MyDashboard({super.key});

  @override
  State<MyDashboard> createState() => _MyDashboardState();
}

class _MyDashboardState extends State<MyDashboard> {
  int selectedMenuIndex = 0;
  final PageController _pageController = PageController();
  final ShopService _shopService = ShopService();
  final AuthService _authService = AuthService();
  final ProductService _productService = ProductService();

  Map<String, dynamic>? _shopInfo;
  List<Map<String, dynamic>>? _orders;
  List<Produit>? _products;
  bool _isLoading = true;
  bool _isLoadingOrders = true;
  bool _isLoadingProducts = true;

  @override
  void initState() {
    super.initState();
    _loadShopInfo();
    _loadOrders();
    _loadProducts();
  }

  Future<void> _loadShopInfo() async {
    final shopInfo = await _shopService.getProfile();
    if (mounted) {
      setState(() {
        _shopInfo = shopInfo;
        _isLoading = false;
      });
    }
  }

  Future<void> _loadOrders() async {
    final orders = await _shopService.getShopOrders();
    if (mounted) {
      setState(() {
        _orders = orders;
        _isLoadingOrders = false;
      });
    }
  }

  Future<void> _loadProducts() async {
    try {
      final products = await _productService.getProductsByStore();
      if (mounted) {
        setState(() {
          _products = products;
          _isLoadingProducts = false;
        });
      }
    } catch (e) {
      print('Erreur chargement produits: $e');
      if (mounted) {
        setState(() {
          _products = [];
          _isLoadingProducts = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.grey.shade800,
        title: Text(
          _isLoading
              ? 'Chargement...'
              : _shopInfo?['store_name'] ?? 'SuperMarché Admin',
          style: TextStyle(
            fontSize: 20,
            color: Colors.amber.shade900,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
        actions: [
          HeaderActionItems(
            onProfileTap: () {
              setState(() {
                selectedMenuIndex = 5; // Page profil
              });
              _pageController.animateToPage(
                5, // Page profil
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            },
            onLogoutTap: () {
              _authService.signOutShop(context: context);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: PageView(
          controller: _pageController,
          physics:
              const NeverScrollableScrollPhysics(), // Désactive le swipe horizontal
          onPageChanged: (index) {
            setState(() {
              selectedMenuIndex = index;
            });
          },
          children: [
            _buildDashboardPage(),
            const CommandesPage(),
            const ProduitsPage(),
            const ProfilPage(),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.grey.shade800,
        selectedItemColor: Colors.amber.shade900,
        unselectedItemColor: Colors.white,
        iconSize: 20,
        unselectedLabelStyle: TextStyle(color: Colors.white, fontSize: 9),
        selectedLabelStyle: TextStyle(
          color: Colors.amber,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
        elevation: 1,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            selectedMenuIndex = index;
          });
          _pageController.animateToPage(
            index,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        },
        currentIndex: selectedMenuIndex >= 3 ? 0 : selectedMenuIndex,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Iconsax.element_3),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.shopping_cart),
            label: 'Commandes',
          ),

          BottomNavigationBarItem(
            icon: Icon(Iconsax.shopping_bag),
            label: 'Produits',
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardPage() {
    // Afficher un indicateur de chargement si les données ne sont pas encore chargées
    if (_isLoading || _isLoadingOrders || _isLoadingProducts) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: Colors.amber.shade900,
              strokeWidth: 3,
            ),
            SizedBox(height: 20),
            Text(
              'Chargement du tableau de bord...',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 10),
            Text(
              _isLoading
                  ? 'Récupération des informations du magasin...'
                  : _isLoadingOrders
                  ? 'Chargement des commandes...'
                  : 'Chargement des produits...',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              "Tableau de Bord",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w400,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              "Bienvenue dans votre espace d'administration",
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            ),
            SizedBox(height: 20),

            // Statistiques des commandes
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Commandes Reçues',
                          _totalOrders.toString(),
                          Iconsax.shopping_cart,
                          Colors.amber.shade900,
                        ),
                      ),
                      SizedBox(width: 15),
                      Expanded(
                        child: _buildStatCard(
                          'En Cours',
                          _inProgressOrders.toString(),
                          Iconsax.clock,
                          Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Traitées',
                          _deliveredOrders.toString(),
                          Iconsax.tick_circle,
                          Colors.green,
                        ),
                      ),
                      SizedBox(width: 15),
                      Expanded(
                        child: _buildStatCard(
                          'Rupture de stock',
                          _isLoadingProducts
                              ? 'Chargement...'
                              : '$_outOfStockCount Produit${_outOfStockCount > 1 ? 's' : ''}',
                          Iconsax.warning_2,
                          _outOfStockCount > 0 ? Colors.red : Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 30),

            // Chiffre d'Affaires
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: Colors.amber.shade900.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Icon(
                    Iconsax.dollar_circle,
                    size: 50,
                    color: Colors.amber.shade900,
                  ),
                  SizedBox(height: 15),
                  Text(
                    'Total des ventes',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.amber.shade900,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    formatPrice(_totalRevenue),
                    style: TextStyle(
                      fontSize: 28,
                      color: Colors.amber.shade900,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 30),

            // Commandes Récentes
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
                  Text(
                    "Commandes Récentes",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 20),
                  if (_isLoadingOrders)
                    const Center(child: CircularProgressIndicator())
                  else if (_recentOrders.isEmpty)
                    const Center(
                      child: Text(
                        'Aucune commande récente',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                    )
                  else
                    ..._recentOrders.map((order) => _buildOrderItem(order)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderItem(Map<String, dynamic> order) {
    final user = order['user'] as Map<String, dynamic>?;
    final userName = user?['name'] ?? 'Client inconnu';
    final totalRaw = order['total'];
    final total = totalRaw is num
        ? totalRaw.toDouble()
        : (totalRaw is String ? double.tryParse(totalRaw) ?? 0.0 : 0.0);
    final status = order['status'] as String?;
    final createdAt = order['created_at'] as String?;
    final products = order['products'] as List<dynamic>? ?? [];
    final productCount = products.length;

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _getOrderStatusColor(status).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _getOrderStatusIcon(status),
              color: _getOrderStatusColor(status),
              size: 20,
            ),
          ),
          SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userName,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatPrice(total),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.amber.shade900,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$productCount article${productCount > 1 ? 's' : ''}',
                      style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getOrderStatusColor(status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _getOrderStatusText(status),
                  style: TextStyle(
                    color: _getOrderStatusColor(status),
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              SizedBox(height: 4),
              Text(
                _formatOrderDate(createdAt),
                style: TextStyle(fontSize: 10, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      width: MediaQuery.of(context).size.width - 60,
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              Icon(Iconsax.trend_up, color: Colors.green, size: 20),
            ],
          ),
          SizedBox(height: 15),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            title,
            style: TextStyle(fontSize: 10, color: Colors.grey),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // 🔹 Calcul des statistiques basées sur les vraies données
  int get _totalOrders => _orders?.length ?? 0;

  int get _deliveredOrders =>
      _orders
          ?.where(
            (order) =>
                order['status'] == 'livrer' || order['status'] == 'Récuperer',
          )
          .length ??
      0;

  int get _inProgressOrders =>
      _orders
          ?.where(
            (order) =>
                order['status'] != 'livrer' && order['status'] != 'Récuperer',
          )
          .length ??
      0;

  /// Nombre de produits en rupture de stock (stock <= 0)
  int get _outOfStockCount {
    if (_products == null) return 0;
    return _products!.where((product) => product.stock <= 0).length;
  }

  /// Nombre de produits en stock faible (stock <= seuil de sécurité)
  int get _lowStockCount {
    if (_products == null) return 0;
    return _products!
        .where(
          (product) => product.stock > 0 && product.stock <= product.securite,
        )
        .length;
  }

  double get _totalRevenue {
    if (_orders == null) return 0.0;
    return _orders!.fold(0.0, (sum, order) {
      // Ne compter que les commandes traitées (livrées)
      final status = order['status'] as String?;
      if (status != 'livrer' && status != 'Récuperer') return sum;

      final total = order['total'];
      if (total == null) return sum;

      // Convertir en double selon le type
      if (total is num) {
        return sum + total.toDouble();
      } else if (total is String) {
        return sum + (double.tryParse(total) ?? 0.0);
      }
      return sum;
    });
  }

  List<Map<String, dynamic>> get _recentOrders {
    if (_orders == null) return [];
    return _orders!.take(3).toList();
  }

  String _formatOrderDate(String? dateString) {
    if (dateString == null) return 'Date inconnue';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'Date invalide';
    }
  }

  Color _getOrderStatusColor(String? status) {
    switch (status) {
      case 'livrer':
      case 'livre':
        return Colors.green;
      case 'en_cours':
      case 'en cours':
      case 'en attente':
      case 'livreur en attente':
        return Colors.orange;
      case 'annule':
      case 'annulé':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  IconData _getOrderStatusIcon(String? status) {
    switch (status) {
      case 'livrer':
      case 'livre':
        return Iconsax.tick_circle;
      case 'en_cours':
      case 'en cours':
      case 'en attente':
      case 'livreur en attente':
        return Iconsax.clock;
      case 'annule':
      case 'annulé':
        return Iconsax.close_circle;
      default:
        return Iconsax.info_circle;
    }
  }

  String _getOrderStatusText(String? status) {
    switch (status) {
      case 'livrer':
      case 'livre':
        return 'Livré';
      case 'en_cours':
      case 'en cours':
        return 'En cours';
      case 'en attente':
      case 'livreur en attente':
        return 'En attente';
      case 'annule':
      case 'annulé':
        return 'Annulé';
      default:
        return 'Inconnu';
    }
  }
}

import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'Utils/colors.dart';
import 'Utils/admin_styles.dart';
import 'Widgets/header_action_items.dart';

import 'config/size_config.dart';

import 'Pages/commandes_page.dart';
import 'Pages/rayons_page.dart';
import 'Pages/categories_page.dart';
import 'Pages/produits_page.dart';
import 'Pages/profil_page.dart';
import 'package:mycourse_app/services/shop_service.dart';
import 'package:mycourse_app/services/auth_service.dart';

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

  Map<String, dynamic>? _shopInfo;
  List<Map<String, dynamic>>? _orders;
  bool _isLoading = true;
  bool _isLoadingOrders = true;

  @override
  void initState() {
    super.initState();
    _loadShopInfo();
    _loadOrders();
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

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: MyAppColor.surfaceColor,
      appBar: AppBar(
        elevation: 0,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.grey.shade800,
        title: Text(
          _isLoading
              ? 'Chargement...'
              : _shopInfo?['store_name'] ?? 'SuperMarché Admin',
          style: AdminStyles.sectionTitleStyle.copyWith(
            fontSize: 16,
            color: MyAppColor.amberPrimary,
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
          onPageChanged: (index) {
            setState(() {
              selectedMenuIndex = index;
            });
          },
          children: [
            _buildDashboardPage(),
            const CommandesPage(),
            const RayonsPage(),
            const CategoriesPage(),
            const ProduitsPage(),
            const ProfilPage(),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.grey.shade800,
        selectedItemColor: MyAppColor.amberPrimary,
        unselectedItemColor: Colors.white,
        iconSize: 20,
        unselectedLabelStyle: AdminStyles.navSubtitleStyle
            .copyWith(color: Colors.white, fontSize: 9),
        selectedLabelStyle: AdminStyles.navTitleStyle
            .copyWith(color: MyAppColor.amberPrimary, fontSize: 11),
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
        currentIndex: selectedMenuIndex >= 5 ? 0 : selectedMenuIndex,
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
            icon: Icon(Iconsax.category),
            label: 'Rayons',
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.box),
            label: 'Catégories',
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
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              "Tableau de Bord",
              style: AdminStyles.navTitleStyle.copyWith(
                fontSize: 20,
                letterSpacing: -1,
              ),
            ),
            Text(
              "Bienvenue dans votre espace d'administration",
              style: AdminStyles.bodySecondaryStyle.copyWith(
                fontSize: 12,
              ),
            ),
            SizedBox(height: SizeConfig.blockSizeVertical * 1.5),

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
                          MyAppColor.amberPrimary,
                        ),
                      ),
                      SizedBox(width: 15),
                      Expanded(
                        child: _buildStatCard(
                          'En Cours',
                          _inProgressOrders.toString(),
                          Iconsax.clock,
                          MyAppColor.warningColor,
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
                          MyAppColor.successColor,
                        ),
                      ),
                      SizedBox(width: 15),
                      Expanded(
                        child: _buildStatCard(
                          'Chiffre d\'Affaires',
                          '${_totalRevenue.toStringAsFixed(0)} F CFA',
                          Iconsax.dollar_circle,
                          MyAppColor.infoColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: SizeConfig.blockSizeVertical * 4),

            // Chiffre d'Affaires
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: MyAppColor.amberPrimary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: MyAppColor.amberPrimary.withValues(alpha: 0.3),
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Iconsax.dollar_circle,
                    size: 50,
                    color: MyAppColor.amberPrimary,
                  ),
                  SizedBox(height: 15),
                  Text(
                    'Chiffre d\'Affaires',
                    style: AdminStyles.subheadingStyle.copyWith(
                      fontSize: 18,
                      color: MyAppColor.amberPrimary,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    '${_totalRevenue.toStringAsFixed(0)} F CFA',
                    style: AdminStyles.headingStyle.copyWith(
                      fontSize: 28,
                      color: MyAppColor.amberPrimary,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: SizeConfig.blockSizeVertical * 4),

            // Commandes Récentes
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.1),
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
                    style: AdminStyles.sectionTitleStyle.copyWith(
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 20),
                  if (_isLoadingOrders)
                    const Center(
                      child: CircularProgressIndicator(),
                    )
                  else if (_recentOrders.isEmpty)
                    const Center(
                      child: Text(
                        'Aucune commande récente',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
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
        border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _getOrderStatusColor(status).withValues(alpha: 0.1),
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
                  style: AdminStyles.cardTitleStyle.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: MyAppColor.textPrimary,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${total.toStringAsFixed(0)} F CFA',
                      style: AdminStyles.priceStyle.copyWith(
                        fontSize: 12,
                        color: MyAppColor.amberPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$productCount article${productCount > 1 ? 's' : ''}',
                      style: TextStyle(
                        fontSize: 10,
                        color: MyAppColor.textSecondary,
                      ),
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
                  color: _getOrderStatusColor(status).withValues(alpha: 0.1),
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
                style: AdminStyles.dateStyle.copyWith(
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      width: SizeConfig.screenWidth - 60,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: MyAppColor.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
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
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              Icon(
                Iconsax.trend_up,
                color: MyAppColor.successColor,
                size: 20,
              ),
            ],
          ),
          SizedBox(height: 15),
          Text(
            value,
            style: AdminStyles.statValueStyle.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: MyAppColor.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            title,
            style: AdminStyles.statLabelStyle.copyWith(
              fontSize: 10,
              color: MyAppColor.textSecondary,
            ),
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
          ?.where((order) =>
              order['status'] == 'livrer' || order['status'] == 'livre')
          .length ??
      0;

  int get _inProgressOrders =>
      _orders
          ?.where((order) =>
              order['status'] != 'livrer' && order['status'] != 'livre')
          .length ??
      0;

  double get _totalRevenue {
    if (_orders == null) return 0.0;
    return _orders!.fold(0.0, (sum, order) {
      // Ne compter que les commandes traitées (livrées)
      final status = order['status'] as String?;
      if (status != 'livrer' && status != 'livre') return sum;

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
        return MyAppColor.successColor;
      case 'en_cours':
      case 'en cours':
      case 'en attente':
      case 'livreur en attente':
        return MyAppColor.warningColor;
      case 'annule':
      case 'annulé':
        return MyAppColor.errorColor;
      default:
        return MyAppColor.infoColor;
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

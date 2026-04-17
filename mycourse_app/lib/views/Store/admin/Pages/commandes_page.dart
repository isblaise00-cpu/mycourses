import 'package:flutter/material.dart';
import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:iconsax/iconsax.dart';
import '../Utils/colors.dart';
import '../Utils/admin_styles.dart';

import '../config/size_config.dart';
import 'package:mycourse_app/services/shop_service.dart';

class CommandesPage extends StatefulWidget {
  const CommandesPage({super.key});

  @override
  State<CommandesPage> createState() => _CommandesPageState();
}

class _CommandesPageState extends State<CommandesPage> {
  String selectedFilter = 'Toutes';
  DateTime? startDate;
  DateTime? endDate;
  final ShopService _shopService = ShopService();
  List<Map<String, dynamic>>? _orders;
  bool _isLoading = true;

  final List<String> filterOptions = [
    'Toutes',
    'En cours',
    'Traité',
    'Annulé',
  ];

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    final orders = await _shopService.getShopOrders();
    if (mounted) {
      setState(() {
        _orders = orders;
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> get _filteredOrders {
    if (_orders == null) return [];

    List<Map<String, dynamic>> filtered = _orders!;

    // Filtre par statut
    if (selectedFilter != 'Toutes') {
      filtered = filtered.where((order) {
        final status = order['status'] as String?;
        switch (selectedFilter) {
          case 'En cours':
            return status != 'livrer' && status != 'livre';
          case 'Traité':
            return status == 'livrer' || status == 'livre';
          case 'Annulé':
            return status == 'annule' || status == 'annulé';
          default:
            return true;
        }
      }).toList();
    }

    // Filtre par date
    if (startDate != null) {
      filtered = filtered.where((order) {
        final orderDate = DateTime.tryParse(order['created_at'] ?? '');
        return orderDate != null && orderDate.isAfter(startDate!);
      }).toList();
    }

    if (endDate != null) {
      filtered = filtered.where((order) {
        final orderDate = DateTime.tryParse(order['created_at'] ?? '');
        return orderDate != null &&
            orderDate.isBefore(endDate!.add(const Duration(days: 1)));
      }).toList();
    }

    return filtered;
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

  double _parsePrice(dynamic price) {
    if (price == null) return 0.0;
    if (price is num) return price.toDouble();
    if (price is String) return double.tryParse(price) ?? 0.0;
    return 0.0;
  }

  @override
  Widget build(BuildContext context) {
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
                  "Commandes",
                  style: AdminStyles.navTitleStyle.copyWith(
                    fontSize: 20,
                    letterSpacing: -1,
                  ),
                ),
                Text(
                  "Suivez et gérez vos commandes",
                  style: AdminStyles.bodySecondaryStyle.copyWith(
                    fontSize: 12,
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
                    ),
                  ),
                  SizedBox(height: 15),
                  Column(
                    children: [
                      CustomDropdown<String>(
                        initialItem: selectedFilter,
                        items: filterOptions,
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
                          closedBorder:
                              Border.all(color: Colors.grey.withOpacity(0.3)),
                          expandedBorder: Border.all(color: Colors.amber),
                        ),
                        onChanged: (value) {
                          setState(() {
                            selectedFilter = value ?? selectedFilter;
                          });
                        },
                      ),
                      SizedBox(height: 15),
                      _buildDateFilter(),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: SizeConfig.blockSizeVertical * 4),

            // Liste des commandes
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
                    "Liste des Commandes",
                    style: AdminStyles.sectionTitleStyle.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.5,
                    ),
                  ),
                  SizedBox(height: 20),
                  if (_isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (_filteredOrders.isEmpty)
                    Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text(
                          'Aucune commande trouvée',
                          style: AdminStyles.bodySecondaryStyle.copyWith(
                            color: Colors.grey,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    )
                  else
                    ..._filteredOrders.map((order) => _buildOrderItem(order)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Période',
          style: AdminStyles.cardTitleStyle.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => _selectDate(true),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: MyAppColor.surfaceColor,
                    border: Border.all(color: Colors.grey.withOpacity(0.3)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                      SizedBox(width: 8),
                      Text(
                        startDate != null
                            ? '${startDate!.day}/${startDate!.month}/${startDate!.year}'
                            : 'Date début',
                        style: TextStyle(
                          fontSize: 12,
                          color: startDate != null
                              ? MyAppColor.textPrimary
                              : MyAppColor.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: () => _selectDate(false),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: MyAppColor.surfaceColor,
                    border: Border.all(color: Colors.grey.withOpacity(0.3)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                      SizedBox(width: 8),
                      Text(
                        endDate != null
                            ? '${endDate!.day}/${endDate!.month}/${endDate!.year}'
                            : 'Date fin',
                        style: TextStyle(
                          fontSize: 12,
                          color: endDate != null
                              ? MyAppColor.textPrimary
                              : MyAppColor.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        if (startDate != null || endDate != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  startDate = null;
                  endDate = null;
                });
              },
              child: Text(
                'Effacer les filtres',
                style: TextStyle(
                  fontSize: 12,
                  color: MyAppColor.amberPrimary,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _selectDate(bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate
          ? (startDate ?? DateTime.now())
          : (endDate ?? DateTime.now()),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: MyAppColor.amberPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          startDate = picked;
          if (endDate != null && endDate!.isBefore(startDate!)) {
            endDate = null;
          }
        } else {
          endDate = picked;
        }
      });
    }
  }

  Widget _buildOrderItem(Map<String, dynamic> order) {
    final user = order['user'] as Map<String, dynamic>?;
    final userName = user?['name'] ?? 'Client inconnu';
    final userPhone = user?['phone'] ?? 'Téléphone inconnu';
    final totalRaw = order['total'];
    final total = totalRaw is num
        ? totalRaw.toDouble()
        : (totalRaw is String ? double.tryParse(totalRaw) ?? 0.0 : 0.0);
    final status = order['status'] as String?;
    final createdAt = order['created_at'] as String?;

    // Layout mobile uniquement
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
              SizedBox(width: 12),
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
                    Text(
                      userPhone,
                      style: AdminStyles.priceStyle.copyWith(
                        color: MyAppColor.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  _showOrderDetails(order);
                },
                icon: Icon(
                  Icons.visibility,
                  color: MyAppColor.iconGray,
                  size: 20,
                ),
                tooltip: 'Voir détails',
              ),
            ],
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Text(
                '${total.toStringAsFixed(0)} F CFA',
                style: AdminStyles.priceStyle.copyWith(
                  fontSize: 16,
                  letterSpacing: -0.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getOrderStatusColor(status).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _getOrderStatusText(status),
                  style: AdminStyles.bodyStyle.copyWith(
                    fontSize: 10,
                    letterSpacing: -0.25,
                    fontWeight: FontWeight.w600,
                    color: _getOrderStatusColor(status),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            _formatOrderDate(createdAt),
            style: AdminStyles.dateStyle.copyWith(
              fontSize: 12,
              letterSpacing: -0.25,
            ),
          ),
        ],
      ),
    );
  }

  void _showOrderDetails(Map<String, dynamic> order) {
    final user = order['user'] as Map<String, dynamic>?;
    final userName = user?['name'] ?? 'Client inconnu';
    final userPhone = user?['phone'] ?? 'Téléphone inconnu';
    final totalRaw = order['total'];
    final total = totalRaw is num
        ? totalRaw.toDouble()
        : (totalRaw is String ? double.tryParse(totalRaw) ?? 0.0 : 0.0);
    final status = order['status'] as String?;
    final createdAt = order['created_at'] as String?;
    final products = order['products'] as List<dynamic>? ?? [];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Détails de la Commande',
          style: AdminStyles.headingStyle,
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Client', userName),
              _buildDetailRow('Téléphone', userPhone),
              _buildDetailRow('Montant', '${total.toStringAsFixed(0)} F CFA'),
              _buildDetailRow('Statut', _getOrderStatusText(status)),
              _buildDetailRow('Date', _formatOrderDate(createdAt)),
              SizedBox(height: 16),
              Text(
                'Produits commandés :',
                style: AdminStyles.sectionTitleStyle.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              ...products
                  .map((product) => Container(
                        margin: EdgeInsets.only(bottom: 8),
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: MyAppColor.cardColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product['name'] ?? 'Produit inconnu',
                                    style: AdminStyles.cardTitleStyle.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    'Quantité: ${product['quantity'] ?? 0}',
                                    style:
                                        AdminStyles.bodySecondaryStyle.copyWith(
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${_parsePrice(product['price']).toStringAsFixed(0)} F CFA',
                              style: AdminStyles.priceStyle.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ))
                  .toList(),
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

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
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

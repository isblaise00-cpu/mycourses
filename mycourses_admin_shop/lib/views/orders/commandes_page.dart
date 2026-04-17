import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:iconsax/iconsax.dart';
import 'package:mycourses_admin_shop/utils/constants.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:mycourses_admin_shop/services/shop_service.dart';
import 'package:mycourses_admin_shop/utils/price_formatter.dart';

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

  final List<String> filterOptions = ['Toutes', 'En cours', 'Traité'];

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
            return status != 'livrer' &&
                status != 'livre' &&
                status != 'Récuperer';
          case 'Traité':
            return status == 'livrer' ||
                status == 'livre' ||
                status == 'Récuperer';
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
      case 'Récuperer':
        return Colors.green;
      case 'en_cours':
      case 'en cours':
      case 'en attente':
      case 'livreur en attente':
      case 'accepté':
      case 'refusé':
        return Colors.amber.shade900;
      default:
        return Colors.blue;
    }
  }

  String _getOrderStatusText(String? status) {
    switch (status) {
      case 'livrer':
      case 'livre':
      case 'Récuperer':
        return 'Récuperer';
      case 'en_cours':
      case 'en cours':
      case 'accepté':
      case 'livreur en attente':
        return 'En cours';
      case 'refusé':
        return 'Refusé';
      default:
        return 'Inconnu';
    }
  }

  IconData _getOrderStatusIcon(String? status) {
    switch (status) {
      case 'livrer':
      case 'livre':
      case 'Récuperer':
        return Iconsax.tick_circle;
      case 'en_cours':
      case 'en cours':
      case 'en attente':
      case 'accepté':
      case 'livreur en attente':
        return Iconsax.clock;
      case 'refusé':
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

  /// Calcule le nombre total d'articles dans une commande
  int _getTotalArticles(Map<String, dynamic> order) {
    final products = order['products'] as List<dynamic>? ?? [];
    int totalArticles = 0;

    for (final product in products) {
      final quantity = product['quantity'];
      if (quantity is int) {
        totalArticles += quantity;
      } else if (quantity is String) {
        totalArticles += int.tryParse(quantity) ?? 0;
      }
    }

    return totalArticles;
  }

  /// Obtient le nombre de types de produits différents dans une commande
  int _getProductTypes(Map<String, dynamic> order) {
    final products = order['products'] as List<dynamic>? ?? [];
    return products.length;
  }

  /// Calcule le total réel de la commande (prix × quantité pour chaque produit)
  double _calculateOrderTotal(Map<String, dynamic> order) {
    final products = order['products'] as List<dynamic>? ?? [];
    double total = 0.0;

    print('🧮 Calcul du total de la commande:');

    for (int i = 0; i < products.length; i++) {
      final product = products[i];
      final price = _parsePrice(product['price']);
      final quantity = product['quantity'];
      final productName = product['name'] ?? 'Produit ${i + 1}';

      int qty = 0;
      if (quantity is int) {
        qty = quantity;
      } else if (quantity is String) {
        qty = int.tryParse(quantity) ?? 0;
      }

      final subtotal = price * qty;
      total += subtotal;

      print(
        '  - $productName: ${formatPriceShort(price)} × $qty = ${formatPriceShort(subtotal)}',
      );
    }

    print('📊 Total calculé: ${formatPrice(total)}');
    return total;
  }

  /// Génère les données JSON pour le QR code de la commande
  String _generateQRData(Map<String, dynamic> order) {
    final user = order['user'] as Map<String, dynamic>?;
    final products = order['products'] as List<dynamic>? ?? [];
    final total = _calculateOrderTotal(order);

    // Créer une structure de données simplifiée pour le QR
    final qrData = {
      'type': 'order',
      'orderId': order['id']?.toString() ?? 'N/A',
      'client': {
        'name': user?['name'] ?? 'Client inconnu',
        'phone': user?['phone'] ?? 'Téléphone inconnu',
      },
      'status': order['status'] ?? 'inconnu',
      'date': order['created_at'] ?? DateTime.now().toIso8601String(),
      'total': total,
      'totalFormatted': formatPrice(total),
      'articles': _getTotalArticles(order),
      'productTypes': _getProductTypes(order),
      'products': products.map((product) {
        return {
          'name': product['name'] ?? 'Produit inconnu',
          'price': _parsePrice(product['price']),
          'quantity': product['quantity'] ?? 0,
          'subtotal':
              _parsePrice(product['price']) *
              (int.tryParse(product['quantity']?.toString() ?? '0') ?? 0),
        };
      }).toList(),
      'generatedAt': DateTime.now().toIso8601String(),
      'version': '1.0',
    };

    return jsonEncode(qrData);
  }

  @override
  Widget build(BuildContext context) {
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
                  style: TextStyle(fontSize: 20, letterSpacing: -0.5),
                ),
                Text(
                  "Suivez et gérez vos commandes",
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
              ],
            ),
            SizedBox(height: 20),

            // Filtres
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
                  Text("Filtres", style: TextStyle(fontSize: 14)),
                  SizedBox(height: 15),
                  Column(
                    children: [
                      CustomDropdown<String>(
                        initialItem: selectedFilter,
                        items: filterOptions,
                        decoration: CustomDropdownDecoration(
                          headerStyle: TextStyle(
                            letterSpacing: -0.5,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          listItemStyle: TextStyle(
                            letterSpacing: -0.5,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          closedBorderRadius: BorderRadius.circular(12),
                          expandedBorderRadius: BorderRadius.circular(12),
                          closedFillColor: Colors.white,
                          expandedFillColor: Colors.white,
                          closedBorder: Border.all(
                            color: Colors.grey.withOpacity(0.3),
                          ),
                          expandedBorder: Border.all(color: Colors.blue),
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
            SizedBox(height: 20),

            // Liste des commandes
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
                    "Liste des Commandes",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.5,
                    ),
                  ),
                  SizedBox(height: 20),
                  if (_isLoading)
                    Center(
                      child: Padding(
                        padding: EdgeInsets.all(40),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              color: Colors.amber.shade900,
                              strokeWidth: 3,
                            ),
                            SizedBox(height: 20),
                            Text(
                              'Chargement des commandes...',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Récupération des données en cours',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (_filteredOrders.isEmpty)
                    Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text(
                          'Aucune commande trouvée',
                          style: TextStyle(color: Colors.grey, fontSize: 16),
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
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => _selectDate(true),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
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
                          color: startDate != null ? Colors.black : Colors.grey,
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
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
                          color: endDate != null ? Colors.black : Colors.grey,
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
                  color: Colors.blue,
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
          data: Theme.of(
            context,
          ).copyWith(colorScheme: ColorScheme.light(primary: Colors.blue)),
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
    final total = _calculateOrderTotal(order);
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
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      userPhone,
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                        letterSpacing: -0.25,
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
                icon: Icon(Icons.visibility, color: Colors.grey, size: 20),
                tooltip: 'Voir détails',
              ),
            ],
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatPrice(total),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.amber.shade900,
                      letterSpacing: -0.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(Iconsax.box, size: 12, color: Colors.grey.shade600),
                      SizedBox(width: 4),
                      Text(
                        '${_getTotalArticles(order)} article${_getTotalArticles(order) > 1 ? 's' : ''} (${_getProductTypes(order)} type${_getProductTypes(order) > 1 ? 's' : ''})',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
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
                  style: TextStyle(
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
            style: TextStyle(fontSize: 12, letterSpacing: -0.25),
          ),
        ],
      ),
    );
  }

  void _showOrderDetails(Map<String, dynamic> order) {
    final user = order['user'] as Map<String, dynamic>?;
    final userName = user?['name'] ?? 'Client inconnu';
    final userPhone = user?['phone'] ?? 'Téléphone inconnu';
    final total = _calculateOrderTotal(order);
    final status = order['status'] as String?;
    final products = order['products'] as List<dynamic>? ?? [];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        backgroundColor: Colors.white,
        title: Text(
          'Détails de la Commande',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.25,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Client', userName),
              _buildDetailRow('Téléphone', userPhone),
              _buildDetailRow('Montant', formatPrice(total)),

              SizedBox(height: 16),
              Text(
                'Produits commandés :',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.25,
                ),
              ),
              SizedBox(height: 8),
              ...products
                  .map(
                    (product) => Container(
                      margin: EdgeInsets.only(bottom: 8),
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          _buildProductImageForDialog(product),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product['name'] ?? 'Produit inconnu',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: -0.25,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                                Text(
                                  'Quantité: ${product['quantity'] ?? 0}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    letterSpacing: -0.25,
                                  ),
                                ),
                                Text(
                                  formatPrice(_parsePrice(product['price'])),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.amber.shade900,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: -0.25,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
              SizedBox(height: 24),
              // Code QR de la commande (seulement si pas récupérée)
              if (status?.toLowerCase() != 'Récuperer' &&
                  status?.toLowerCase() != 'livrer')
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(
                            Iconsax.scan_barcode,
                            size: 20,
                            color: Colors.amber.shade700,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Code QR de la commande',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.amber.shade700,
                              letterSpacing: -0.25,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: QrImageView(
                          data: _generateQRData(order),
                          version: QrVersions.auto,
                          size: 150,
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          errorCorrectionLevel: QrErrorCorrectLevel.M,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Scannez ce code pour voir les détails',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                          letterSpacing: -0.25,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else
                // Message pour les commandes récupérées ou livrées
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(
                            Iconsax.tick_circle,
                            size: 20,
                            color: Colors.green.shade700,
                          ),
                          SizedBox(width: 8),
                          Text(
                            status?.toLowerCase() == 'livrer'
                                ? 'Commande déja servie'
                                : 'Commande déja servie',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.green.shade700,
                              letterSpacing: -0.25,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        status?.toLowerCase() == 'livrer'
                            ? 'Cette commande a été déja servie.'
                            : 'Cette commande a été déja servie.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.green.shade600,
                          letterSpacing: -0.25,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductImageForDialog(Map<String, dynamic> product) {
    // Rechercher l'image dans différents champs
    String? imagePath = product['photo_url'] ?? product['image_path'];

    if (imagePath == null || imagePath.isEmpty) {
      return Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          Icons.image_not_supported,
          color: Colors.grey.shade400,
          size: 24,
        ),
      );
    }

    try {
      String cleanPath = imagePath.replaceAll('uploads/images/', '');
      String imageUrl = Uri.encodeFull('${Constants.uri}/images/$cleanPath');

      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          imageUrl,
          width: 60,
          height: 60,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.error_outline,
                color: Colors.red.shade400,
                size: 24,
              ),
            );
          },
        ),
      );
    } catch (e) {
      return Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(Icons.error, color: Colors.red, size: 24),
      );
    }
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
                letterSpacing: -0.25,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.25,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }
}

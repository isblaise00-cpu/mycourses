import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:mycourse_app/services/order_service.dart';
import 'package:qr_flutter/qr_flutter.dart';

class OrdersList extends StatefulWidget {
  const OrdersList({super.key, required this.userId});

  final int userId;

  @override
  State<OrdersList> createState() => _OrdersListState();
}

class _OrdersListState extends State<OrdersList> {
  late Future<List<Order>> _ordersFuture = Future.value([]);
  final OrderService _orderService = OrderService();

  Widget _buildOrdersList() {
    return FutureBuilder<List<Order>>(
      future: _ordersFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          print('Erreur: ${snapshot.error}');
          return Center(
            child: Text('Erreur: ${snapshot.error}'),
          );
        }

        final orders = snapshot.data ?? [];
        if (orders.isEmpty) {
          return Center(
            child: Text('Aucune commande trouvée',
                style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade700,
                    letterSpacing: -1)),
          );
        }

        // Grouper les commandes par date
        final groupedOrders = <String, List<Order>>{};
        for (var order in orders) {
          final dateKey = DateTime.parse(order.createdAt)
              .toLocal()
              .toString()
              .split(' ')[0]; // Récupère uniquement la date (YYYY-MM-DD)
          if (!groupedOrders.containsKey(dateKey)) {
            groupedOrders[dateKey] = [];
          }
          groupedOrders[dateKey]!.add(order);
        }

        // Obtenir une liste triée des dates
        final sortedDates = groupedOrders.keys.toList()
          ..sort((a, b) => b
              .compareTo(a)); // Tri décroissant (du plus récent au plus ancien)

        return ListView.builder(
          itemCount: sortedDates.length,
          itemBuilder: (context, dateIndex) {
            final date = sortedDates[dateIndex];
            final ordersForDate = groupedOrders[date]!;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // En-tête de la date
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.amber.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 50, vertical: 5),
                      child: Text(
                        date,
                        style: TextStyle(
                          fontSize: 15,
                          letterSpacing: -1,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 10),
                // Liste des commandes pour cette date
                ...ordersForDate.map((order) {
                  return ExpansionTile(
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    visualDensity: VisualDensity(vertical: -1),
                    backgroundColor: Colors.grey.shade200,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    title: Text(
                      '${order.ref} - ${DateTime.parse(order.createdAt).hour.toString().padLeft(2, '0')}h : ${DateTime.parse(order.createdAt).minute.toString().padLeft(2, '0')}',
                      style: TextStyle(
                        letterSpacing: -1,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    subtitle: Text(
                      '${order.total.toStringAsFixed(2)} F CFA',
                      style: TextStyle(
                          letterSpacing: -1, color: Colors.amber.shade900),
                    ),
                    trailing: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text('${order.products.length} article(s)',
                              style: TextStyle(
                                  letterSpacing: -1,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold)),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.amber.shade100,
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Icon(Iconsax.arrow_down_1,
                                size: 16, color: Colors.amber.shade900),
                          ),
                        ),
                      ],
                    ),
                    children: [
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: order.products.length,
                        itemBuilder: (context, productIndex) {
                          final product = order.products[productIndex];
                          return ListTile(
                            title: Text(
                              product.name,
                              style: TextStyle(
                                  letterSpacing: -1,
                                  color: Colors.grey.shade700,
                                  fontSize: 15),
                            ),
                            subtitle: Text('${product.price} F CFA',
                                style:
                                    TextStyle(letterSpacing: -1, fontSize: 15)),
                            trailing: Text('Qté: ${product.nb}',
                                style:
                                    TextStyle(letterSpacing: -1, fontSize: 12)),
                          );
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        child: Row(
                          children: [
                            Text(
                              'Statut :',
                              style: TextStyle(fontSize: 14, letterSpacing: -1),
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text(
                              order.status,
                              style: TextStyle(
                                  letterSpacing: -1,
                                  fontSize: 14,
                                  color: Colors.amber.shade900),
                            )
                          ],
                        ),
                      ),
                      order.status == 'Récuperer'
                          ? Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 15, vertical: 15),
                              child: GestureDetector(
                                onTap: () {
                                  showDialog(
                                      context: context,
                                      builder: (BuildContext context) {
                                        return AlertDialog(
                                            backgroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(15)),
                                            title: const Text(
                                                "Faite scanner votre code QR",
                                                style: TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                    letterSpacing: -1),
                                                textAlign: TextAlign.center),
                                            content: Container(
                                              width: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.9, // Largeur définie
                                              constraints: BoxConstraints(
                                                maxHeight:
                                                    MediaQuery.of(context)
                                                            .size
                                                            .height *
                                                        0.8, // Hauteur max
                                              ),
                                              child: QrImageView(
                                                data: jsonEncode({
                                                  'code': order
                                                      .clientRetrievecode
                                                      .toString()
                                                }),
                                                version: QrVersions.auto,
                                                size: 250,
                                                gapless:
                                                    false, // Désactiver l'espace autour
                                                errorCorrectionLevel:
                                                    QrErrorCorrectLevel.H,
                                              ),
                                            ));
                                      });
                                },
                                child: Text(
                                  'Retirer la commande',
                                  style: TextStyle(
                                      letterSpacing: -1,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.amber.shade900,
                                      decoration: TextDecoration.underline),
                                ),
                              ),
                            )
                          : SizedBox(
                              height: 15,
                            )
                    ],
                  );
                }).toList(),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _ordersFuture = _orderService.getUserOrders(widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },
              child: Container(
                decoration: BoxDecoration(
                    color: Colors.amber.shade900,
                    borderRadius: BorderRadius.circular(10)),
                child: const Padding(
                  padding: EdgeInsets.all(5.0),
                  child: Icon(Icons.keyboard_arrow_left_outlined,
                      color: Colors.white),
                ),
              ),
            ),
            SizedBox(width: 20),
            Text(
              'Mes commandes',
              style: TextStyle(
                  letterSpacing: -1, fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        backgroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: _buildOrdersList(),
      ),
    );
  }
}

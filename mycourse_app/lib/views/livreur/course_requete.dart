import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:mycourse_app/services/order_service.dart';
import 'package:mycourse_app/utils/constant.dart';

class CourseRequete extends StatefulWidget {
  const CourseRequete({super.key, required this.deliverId});
  final int deliverId;
  @override
  State<CourseRequete> createState() => _CourseRequeteState();
}

class _CourseRequeteState extends State<CourseRequete> {
  late Future<List<Order>> _ordersFuture = Future.value([]);
  final OrderService _orderService = OrderService();

  Widget _buildOrdersList() {
    return FutureBuilder<List<Order>>(
      future: _ordersFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator(
            color: Colors.amber.shade900,
          ));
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
            child: Padding(
              padding: EdgeInsets.only(
                  top: MediaQuery.of(context).size.height / 2.5),
              child: SizedBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      Iconsax.book,
                      size: 50,
                      color: Colors.grey.shade500,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Aucune commande pour le moment',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                        letterSpacing: -1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final order = orders[index];
            final DateTime orderDate = DateTime.parse(order.createdAt);

            return Padding(
              padding:
                  const EdgeInsets.symmetric( vertical: 4.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 8.0),
                  title: Text(
                    '${order.ref} - ${orderDate.hour.toString().padLeft(2, '0')}h:${orderDate.minute.toString().padLeft(2, '0')}',
                    style: const TextStyle(
                      letterSpacing: -1,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${order.products[0].userName} - ${order.products[0].userPhone}',
                        style: TextStyle(
                          letterSpacing: -1,
                          color: Colors.grey.shade700,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.18,
                            child: Text(
                              order.products[0].shopName,
                              style: TextStyle(
                                letterSpacing: -1,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ),
                       
                          Icon(Icons.arrow_circle_right_rounded,
                              size: 20, color: Colors.amber.shade900),
                         SizedBox(width: 10,),
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.25,
                            child: Text(
                              order.deliveryAdress,
                              style: TextStyle(
                                letterSpacing: -1,
                                color: Colors.grey.shade700,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  trailing:
                        Text(
                          '${order.products.length} article(s)',
                          style: const TextStyle(
                            letterSpacing: -1,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    onTap: () {
                      showDeliverOrderDetails(context, order, 
                    ()async{
                      OrderService orderService = OrderService();
                       await orderService.rejectOrder(order.id);
          setState(() {
            _ordersFuture = _orderService.getDeliverOrders(order.deliverId);
          });

                    } );
                    },   
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _ordersFuture = _orderService.getDeliverOrders(widget.deliverId);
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
              'Rêquete de livraison',
              style: TextStyle(
                  letterSpacing: -1, fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
          child: Column(
            children: [_buildOrdersList()],
          ),
        ),
      ),
    );
  }
}

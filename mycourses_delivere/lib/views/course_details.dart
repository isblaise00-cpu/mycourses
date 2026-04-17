import 'package:flutter/material.dart';
import 'package:mycourses_delivere/services/order_service.dart';
import 'package:mycourses_delivere/utils/constants.dart';
import 'package:mycourses_delivere/views/trip_road/trip_road.dart';

class CourseDetails extends StatefulWidget {
  CourseDetails({super.key, required this.order});
  final Order order;

  @override
  State<CourseDetails> createState() => _CourseDetailsState();
}

class _CourseDetailsState extends State<CourseDetails> {
  final OrderService orderService = OrderService();
  late Future<List<Order>> _ordersFuture = Future.value([]);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Détails de la commande',
            style: TextStyle(
                letterSpacing: -0.5,
                fontWeight: FontWeight.w600,
                fontSize: 16)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min, // Important
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 10,
            ),
            Text(
              'Client : ${widget.order.products[0].userName}',
              style: TextStyle(
                  color: Colors.grey.shade900,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  letterSpacing: -1),
              textAlign: TextAlign.center,
            ),
            SizedBox(
              height: 5,
            ),
            Text(
              'Contact : ${widget.order.products[0].userPhone}',
              style: TextStyle(
                  color: Colors.grey.shade900,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  letterSpacing: -1),
              textAlign: TextAlign.center,
            ),
            const SizedBox(
              height: 20,
            ),
            Row(
              children: [
                Icon(Icons.pin_drop, size: 20, color: Colors.amber.shade900),
                SizedBox(
                  width: 10,
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.55,
                  child: Text(
                    widget.order.products[0].shopName,
                    style: TextStyle(fontSize: 14, letterSpacing: -1),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
            Icon(Icons.more_vert, size: 20, color: Colors.grey.shade600),
            Row(
              children: [
                Icon(Icons.pin_invoke_rounded,
                    size: 20, color: Colors.amber.shade900),
                SizedBox(
                  width: 10,
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.55,
                  child: Text(
                    widget.order.deliveryAdress,
                    style: TextStyle(fontSize: 14, letterSpacing: -1),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
            Divider(
              color: Colors.grey.shade500,
              thickness: 1,
            ),
            SizedBox(
              height: 10,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Articles',
                  style: TextStyle(
                      color: Colors.grey.shade800,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -1),
                  textAlign: TextAlign.center,
                ),
                Text(
                  '${widget.order.products.length} article(s)',
                  style: TextStyle(
                      color: Colors.grey.shade800,
                      fontSize: 14,
                      letterSpacing: -1),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            SizedBox(
              height: 10,
            ),
            Flexible(
              // Envelopper la ListView dans un Flexible

              child: ListView.builder(
                  shrinkWrap: true, // Important
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: widget.order.products.length,
                  itemBuilder: (context, index) {
                    final product = widget.order.products[index];
                    final photo = product.photo ?? product.img;
                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                          color: Colors.white70,
                          borderRadius: BorderRadius.circular(10)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 8.0),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: Image.network(
                            '${Constants.uri}/images/${photo.replaceFirst('uploads/images/', '')}',
                            fit: BoxFit.cover,
                            width: 60,
                            height: 60,
                          ),
                        ),
                        title: Text(
                          widget.order.products[index].name,
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              letterSpacing: -1),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        trailing: Text(
                          '${widget.order.products[index].nb * widget.order.products[index].price} FCFA',
                          style: TextStyle(
                              color: Colors.black,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.5),
                        ),
                        subtitle: Text(
                          '${widget.order.products[index].rayon} -  ${widget.order.products[index].categorie}',
                          style: TextStyle(
                              color: Colors.grey.shade800,
                              fontSize: 12,
                              letterSpacing: -1),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    );
                  }),
            ),
            SizedBox(
              height: 10,
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              height: 40,
              width: MediaQuery.of(context).size.width * 0.4,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    side: BorderSide(color: Colors.amber.shade900, width: 1),
                    borderRadius: BorderRadius.circular(15.0),
                  ),
                ),
                onPressed: () async {
                  if (await orderService.rejectOrder(widget.order.id)) {
                    orderService
                        .getDeliverOrders(widget.order.deliverId)
                        .then((orders) {
                      setState(() {
                        _ordersFuture = orders as Future<List<Order>>;
                      });
                    });
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('Commande refusée avec succès')));
                    Navigator.pop(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('Erreur lors du refus de la commande')));
                  }
                },
                child: Text(
                  'Refusé',
                  style: TextStyle(
                      fontSize: 16.0,
                      color: Colors.amber.shade900,
                      letterSpacing: -1),
                ),
              ),
            ),
            SizedBox(
              height: 40,
              width: MediaQuery.of(context).size.width * 0.4,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber.shade900,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15.0),
                  ),
                ),
                onPressed: () async {
                  OrderService orderService = OrderService();
                  await orderService.acceptOrder(widget.order.id);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => TripRoad(order: widget.order)));
                },
                child: Text(
                  "Accepté",
                  style: TextStyle(
                      fontSize: 16.0, color: Colors.white, letterSpacing: -1),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

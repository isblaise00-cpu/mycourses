import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:mycourse_app/services/cart_service.dart';
import 'package:mycourse_app/utils/constant.dart';
import 'package:mycourse_app/views/users_views/cart/cart.dart';
import 'package:provider/provider.dart';

class ProductDetailPageForUsers extends StatefulWidget {
  final Map<String, dynamic> product;
  final String token;
  const ProductDetailPageForUsers({
    required this.product,
    required this.token,
  });

  @override
  State<ProductDetailPageForUsers> createState() =>
      _ProductDetailPageForUsersState();
}

class _ProductDetailPageForUsersState extends State<ProductDetailPageForUsers> {
  @override
  void initState() {
    super.initState();
  }

  void addToCart() {
    final cartService = Provider.of<CartService>(context, listen: false);
    cartService.addProduct(widget.product);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${widget.product['name']} a été ajouté au panier',
          style: TextStyle(letterSpacing: -1, fontSize: 12),
        ),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartService = Provider.of<CartService>(context);
    final cartItems = cartService.getCart();
    return Scaffold(
      body: Stack(children: [
        Image.memory(
          base64Decode(widget.product['photo_url']),
          width: double.maxFinite,
          height: MediaQuery.of(context).size.height * 0.5,
          fit: BoxFit.cover,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.amber.shade900,
                      borderRadius: BorderRadius.circular(10)),
                  child: Padding(
                    padding: const EdgeInsets.all(5.0),
                    child: Icon(
                      Icons.keyboard_arrow_left_outlined,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              Stack(
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CartPage(
                            token: widget.token,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                          color: Colors.amber.shade900,
                          borderRadius: BorderRadius.circular(10)),
                      child: Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: Icon(
                          Icons.shopping_cart_outlined,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 1, left: 20),
                    child: Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${cartService.getTotalQuantity()}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        DraggableScrollableSheet(
            initialChildSize: 0.61,
            minChildSize: 0.55,
            maxChildSize: 0.85,
            builder: (context, ScrollController scrollController) {
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.8),
                      spreadRadius: 2,
                      blurRadius: 3,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(
                        height: 10,
                      ),
                      Container(
                        height: 7,
                        width: 50,
                        decoration: BoxDecoration(
                            color: Colors.grey.shade400,
                            borderRadius: BorderRadius.circular(20)),
                      ),
                      const SizedBox(
                        height: 15,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 20,
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    SizedBox(
                                      width: MediaQuery.of(context).size.width *
                                          0.6,
                                      child: Text(
                                        widget.product['name'],
                                        style: TextStyle(
                                          fontSize: 16,
                                          letterSpacing: -1,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 3,
                                      ),
                                    ),
                                    Container(
                                      width: MediaQuery.of(context).size.width *
                                          0.25,
                                      decoration: BoxDecoration(
                                        color: Colors.amber.shade900,
                                        borderRadius: BorderRadius.circular(50),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Center(
                                          child: Text(
                                            '${widget.product['rayonName']}',
                                            style: TextStyle(
                                                fontSize: 12,
                                                letterSpacing: -1,
                                                color: Colors.white),
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 1,
                                          ),
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                                Text(
                                  '${widget.product['shopName']}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    letterSpacing: -1,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                                SizedBox(
                                  height: 10,
                                ),
                                Text(
                                  'Catégorie :  ${widget.product['categorieName']}',
                                  style: TextStyle(
                                      fontSize: 12, letterSpacing: -1),
                                ),
                                SizedBox(
                                  height: 10,
                                ),
                                widget.product['isSolde'] == 'oui'
                                    ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            decoration: BoxDecoration(
                                                color: Colors.amber.shade900,
                                                borderRadius:
                                                    BorderRadius.circular(20)),
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: 10, vertical: 3),
                                              child: Text(
                                                "En solde",
                                                style: TextStyle(
                                                    color: Colors.white,
                                                    letterSpacing: -1,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 12),
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            height: 15,
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                '${widget.product['price']} F CFA',
                                                style: TextStyle(
                                                  decoration: TextDecoration
                                                      .lineThrough,
                                                  fontSize: 14,
                                                  letterSpacing: -1,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.grey.shade700,
                                                ),
                                              ),
                                              Text(
                                                '${widget.product['newPrice']} F CFA',
                                                style: TextStyle(
                                                  fontSize: 20,
                                                  letterSpacing: -1,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.amber.shade900,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      )
                                    : Text(
                                        '${widget.product['price']} F CFA',
                                        style: TextStyle(
                                          fontSize: 20,
                                          letterSpacing: -1,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.amber.shade900,
                                        ),
                                      ),
                              ],
                            ),
                            SizedBox(height: 30),
                            Text(
                              'Description',
                              style: TextStyle(
                                fontSize: 15,
                                letterSpacing: -1,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Divider(
                              color: Colors.grey.shade300,
                              thickness: 1,
                            ),
                            SizedBox(height: 8),
                            Text(
                              widget.product['description'],
                              style: TextStyle(
                                  fontSize: 14,
                                  letterSpacing: -1,
                                  height: 1.5,
                                  color: Colors.grey.shade500),
                            ),
                            SizedBox(height: 50),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
      ]),
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        child: GestureDetector(
          onTap: addToCart,
          child: Container(
            width: double.maxFinite,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.amber.shade900,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                'Ajouter au panier',
                style: TextStyle(
                  color: Colors.white,
                  letterSpacing: -1,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

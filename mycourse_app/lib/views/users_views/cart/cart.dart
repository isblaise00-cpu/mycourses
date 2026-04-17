import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mycourse_app/services/cart_service.dart';
import 'package:mycourse_app/utils/constant.dart';
import 'package:mycourse_app/views/users_views/checkout_page/billing_data.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;


class CartPage extends StatefulWidget {
  final String token;
  const CartPage({super.key, required this.token});

  @override
  _CartPageState createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {

  double shopLat = 0.0;
  double shopLong = 0.0;
   
   Future<void> getShopPosition(int shopId) async {
  if (widget.token == null || widget.token!.isEmpty) {
    print("Aucun token fourni");
    return;
  }

  try {
    final url = Uri.parse('${ShopAuthConstants.uri}/position/$shopId');
    final response = await http.get(
      url,
      headers: {'Authorization': 'Bearer ${widget.token}'},
    ).timeout(const Duration(seconds: 10));  // Ajout d'un timeout

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true && data['position'] != null) {
        if (mounted) {
          setState(() {
            shopLat = data['position']['latitude']?.toDouble();
            shopLong = data['position']['longitude']?.toDouble();
          });
        }
      }
    } else if (response.statusCode == 404) {
      print('Position non trouvée');
    } else {
      print('Erreur serveur: ${response.statusCode}');
    }
  }  catch (e) {
    print('Erreur réseau: $e');
  }
}

Future<bool> sameShop(List cart) async {
  if (cart.isEmpty) return false;
  
  try {
    int firstShopId = cart[0]['shop_id'];
    if (firstShopId == null) return false;
    
    for (var product in cart) {
      if (product['shop_id'] != firstShopId) {
        return false;
      }
    }
    
    await getShopPosition(firstShopId);
    return true;
  } catch (e) {
    print('Erreur lors de la vérification du magasin: $e');
    return false;
  }
}

  @override
  Widget build(BuildContext context) {
    final cartService = Provider.of<CartService>(context);
    final cart = cartService.getCart();
    final total = cartService.getTotal();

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
              'Mon panier',
              style: TextStyle(
                  letterSpacing: -1, fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        backgroundColor: Colors.white,
      ),
      body: cart.isEmpty
          ? Center(
              child: Text(
                'Votre panier est vide',
                style: TextStyle(fontSize: 16, letterSpacing: -1),
              ),
            )
          : Column(
              children: [
                SizedBox(
                  height: 50,
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: cart.length,
                    itemBuilder: (context, index) {
                      var product = cart[index];
                      return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              color: Colors.grey.shade200,
                            ),
                            child: Padding(
                                padding: const EdgeInsets.symmetric(
                                     vertical: 5),
                                child: ListTile(
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.memory(
                                      base64Decode(product['photo_url']),
                                      width: 50,
                                      height: 50,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  title: Text(
                                    product['name'],
                                    style: TextStyle(
                                        letterSpacing: -1,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 17),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product['isSolde'] == 'oui' ?
                                        '${product['newPrice']} FCFA' :
                                        '${product['price']} FCFA',
                                          style: TextStyle(
                                              letterSpacing: -1, fontSize: 14),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis),
                                      Text('${product['shopName']}',
                                          style: TextStyle(
                                              letterSpacing: -1, fontSize: 12),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis),
                                    ],
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      GestureDetector(
                                          onTap: () {
                                            setState(
                                              () {
                                                if (product['quantity'] > 1) {
                                                  cartService
                                                      .updateProductQuantity(
                                                          product,
                                                          product['quantity'] -
                                                              1);
                                                } else {
                                                  cartService
                                                      .removeProduct(product);
                                                }
                                              },
                                            );
                                          },
                                          child: Container(
                                              decoration: BoxDecoration(
                                                  color: Colors.grey.shade700,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          10)),
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.all(2.0),
                                                child: Icon(
                                                  Icons.remove,
                                                  color: Colors.white,
                                                ),
                                              ))),
                                      SizedBox(
                                        width: 10,
                                      ),
                                      Text('${product['quantity']}',style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: -1
                                      ),),
                                        SizedBox(
                                        width: 10,
                                      ),
                                      GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              cartService.updateProductQuantity(
                                                  product,
                                                  product['quantity'] + 1);
                                            });
                                          },
                                          child: Container(
                                              decoration: BoxDecoration(
                                                  color: Colors.amber.shade900,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          10)),
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.all(2.0),
                                                child: Icon(
                                                  Icons.add,
                                                  color: Colors.white
                                                ),
                                              ))),
                                      SizedBox(
                                        width: 20,
                                      ),
                                      GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              cartService
                                                  .removeProduct(product);
                                            });
                                          },
                                          child: Container(
                                              decoration: BoxDecoration(
                                                  color: Colors.grey.shade700,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          10)),
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.all(3.0),
                                                child: Icon(
                                                  Icons.delete,
                                                  color: Colors.white,
                                                ),
                                              ))),
                                    ],
                                  ),
                                )),
                          ));
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total:',
                            style: TextStyle(fontSize: 17, letterSpacing: -1),
                          ),
                          Text(
                            '${total.toStringAsFixed(2)} FCFA',
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -1,
                                color: Colors.amber.shade900),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 10,
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: SizedBox(
                    height: 50,
                    width: 400,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber.shade900,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15.0),
                        ),
                      ),
                   onPressed: () async {  
  if (cart.isEmpty) {
    return;
  }

  final isSameShop = await sameShop(cart);  

  if (isSameShop) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckoutPage(
          shopId: cart[0]['shop_id'],
          total: total,
          token: widget.token,
          lat: shopLat, 
          long: shopLong,
        ),
      ),
    );
  } else {
    showUseSameShopProductsDialog(context);
  }
},
                      child: const Text(
                        "VALIDER MA COMMANDE",
                        style: TextStyle(
                            fontSize: 16.0,
                            color: Colors.white,
                            letterSpacing: -1),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

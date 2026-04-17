import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:mycourse_app/services/auth_service.dart';
import 'package:mycourse_app/utils/constant.dart';
import 'package:http/http.dart' as http;
import 'package:mycourse_app/views/users_views/authentification/loginUsers.dart';
import 'dart:convert';
import 'package:mycourse_app/views/users_views/product_detail/product_detail.dart';
import 'package:mycourse_app/views/visitor_views/product_view_visitor/product_view.dart';
import 'package:mycourse_app/views/visitor_views/product_detail/product_detail.dart';

class VisitorScreen extends StatefulWidget {
  const VisitorScreen({super.key});

  @override
  State<VisitorScreen> createState() => _VisitorScreenState();
}

class _VisitorScreenState extends State<VisitorScreen> {
  List<dynamic> latestShops = [];
  List<dynamic> listOfShops = [];
  List<dynamic> listOfProducts = [];
  bool isShopLoading = false;
  bool isProductLoading = false;

  @override
  void initState() {
    super.initState();
    fetchLatestShops();
    fetchAllShops();
    getAllProducts();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> fetchLatestShops() async {
setState(() {
      isShopLoading = true;
});

    final url = Uri.parse(
        '${ShopAuthConstants.uri}/latest'); // Mets l'URL de ton serveur

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body); // Décode la réponse JSON
        setState(() {
          latestShops =
              data['shops']; 
              isShopLoading = false;
        });
      } else {
  
        setState(() {
      isShopLoading = true;
});
      }
    } catch (e) {
      setState(() {
      isShopLoading = true;
});
    }
  }

  Future<void> fetchAllShops() async {
setState(() {
      isShopLoading = true;
});

    final url = Uri.parse(
        '${ShopAuthConstants.uri}/list/verified'); // Mets l'URL de ton serveur

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body); // Décode la réponse JSON
        setState(() {
          listOfShops =
              data['shops'];
              isShopLoading = false;
        });
      } else {
        print('Erreur : ${response.statusCode}');
        setState(() {
      isShopLoading = true;
});
      }
    } catch (e) {
      print('Erreur lors de l\'appel API store: $e');
      setState(() {
      isShopLoading = true;
});
    }
  }

  Future<void> getAllProducts() async {
setState(() {
      isProductLoading = true;
});

    final url = Uri.parse('${ProductConstants.uri}/products');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          listOfProducts = data;
          isProductLoading = false;
        });
      } else {
        print('Erreur : ${response.statusCode}');
        setState(() {
      isProductLoading = true;
});
      }
    } catch (e) {
      print('Erreur lors de l\'appel API produit: $e');
      setState(() {
      isProductLoading = true;
});
    }
  }

  Uint8List base64ToImage(String base64String) {
  if (base64String.contains(',')) {
    base64String = base64String.split(',')[1];
  }
  return base64Decode(base64String);
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
            child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.04,
                      ),
                      const SizedBox(height: 10),
                      Stack(children: [
                        Container(
                          height: 200,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: Colors.grey.shade800,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 85, left: 185),
                          child: Image.asset(
                            "asset/Nike Air Force 1_.png",
                            width: 250,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 20, left: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: () => Navigator.pop(context),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.amber.shade900,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(3.0),
                                        child: Icon(
                                          Icons.keyboard_arrow_left_outlined,
                                          size: 20,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  const Text(
                                    "Bienvenue,",
                                    style: TextStyle(
                                        letterSpacing: -1,
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "Veuillez créer un compte pour bénéficier \n d'une meillieur expérience",
                                style: TextStyle(
                                    fontSize: 13,
                                    letterSpacing: -0.5,
                                    color: Colors.grey.shade200),
                              ),
                              const SizedBox(height: 25),
                              GestureDetector(
                                  onTap: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => LoginUsers(),
                                        ),
                                      ),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.amber.shade900,
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.all(8.0),
                                      child: Text("Créer un compte",
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: -1,
                                            color: Colors.white,
                                          )),
                                    ),
                                  ))
                            ],
                          ),
                        ),
                      ]),
                      const SizedBox(height: 10),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Supermarché",
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: -1),
                              ),
                              GestureDetector(
                                  onTap: () {
                                    showModalBottomSheet(
                                        backgroundColor: Colors.white,
                                        context: context,
                                        shape: const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.only(
                                              topLeft: Radius.circular(15),
                                              topRight: Radius.circular(15)),
                                        ),
                                        builder: (BuildContext context) {
                                          return SizedBox(
                                              height: MediaQuery.of(context)
                                                      .size
                                                      .height *
                                                  0.8,
                                              child: Padding(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      vertical: 20,
                                                      horizontal: 15),
                                                  child: Column(children: [
                                                    Container(
                                                      height: 6,
                                                      width: 60,
                                                      decoration: BoxDecoration(
                                                          color: Colors.grey,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                                      20)),
                                                    ),
                                                    const SizedBox(
                                                      height: 30,
                                                    ),
                                                    Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          const Text(
                                                            "Supermarché",
                                                            style: TextStyle(
                                                                fontSize: 16,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                letterSpacing:
                                                                    -1),
                                                          ),
                                                          Divider(
                                                            color: Colors
                                                                .grey.shade600,
                                                            thickness: 0.5,
                                                            height: 3,
                                                          ),
                                                          const SizedBox(
                                                            height: 20,
                                                          ),

                                                          isShopLoading ? Center(child: CircularProgressIndicator(color: Colors.amber.shade900,)) :
                                                          listOfShops.isEmpty
                                                              ? Center(
                                                                  child: Text(
                                                                      'Aucun supermarché trouvé',
                                                                      style: TextStyle(fontSize: 14, letterSpacing: -1),),)
                                                              :
                                                          SizedBox(
                                                            height: MediaQuery.of(
                                                                        context)
                                                                    .size
                                                                    .height *
                                                                0.4,
                                                            child: ListView
                                                                .builder(
                                                              itemCount:
                                                                  listOfShops
                                                                      .length,
                                                              itemBuilder:
                                                                  (context,
                                                                      index) {
                                                                final listOf =
                                                                    listOfShops[
                                                                        index];
                                                                final logo =
                                                                    listOf['logo'];
                                                                return ListTile(
                                                                  onTap: () {
                                                                    Navigator.push(
                                                                        context,
                                                                        MaterialPageRoute(
                                                                            builder: (context) =>
                                                                                ProductViewVisitor(shop: listOf)));
                                                                  },
                                                                  leading: logo !=
                                                                          null
                                                                      ? ClipRRect(
                                                                          borderRadius: BorderRadius.circular(
                                                                              10),
                                                                          child: Image.memory(
                                                                             base64ToImage(logo),
                                                                              width:
                                                                                  90,
                                                                              height:
                                                                                  90,
                                                                              fit: BoxFit.cover,
                                                                              errorBuilder: (context, error, stackTrace) {
                                                                            print('Erreur de chargement image: $error'); // Log l'erreur
                                                                            return Container(
                                                                              child: Text('Erreur: $error'), // Affiche l'erreur à l'écran
                                                                            );
                                                                          }))
                                                                      : Image.asset(
                                                                          "asset/lebon.jpeg",
                                                                          width:
                                                                              90),
                                                                  title: Text(
                                                                    listOf['store_name'] ??
                                                                        "Nom inconnu",
                                                                    style: const TextStyle(
                                                                        fontSize:
                                                                            16,
                                                                        fontWeight:
                                                                            FontWeight
                                                                                .bold,
                                                                        letterSpacing:
                                                                            -1),
                                                                  ),
                                                                  subtitle:
                                                                      Text(
                                                                    listOf['adresse'] ??
                                                                        "Adresse inconnue",
                                                                    style:
                                                                        TextStyle(
                                                                      fontSize:
                                                                          13,
                                                                      color: Colors
                                                                          .grey
                                                                          .shade500,
                                                                      letterSpacing:
                                                                          -0.5,
                                                                    ),
                                                                  ),
                                                                );
                                                              },
                                                            ),
                                                          )
                                                        ])
                                                  ])));
                                        });
                                  },
                                  child: Row(
                                    children: [
                                      SizedBox(width: 5),
                                      Text(
                                        "voir plus",
                                        style: TextStyle(fontSize: 11, color: Colors.grey.shade600, letterSpacing: -1),
                                      ),
                                      SizedBox(
                                        width: 5,
                                      ),
                                      Icon(Icons.add_circle,
                                          color: Colors.amber.shade900),
                                      SizedBox(width: 5),
                                    ],
                                  )),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      isShopLoading ?Center(
                              child: CircularProgressIndicator(
                              color: Colors.amber.shade900,
                            )):
                      latestShops.isEmpty
                          ? Center(
                              child: Text('Aucun supermarché trouvé', style: TextStyle(fontSize: 14, letterSpacing: -1),),)
                          : SizedBox(
                              height: 160,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                   vertical: 5),
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: latestShops.length,
                                  itemBuilder: (context, index) {
                                    if (index < latestShops.length) {
                                      final shop = latestShops[index];
                                      final logoUrl = shop['logo'];
                                      return Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 5),
                                          child: GestureDetector(
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      ProductViewVisitor(
                                                          shop: shop),
                                                ),
                                              );
                                            },
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Container(
                                                    decoration: BoxDecoration(
                                                        color: Colors
                                                            .grey.shade100,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10)),
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              6),
                                                      child: ClipRRect(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(10),
                                                          child: logoUrl != null
                                                              ? Image.memory(
                                                                base64ToImage(
                                                                  logoUrl),
                                                                  width: 80,
                                                                  height: 80,
                                                                  fit: BoxFit
                                                                      .cover,
                                                                  errorBuilder: (context,
                                                                          error,
                                                                          stackTrace) =>
                                                                      const Icon(
                                                                          Icons
                                                                              .error))
                                                              : const Icon(Icons
                                                                  .image_not_supported)),
                                                    )),
                                                const SizedBox(height: 5),
                                                SizedBox(
                                                  width:
                                                      120, // Match the width of the image above
                                                  child: Text(
                                                    shop['store_name'] ??
                                                        'Nom inconnu',
                                                    style: const TextStyle(
                                                      letterSpacing: -1,
                                                    ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    maxLines: 1,
                                                  ),
                                                )
                                              ],
                                            ),
                                          ));
                                    } else {
                                      return SizedBox.shrink();
                                    }
                                  },
                                ),
                              )),
                      Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: const Text(
                              "Ajout recent",
                              style: TextStyle(
                                  fontSize: 16,
                                  letterSpacing: -1,
                                  fontWeight: FontWeight.bold),
                            ),
                          )),
                          isProductLoading ? Center(child: CircularProgressIndicator(color: Colors.amber.shade900,)) :
                      listOfProducts.isEmpty
                          ? Center(
                              child: Text('Aucun produit trouvé', style: TextStyle(fontSize: 14, letterSpacing: -1),),)
                          : SizedBox(
                              height: listOfProducts.length % 2 == 0
                                  ? (listOfProducts.length / 2) * 260
                                  : ((listOfProducts.length / 2) + 1) * 260,
                              child: GridView.count(
                                physics: NeverScrollableScrollPhysics(),
                                crossAxisCount: 2,
                                crossAxisSpacing: 15,
                                mainAxisSpacing: 10,
                                childAspectRatio: 0.85,
                                children: List.generate(listOfProducts.length,
                                    (index) {
                                  final product = listOfProducts[index];
                                  final productImage = product['photo_url'];
                                  return GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              ProductDetailPageForVisitor(
                                                  product: product),
                                        ),
                                      );
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10),
                                      child: Container(
                                          decoration: BoxDecoration(
                                              color: Colors.grey.shade200,
                                              borderRadius:
                                                  BorderRadius.circular(20)),
                                          child: Padding(
                                              padding:
                                                  const EdgeInsets.all(5.0),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Stack(
                                                    children : [ 
                                                      ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              20),
                                                      child: productImage !=
                                                              null // Utilisez la variable productImage que vous avez déjà définie
                                                          ? Image.memory(
                                                              base64Decode(
                                                                  productImage),
                                                              height: 120,
                                                              width:
                                                                  double.infinity,
                                                              fit: BoxFit.cover,
                                                              errorBuilder:
                                                                  (context, error,
                                                                      stackTrace) {
                                                                print(
                                                                    'Erreur de décodage: $error'); // Pour déboguer
                                                                return const Center(
                                                                  child: Icon(
                                                                    Icons
                                                                        .error_outline,
                                                                    size: 40,
                                                                    color: Colors
                                                                        .red,
                                                                  ),
                                                                );
                                                              },
                                                            )
                                                          : const Center(
                                                              child: Icon(
                                                                Icons
                                                                    .image_not_supported,
                                                                size: 40,
                                                                color:
                                                                    Colors.grey,
                                                              ),
                                                            ),
                                                    ),
   product['isSolde'] == 'oui' ? Positioned(
  right: 5,
  top: 5,
  child: Container(
  decoration: BoxDecoration(
    color: Colors.amber.shade900,
    borderRadius: BorderRadius.circular(20)
  ),
  child: Padding(padding: EdgeInsets.symmetric(horizontal: 10, vertical: 3),
  child: Text("En solde", style: TextStyle(color: Colors.white, letterSpacing: -1, fontWeight: FontWeight.bold, fontSize: 12),),),
)) : SizedBox()

                                                ]),
                                                  const SizedBox(
                                                    height: 10,
                                                  ),
                                                  Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 10),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          product['name'],
                                                          style:
                                                              const TextStyle(
                                                                  letterSpacing:
                                                                      -0.5,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  fontSize: 15),
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          maxLines: 1,
                                                        ),
                                                        Text(
                                                          product['shopName'],
                                                          style: TextStyle(
                                                              fontSize: 13,
                                                              letterSpacing:
                                                                  -0.5,
                                                              color: Colors.grey
                                                                  .shade600),
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          maxLines: 1,
                                                        ),
                                                        const SizedBox(
                                                          height: 5,
                                                        ),
                                                         product['isSolde'] == 'oui' ? 
                                                         Column(
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                             Text(
                                                          "${product['price']} F CFA",
                                                          style: const TextStyle(
                                                               fontSize: 10,
                                                               decoration: TextDecoration.lineThrough, ),
                                                               
                                                        ),
                                                         Text(
                                                          "${product['newPrice']} F CFA",
                                                          style: const TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold),
                                                        ),
                                                          ],
                                                         )
                                                       : Text(
                                                          "${product['price']} F CFA",
                                                          style: const TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold),
                                                        ),
                                                      ],
                                                    ),
                                                  )
                                                ],
                                              ))),
                                    ),
                                  );
                                }),
                              ),
                            ),
                    ]))));
  }
}

import 'package:flutter/material.dart';
// import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:mycourse_app/services/user_service.dart';
import 'package:mycourse_app/utils/constant.dart';
import 'package:mycourse_app/views/users_views/product_detail/product_detail.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ProductViewUsers extends StatefulWidget {
  const ProductViewUsers({super.key, required this.shop, required this.token});
  final Map<String, dynamic> shop;
  final String token;

  @override
  State<ProductViewUsers> createState() => _ProductViewUsersState();
}

class _ProductViewUsersState extends State<ProductViewUsers>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;
  bool isLoading = true;
  TextEditingController searchController = TextEditingController();
  String searchQuery = '';
  Map<String, List<dynamic>> allProducts = {};
  late Future<Map<String, List<dynamic>>> _productsByRayon;

  @override
  void initState() {
    super.initState();
    loadRayons();
    _productsByRayon = fetchProductsByRayon(widget.shop['id']);
    _initializeProducts();
  }

  void _initializeProducts() async {
    allProducts = await fetchProductsByRayon(widget.shop['id']);
  }

  Map<String, List<dynamic>> getFilteredProducts() {
    if (searchQuery.isEmpty) return allProducts;

    Map<String, List<dynamic>> filteredProducts = {};

    allProducts.forEach((rayonName, products) {
      filteredProducts[rayonName] = products.where((product) {
        final name = product['name'].toString().toLowerCase();
        final category = product['categorieName'].toString().toLowerCase();
        final query = searchQuery.toLowerCase();

        return name.contains(query) || category.contains(query);
      }).toList();
    });

    return filteredProducts;
  }

  Future<Map<String, List<dynamic>>> fetchProductsByRayon(int shopId) async {
    final response = await http
        .get(Uri.parse('${ProductConstants.uri}/products/shop/$shopId'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      List<dynamic> products = data;
      Map<String, List<dynamic>> productsByRayon = {};

      for (var product in products) {
        String rayonName = product['rayonName'];
        if (!productsByRayon.containsKey(rayonName)) {
          productsByRayon[rayonName] = [];
        }
        productsByRayon[rayonName]!.add(product);
      }
      print(productsByRayon);
      return productsByRayon;
    } else {
      throw Exception('Failed to load products');
    }
  }

  List<dynamic> rayons = [];
  Future<void> loadRayons() async {
    try {
      RayonService rayonService = RayonService();
      List<dynamic> data = await rayonService.fetchRayons(
          '${widget.shop['id']}'); // Remplacer par l'ID de magasin voulu
      setState(() {
        rayons = data;
        _tabController?.dispose();
        _tabController = TabController(length: rayons.length, vsync: this);
        isLoading = false;
      });
      debugPrint(rayons.toString());
    } catch (e) {
      debugPrint('Erreur lors de la récupération des rayons: $e');
      setState(() {
        isLoading = false; // Même si ça échoue, on met à jour l'état
      });
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return rayons.isNotEmpty
        ? DefaultTabController(
            length: rayons.length,
            child: Scaffold(
              backgroundColor: Colors.white,
              body: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(
                      height: 50,
                    ),
                    Row(children: [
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
                      SizedBox(
                        width: 15,
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.shop['store_name'],
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -1),
                          ),
                          const Text(
                            "Heureux de vous revoir chez nous",
                            style: TextStyle(fontSize: 14, letterSpacing: -1),
                          ),
                        ],
                      )
                    ]),
                    const SizedBox(
                      height: 20,
                    ),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.8,
                            child: TextFormField(
                              style: TextStyle(fontSize: 14, letterSpacing: -1),
                              controller: searchController,
                              onChanged: (value) {
                                setState(() {
                                  searchQuery = value;
                                });
                              },
                              decoration: InputDecoration(
                                  filled: true,
                                  prefixIcon: Icon(
                                    Icons.search,
                                    color: Colors.grey.shade500,
                                  ),
                                  contentPadding:
                                      EdgeInsets.symmetric(vertical: 10),
                                  labelText: "Rechercher ici ...",
                                  labelStyle: TextStyle(
                                    color: Colors.grey.shade500,
                                    letterSpacing: -0.5,
                                    fontSize: 14,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none,
                                  ),
                                  fillColor: Colors.grey.shade100),
                            ),
                          ),
                          Container(
                              decoration: BoxDecoration(
                                color: Colors.amber.shade900,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Icon(Icons.filter_list,
                                    color: Colors.white),
                              )),
                        ]),
                    const SizedBox(
                      height: 10,
                    ),
                    TabBar(
                      controller: _tabController,
                      isScrollable:
                          true, // Permet aux onglets de s'ajuster à leur contenu
                      indicatorSize: TabBarIndicatorSize.tab,
                      indicatorColor:
                          Colors.amber.shade900, // Couleur de l'indicateur
                      labelColor: Colors
                          .amber.shade900, // Couleur de l'onglet sélectionné
                      unselectedLabelColor: Colors.grey
                          .shade500, // Couleur des onglets non sélectionnés
                      unselectedLabelStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight
                              .w400), // Style des onglets non sélectionnés
                      labelStyle: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.bold),
                      tabs: rayons.map((rayon) {
                        return Tab(
                          child: Text(rayon[
                              'name']), // Le nom du rayon sera utilisé pour l'affichage
                        );
                      }).toList(),
                    ),
                    Expanded(
                      child: FutureBuilder<Map<String, List<dynamic>>>(
                        future: _productsByRayon,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return Center(child: CircularProgressIndicator());
                          }

                          if (snapshot.hasError) {
                            return Center(
                                child: Text('Erreur: ${snapshot.error}'));
                          }

                          allProducts = snapshot.data ?? {};
                          final filteredProducts = getFilteredProducts();

                          return TabBarView(
                            controller: _tabController,
                            children: rayons.map((rayon) {
                              final products =
                                  filteredProducts[rayon['name']] ?? [];

                              return products.isEmpty
                                  ? Center(
                                      child: Text(
                                      searchQuery.isEmpty
                                          ? 'Aucun produit dans ce rayon'
                                          : 'Aucun résultat trouvé',
                                      style: TextStyle(
                                          fontSize: 14, letterSpacing: -1),
                                    ))
                                  : GridView.count(
                                      physics: BouncingScrollPhysics(),
                                      crossAxisCount: 2,
                                      crossAxisSpacing: 15,
                                      mainAxisSpacing: 10,
                                      childAspectRatio: 0.85,
                                      children: List.generate(products.length,
                                          (index) {
                                        final product = products[index];
                                        print(product);
                                        final productImage = product[
                                            'photo_url']; // Default image if none provided
                                        return GestureDetector(
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    ProductDetailPageForUsers(
                                                  product: product,
                                                  token: widget.token,
                                                ),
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
                                                        BorderRadius.circular(
                                                            20)),
                                                child: Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            5.0),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Stack(children: [
                                                          ClipRRect(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        20),
                                                            child: productImage !=
                                                                    null // Utilisez la variable productImage que vous avez déjà définie
                                                                ? Image.memory(
                                                                    base64Decode(
                                                                        productImage),
                                                                    height: 120,
                                                                    width: double
                                                                        .infinity,
                                                                    fit: BoxFit
                                                                        .cover,
                                                                    errorBuilder:
                                                                        (context,
                                                                            error,
                                                                            stackTrace) {
                                                                      print(
                                                                          'Erreur de décodage: $error'); // Pour déboguer
                                                                      return const Center(
                                                                        child:
                                                                            Icon(
                                                                          Icons
                                                                              .error_outline,
                                                                          size:
                                                                              40,
                                                                          color:
                                                                              Colors.red,
                                                                        ),
                                                                      );
                                                                    },
                                                                  )
                                                                : const Center(
                                                                    child: Icon(
                                                                      Icons
                                                                          .image_not_supported,
                                                                      size: 40,
                                                                      color: Colors
                                                                          .grey,
                                                                    ),
                                                                  ),
                                                          ),
                                                          product['isSolde'] ==
                                                                  'oui'
                                                              ? Positioned(
                                                                  right: 5,
                                                                  top: 5,
                                                                  child:
                                                                      Container(
                                                                    decoration: BoxDecoration(
                                                                        color: Colors
                                                                            .amber
                                                                            .shade900,
                                                                        borderRadius:
                                                                            BorderRadius.circular(20)),
                                                                    child:
                                                                        Padding(
                                                                      padding: EdgeInsets.symmetric(
                                                                          horizontal:
                                                                              10,
                                                                          vertical:
                                                                              3),
                                                                      child:
                                                                          Text(
                                                                        "En solde",
                                                                        style: TextStyle(
                                                                            color: Colors
                                                                                .white,
                                                                            letterSpacing:
                                                                                -1,
                                                                            fontWeight:
                                                                                FontWeight.bold,
                                                                            fontSize: 12),
                                                                      ),
                                                                    ),
                                                                  ))
                                                              : SizedBox()
                                                        ]),
                                                        const SizedBox(
                                                          height: 10,
                                                        ),
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  horizontal:
                                                                      10),
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              Text(
                                                                product['name'],
                                                                style: const TextStyle(
                                                                    letterSpacing:
                                                                        -0.5,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                    fontSize:
                                                                        15),
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                                maxLines: 1,
                                                                textAlign:
                                                                    TextAlign
                                                                        .left,
                                                                softWrap: true,
                                                              ),
                                                              SizedBox(
                                                                  height: 2),
                                                              Text(
                                                                product[
                                                                    'categorieName'],
                                                                style: const TextStyle(
                                                                    letterSpacing:
                                                                        -0.5,
                                                                    fontSize:
                                                                        12),
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                                maxLines: 1,
                                                              ),
                                                              const SizedBox(
                                                                height: 5,
                                                              ),
                                                              product['isSolde'] ==
                                                                      'oui'
                                                                  ? Column(
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        Text(
                                                                          "${product['price']} F CFA",
                                                                          style:
                                                                              const TextStyle(
                                                                            fontSize:
                                                                                10,
                                                                            decoration:
                                                                                TextDecoration.lineThrough,
                                                                          ),
                                                                        ),
                                                                        Text(
                                                                          "${product['newPrice']} F CFA",
                                                                          style:
                                                                              const TextStyle(fontWeight: FontWeight.bold),
                                                                        ),
                                                                      ],
                                                                    )
                                                                  : Text(
                                                                      "${product['price']} F CFA",
                                                                      style: const TextStyle(
                                                                          fontWeight:
                                                                              FontWeight.bold),
                                                                    ),
                                                            ],
                                                          ),
                                                        )
                                                      ],
                                                    ))),
                                          ),
                                        );
                                      }),
                                    );
                            }).toList(),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ))
        : Scaffold(
            backgroundColor: Colors.white,
            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(
                      height: 50,
                    ),
                    Row(children: [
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
                      SizedBox(
                        width: 15,
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.shop['store_name'],
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -1),
                          ),
                          const Text(
                            "Heureux de vous revoir chez nous",
                            style: TextStyle(fontSize: 14, letterSpacing: -1),
                          ),
                        ],
                      )
                    ]),
                    const SizedBox(
                      height: 20,
                    ),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.8,
                            child: TextFormField(
                              obscureText: true,
                              decoration: InputDecoration(
                                  filled: true,
                                  prefixIcon: Icon(
                                    Icons.search,
                                    color: Colors.grey.shade500,
                                  ),
                                  contentPadding:
                                      EdgeInsets.symmetric(vertical: 10),
                                  labelText: "Rechercher ici ...",
                                  labelStyle: TextStyle(
                                    color: Colors.grey.shade500,
                                    letterSpacing: -0.5,
                                    fontSize: 14,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none,
                                  ),
                                  fillColor: Colors.grey.shade100),
                            ),
                          ),
                          Container(
                              decoration: BoxDecoration(
                                color: Colors.amber.shade900,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Icon(Icons.filter_list,
                                    color: Colors.white),
                              )),
                        ]),
                    const SizedBox(
                      height: 10,
                    ),
                    Expanded(
                      child: Center(
                        child: const Text(
                          'Aucun rayons pour le moment',
                          style: TextStyle(fontSize: 14, letterSpacing: -1),
                        ),
                      ),
                    ),
                  ]),
            ));
  }
}

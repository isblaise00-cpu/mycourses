import 'package:flutter/material.dart';

class CartService with ChangeNotifier {
  List<Map<String, dynamic>> _cart = [];

  void addProduct(Map<String, dynamic> product) {
    int index = _cart.indexWhere((item) => item['id'] == product['id']);
    if (index != -1) {
      _cart[index]['quantity'] += 1;
    } else {
      product['quantity'] = 1;
      _cart.add(product);
    }
    notifyListeners();
    print('Produit ajouté au panier: ${product['name']}');
  }

  void removeProduct(Map<String, dynamic> product) {
    _cart.removeWhere((item) => item['id'] == product['id']);
    notifyListeners();
    print('Produit supprimé du panier: ${product['name']}');
  }

  void updateProductQuantity(Map<String, dynamic> product, int quantity) {
    int index = _cart.indexWhere((item) => item['id'] == product['id']);
    if (index != -1) {
      _cart[index]['quantity'] = quantity;
      notifyListeners();
      print('Quantité mise à jour pour le produit: ${product['name']}');
    }
  }

  bool isProductInCart(Map<String, dynamic> product) {
    return _cart.any((item) => item['id'] == product['id']);
  }

double getTotal() {
  return _cart.fold(0, (total, item) {
    double price = item['isSolde'] == 'oui' && item['newPrice'] != null
        ? double.parse(item['newPrice'].toString())
        : double.parse(item['price'].toString());
    return total + (price * (item['quantity'] as int));
  });
}

  List<Map<String, dynamic>> getCart() {
    return _cart;
  }

    void clearCart() {
    _cart.clear(); 
    notifyListeners(); 
  }

    int getTotalQuantity() {
    return _cart.fold(0, (sum, item) => sum + (item['quantity'] as int));
  }
}
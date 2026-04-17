import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mycourses_admin_shop/utils/constants.dart';

class Order {
  final int id;
  final String ref;
  final double total;
  final String codeRetrait;
  final String adresse;
  final String livraison;
  final int shopId;
  final int deliverId;
  final int userId;
  final String createdAt;
  final String status;
  final int clientRetrievecode;
  final String deliveryAdress;
  final double clientLatitude;
  final double clientLongitude;
  final List<OrderProduct> products;

  Order({
    required this.id,
    required this.ref,
    required this.total,
    required this.codeRetrait,
    required this.adresse,
    required this.userId,
    required this.deliverId,
    required this.livraison,
    required this.shopId,
    required this.createdAt,
    required this.status,
    required this.clientRetrievecode,
    required this.products,
    required this.clientLatitude,
    required this.clientLongitude,
    required this.deliveryAdress,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    try {
      //  print('⌛ Début conversion Order: ${json['ref']}');

      // Conversion sécurisée du total
      double parseTotal(dynamic value) {
        if (value == null) return 0.0;
        if (value is num) return value.toDouble();
        if (value is String) {
          try {
            return double.parse(value);
          } catch (e) {
            print('⚠️ Erreur parsing total: $value');
            return 0.0;
          }
        }
        return 0.0;
      }

      return Order(
        id: json['id'] ?? 0,
        ref: json['ref']?.toString() ?? '',
        total: parseTotal(json['total']),
        codeRetrait: json['code_retrait']?.toString() ?? '',
        adresse: json['adresse']?.toString() ?? '',
        clientRetrievecode: json['client_code'] ?? 0,
        livraison: json['livraison']?.toString() ?? '',
        shopId: json['shop_id'] ?? 0,
        userId: json['users_id'] ?? 0,
        deliverId: json['livreur_id'] ?? 0,
        clientLatitude: (json['client_latitude'] is num)
            ? json['client_latitude'].toDouble()
            : double.tryParse(json['client_latitude']?.toString() ?? '0') ??
                  0.0,
        clientLongitude: (json['client_longitude'] is num)
            ? json['client_longitude'].toDouble()
            : double.tryParse(json['client_longitude']?.toString() ?? '0') ??
                  0.0,
        createdAt: json['created_at']?.toString() ?? '',
        status: json['status']?.toString() ?? '',
        deliveryAdress: json['delivery_adresse']?.toString() ?? '',
        products:
            (json['products'] as List?)
                ?.map((product) => OrderProduct.fromJson(product))
                .toList() ??
            [],
      );
    } catch (e, stackTrace) {
      print('❌ Erreur dans Order.fromJson: $e');
      print('📄 Stack trace: $stackTrace');
      print('🔍 JSON problématique: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ref': ref,
      'total': total,
      'code_retrait': codeRetrait,
      'adresse': adresse,
      'livraison': livraison,
      'shop_id': shopId,
      'created_at': createdAt,
      'status': status,
      'products': products.map((product) => product.toJson()).toList(),
    };
  }
}

class OrderProduct {
  final int id;
  final String name;
  final double price;
  final int rayonId;
  final int categorieId;
  final int nb;
  final int shopId;
  final String userName;
  final String rayon;
  final String categorie;
  final String photo;
  final String userPhone;
  final String userEmail;
  final String shopName;
  final String shopAdress;
  final String shopPhone;
  final double shopLatitude;
  final double shopLongitude;
  final String shopLogo;

  OrderProduct({
    required this.id,
    required this.name,
    required this.price,
    required this.rayonId,
    required this.categorieId,
    required this.nb,
    required this.shopId,
    required this.userName,
    required this.userPhone,
    required this.userEmail,
    required this.shopName,
    required this.shopPhone,
    required this.shopLatitude,
    required this.shopLongitude,
    required this.rayon,
    required this.categorie,
    required this.photo,
    required this.shopLogo,
    required this.shopAdress,
  });

  factory OrderProduct.fromJson(Map<String, dynamic> json) {
    try {
      return OrderProduct(
        id: json['id'] ?? 0,
        name: json['name']?.toString() ?? '',
        price: (json['price'] is num)
            ? json['price'].toDouble()
            : double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
        rayonId: json['rayon_id'] ?? 0,
        categorieId: json['categorie_id'] ?? 0,
        nb: json['nb'] ?? 0,
        shopId: json['shop_id'] ?? 0,
        userName: json['user_name']?.toString() ?? '',
        shopLogo: json['shop_logo']?.toString() ?? '',
        userPhone: json['user_phone']?.toString() ?? '',
        userEmail: json['user_email']?.toString() ?? '',
        shopName: json['shop_name']?.toString() ?? '',
        shopAdress: json['shop_address']?.toString() ?? '',
        shopPhone: json['shop_phone']?.toString() ?? '',
        rayon: json['rayon_name']?.toString() ?? '',
        categorie: json['categorie_name']?.toString() ?? '',
        photo: json['product_image']?.toString() ?? '',
        shopLatitude: (json['shop_latitude'] is num)
            ? json['shop_latitude'].toDouble()
            : double.tryParse(json['shop_latitude']?.toString() ?? '0') ?? 0.0,
        shopLongitude: (json['shop_longitude'] is num)
            ? json['shop_longitude'].toDouble()
            : double.tryParse(json['shop_longitude']?.toString() ?? '0') ?? 0.0,
      );
    } catch (e) {
      print('❌ Erreur dans OrderProduct.fromJson: $e');
      print('🔍 JSON problématique: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'rayon_id': rayonId,
      'categorie_id': categorieId,
      'nb': nb,
      'shop_id': shopId,
    };
  }
}

class OrderService {
  Future<List<Order>> getUserOrders(int userId) async {
    final String apiUrl = '${OrdersConstants.uri}/orders/user/$userId';
    print('🚀 Démarrage getUserOrders pour userId: $userId');

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
      );

      // print('📥 Réponse reçue avec status: ${response.statusCode}');
      // print('📦 Corps de la réponse: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('🔍 Data décodée: $data');

        if (data['success'] == true) {
          final ordersList = <Order>[];
          final orders = data['orders'] as List;

          print('📋 Nombre de commandes trouvées: ${orders.length}');

          for (var orderData in orders) {
            try {
              print('🔄 Traitement commande: ${orderData['ref']}');
              final order = Order.fromJson(orderData);
              ordersList.add(order);
            } catch (e) {
              print('⚠️ Erreur traitement commande: $e');
              print('⚠️ Données commande: $orderData');
            }
          }

          //  print('✅ ${ordersList.length} commandes traitées avec succès');
          return ordersList;
        } else {
          final message = data['message'] ?? 'Erreur inconnue';
          print('❌ Erreur API: $message');
          throw Exception(message);
        }
      } else {
        print('❌ Erreur HTTP: ${response.statusCode}');
        throw Exception('Erreur lors de la récupération des commandes');
      }
    } catch (e, stackTrace) {
      print('❌ Exception dans getUserOrders: $e');
      print('📄 Stack trace: $stackTrace');
      throw Exception('Erreur de connexion: $e');
    }
  }

  Future<List<Order>> getDeliverOrders(int userId) async {
    final String apiUrl = '${OrdersConstants.uri}/orders/deliver/$userId';
    print('🚀 Démarrage getUserOrders pour userId: $userId');

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
      );

      // print('📥 Réponse reçue avec status: ${response.statusCode}');
      // print('📦 Corps de la réponse: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('🔍 Data décodée: $data');

        if (data['success'] == true) {
          final ordersList = <Order>[];
          final orders = data['orders'] as List;

          // print('📋 Nombre de commandes trouvées: ${orders.length}');

          for (var orderData in orders) {
            try {
              print('🔄 Traitement commande: ${orderData['ref']}');
              final order = Order.fromJson(orderData);
              ordersList.add(order);
            } catch (e) {
              print('⚠️ Erreur traitement commande: $e');
              print('⚠️ Données commande: $orderData');
            }
          }

          //    print('✅ ${ordersList.length} commandes traitées avec succès');
          return ordersList;
        } else {
          final message = data['message'] ?? 'Erreur inconnue';
          print('❌ Erreur API: $message');
          throw Exception(message);
        }
      } else {
        print('❌ Erreur HTTP: ${response.statusCode}');
        throw Exception('Erreur lors de la récupération des commandes');
      }
    } catch (e, stackTrace) {
      print('❌ Exception dans getUserOrders: $e');
      print('📄 Stack trace: $stackTrace');
      throw Exception('Erreur de connexion: $e');
    }
  }

  Future<List<Order>> getDeliverEndOrdersDaily(int userId) async {
    final String apiUrl = '${OrdersConstants.uri}/orders/deliver/end/$userId';
    print('🚀 Démarrage getUserOrders pour userId: $userId');

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
      );

      // print('📥 Réponse reçue avec status: ${response.statusCode}');
      // print('📦 Corps de la réponse: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        //    print('🔍 Data décodée: $data');

        if (data['success'] == true) {
          final ordersList = <Order>[];
          final orders = data['orders'] as List;

          //     print('📋 Nombre de commandes trouvées: ${orders.length}');

          for (var orderData in orders) {
            try {
              print('🔄 Traitement commande: ${orderData['ref']}');
              final order = Order.fromJson(orderData);
              ordersList.add(order);
            } catch (e) {
              print('⚠️ Erreur traitement commande: $e');
              print('⚠️ Données commande: $orderData');
            }
          }

          //    print('✅ ${ordersList.length} commandes traitées avec succès');
          return ordersList;
        } else {
          final message = data['message'] ?? 'Erreur inconnue';
          print('❌ Erreur API: $message');
          throw Exception(message);
        }
      } else {
        print('❌ Erreur HTTP: ${response.statusCode}');
        throw Exception('Erreur lors de la récupération des commandes');
      }
    } catch (e, stackTrace) {
      print('❌ Exception dans getUserOrders: $e');
      print('📄 Stack trace: $stackTrace');
      throw Exception('Erreur de connexion: $e');
    }
  }

  Future<List<Order>> getDeliverEndOrdersAll(int userId) async {
    final String apiUrl =
        '${OrdersConstants.uri}/orders/deliver/end/all/$userId';
    print('🚀 Démarrage getUserOrders pour userId: $userId');

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
      );

      print('📥 Réponse reçue avec status: ${response.statusCode}');
      print('📦 Corps de la réponse: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('🔍 Data décodée: $data');

        if (data['success'] == true) {
          final ordersList = <Order>[];
          final orders = data['orders'] as List;

          print('📋 Nombre de commandes trouvées: ${orders.length}');

          for (var orderData in orders) {
            try {
              print('🔄 Traitement commande: ${orderData['ref']}');
              final order = Order.fromJson(orderData);
              ordersList.add(order);
            } catch (e) {
              print('⚠️ Erreur traitement commande: $e');
              print('⚠️ Données commande: $orderData');
            }
          }

          print('✅ ${ordersList.length} commandes traitées avec succès');
          return ordersList;
        } else {
          final message = data['message'] ?? 'Erreur inconnue';
          print('❌ Erreur API: $message');
          throw Exception(message);
        }
      } else {
        print('❌ Erreur HTTP: ${response.statusCode}');
        throw Exception('Erreur lors de la récupération des commandes');
      }
    } catch (e, stackTrace) {
      print('❌ Exception dans getUserOrders: $e');
      print('📄 Stack trace: $stackTrace');
      throw Exception('Erreur de connexion: $e');
    }
  }

  Future<Order> createOrder(
    Map<String, dynamic> orderData,
    BuildContext context,
    String token,
  ) async {
    if (orderData.isEmpty) {
      throw Exception('Order data cannot be null');
    }

    final String apiUrl = '${OrdersConstants.uri}/new/orders';
    print('🚀 Démarrage createOrder avec: $orderData');

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(orderData),
      );

      print('📥 Réponse reçue avec status: ${response.statusCode}');
      print('📦 Corps de la réponse: ${response.body}');

      if (response.statusCode == 200) {
        print('✅ Commande créée avec succès');
        final data = json.decode(response.body);
        showSuccessOrderDialog(context, token);
        return Order.fromJson(data);
      } else {
        print('❌ Erreur HTTP: ${response.statusCode}');
        throw Exception(
          'Erreur lors de la création de la commande (${response.statusCode})',
        );
      }
    } catch (e, stackTrace) {
      print('❌ Exception dans createOrder: $e');
      print('📄 Stack trace: $stackTrace');
      throw Exception('Erreur de connexion: $e');
    }
  }

  Future<Order> getOrderById(String orderId) async {
    if (orderId.isEmpty) {
      throw Exception('L\'identifiant de commande ne peut pas être vide');
    }

    final String apiUrl = '${OrdersConstants.uri}/orders/$orderId';
    print('🚀 Démarrage getOrderById avec ID: $orderId');

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
      );

      print('📥 Réponse reçue avec status: ${response.statusCode}');
      print('📦 Corps de la réponse: ${response.body}');

      if (response.statusCode == 200) {
        print('✅ Détails de la commande récupérés avec succès');
        final data = json.decode(response.body);
        return Order.fromJson(data);
      } else {
        print('❌ Erreur HTTP: ${response.statusCode}');
        throw Exception(
          'Erreur lors de la récupération de la commande (${response.statusCode})',
        );
      }
    } catch (e, stackTrace) {
      print('❌ Exception dans getOrderById: $e');
      print('📄 Stack trace: $stackTrace');
      throw Exception('Erreur de connexion: $e');
    }
  }

  Future<int?> getClientRetrieveCode(int orderId) async {
    final String apiUrl = '${OrdersConstants.uri}/clientRetrivecode/$orderId';

    print('🚀 Récupération du code client pour la commande: $orderId');

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
      );

      print('📥 Réponse reçue avec status: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('✅ Code client récupéré avec succès');
        final data = json.decode(response.body);

        if (data['success'] == true && data['clientCode'] != null) {
          // Conversion en entier
          return int.parse(data['clientCode'].toString());
        } else {
          print('⚠️ Succès mais code client non disponible');
          return null;
        }
      } else {
        print('❌ Erreur HTTP: ${response.statusCode}');
        throw Exception(
          'Erreur lors de la récupération du code client (${response.statusCode})',
        );
      }
    } catch (e) {
      print('❌ Exception dans getClientRetrieveCode: $e');
      throw Exception('Erreur de connexion: $e');
    }
  }

  Future<bool> acceptOrder(int orderId) async {
    try {
      final response = await http.post(
        Uri.parse('${OrdersConstants.uri}/order/accepted'),
        headers: <String, String>{'Content-Type': 'application/json'},
        body: jsonEncode({'orderId': orderId}),
      );

      if (response.statusCode == 200) {
        // La commande a été acceptée et le client a été notifié via Socket.IO
        return true;
      } else {
        print('Erreur lors de l\'acceptation de la commande: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Exception lors de l\'acceptation de la commande: $e');
      return false;
    }
  }

  Future<bool> rejectOrder(int orderId) async {
    try {
      final response = await http.post(
        Uri.parse('${OrdersConstants.uri}/order/reject'),
        headers: <String, String>{'Content-Type': 'application/json'},
        body: jsonEncode({'orderId': orderId}),
      );

      if (response.statusCode == 200) {
        // La commande a été acceptée et le client a été notifié via Socket.IO
        return true;
      } else {
        print('Erreur lors du rejet de la commande: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Exception lors du rejet de la commande: $e');
      return false;
    }
  }
}

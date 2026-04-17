import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

// Modèle simple pour la réponse
class YengaPayResponse {
  final String id;
  final String checkoutPageUrlWithPaymentToken;
  final String transactionStatus;
  final double paymentAmount;
  final double paymentFees;
  final String currency;

  YengaPayResponse({
    required this.id,
    required this.checkoutPageUrlWithPaymentToken,
    required this.transactionStatus,
    required this.paymentAmount,
    required this.paymentFees,
    required this.currency,
  });

  factory YengaPayResponse.fromJson(Map<String, dynamic> json) {
    return YengaPayResponse(
      id: json['id'],
      checkoutPageUrlWithPaymentToken: json['checkoutPageUrlWithPaymentToken'],
      transactionStatus: json['transactionStatus'],
      paymentAmount: json['paymentAmount'].toDouble(),
      paymentFees: json['paymentFees'].toDouble(),
      currency: json['currency'],
    );
  }
}

class YengaPayService {
  final String apiKey;
  
  YengaPayService({required this.apiKey});

  Future<YengaPayResponse> createPayment({
    required String organizationId,
    required String projectId,
    required double amount,
    required String reference,
    required List<Map<String, dynamic>> articles,
  }) async {
    final url = 'https://api.yengapay.com/api/v1/groups/$organizationId/payment-intent/$projectId';
    
    final payload = {
      "paymentAmount": amount,
      "reference": reference,
      "articles": articles
    };

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'x-api-key': apiKey,
        },
        body: jsonEncode(payload),
      );
      
      final responseData = jsonDecode(response.body);
      print ("response data : $responseData");
      return YengaPayResponse.fromJson(responseData);
    } catch (e) {
      throw Exception('Erreur de paiement: $e');
    }
  }
}
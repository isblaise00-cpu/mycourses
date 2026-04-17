import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';

import 'package:mycourses_delivere/utils/constants.dart';

class DeliveryService {
  Future<Map<String, dynamic>> createDelivererAccount({
    required BuildContext context,
    required String name,
    required String email,
    required String password,
    required String phone,
    required String adresse,
    required int age,
    required File photo,
    required String type,
    required String model,
    required File cnib,
    required String status,
    required File carteGrise,
    required File engin,
    required String disponibilite,
  }) async {
    var uri = Uri.parse('${DeliveryConstants.uri}/add');
    var request = http.MultipartRequest('POST', uri);

    // Ajout des champs texte
    request.fields['name'] = name;
    request.fields['email'] = email;
    request.fields['password'] = password;
    request.fields['phone'] = phone;
    request.fields['adresse'] = adresse;
    request.fields['age'] = age.toString();
    request.fields['type'] = type;
    request.fields['model'] = model;
    request.fields['status'] = status;
    request.fields['disponibilite'] = disponibilite.toString();

    // Ajout des fichiers
    request.files
        .add(await http.MultipartFile.fromPath('photoPath', photo.path));
    request.files.add(await http.MultipartFile.fromPath('cnibPath', cnib.path));
    request.files.add(
        await http.MultipartFile.fromPath('carteGrisePath', carteGrise.path));
    request.files
        .add(await http.MultipartFile.fromPath('enginPath', engin.path));

    try {
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201) {
        var responseData = json.decode(response.body);
        print(responseData);
        if (context.mounted) {
          showSuccessDialog(context);
        }
        return responseData; // Retourner les données de réponse
      } else if (response.statusCode == 409) {
        if (context.mounted) {
          showUsedEmailDialog(context);
        }
        throw Exception('Un livreur avec cette adresse email existe déjà');
      } else {
        if (context.mounted) {
          showUsedErrorDialog(context);
        }
        throw Exception('Erreur lors de la création du compte');
      }
    } catch (e) {
      if (context.mounted) {
        showUsedErrorDialog(context);
      }

      print('Erreur lors de la création du compte: $e');
      throw Exception('Erreur lors de la création du compte: $e');
    }
  }
}

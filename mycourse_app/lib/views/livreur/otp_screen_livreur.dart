import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mycourse_app/utils/constant.dart';

import 'package:otp_timer_button/otp_timer_button.dart';
import 'package:path/path.dart';

class OtpLivreurscreen extends StatefulWidget {
  const OtpLivreurscreen(
      {super.key,
      required this.otp,
      required this.email,
      required this.password,
      required this.phone,
      required this.age,
      required this.pprofil,
      required this.cnib,
      required this.cartegrise,
      required this.engin,
       required this.model,
      required this.type,
required this.name,
      required this.adresse});
  final String otp;
  final String email;
  final String password;
  final String name;
  final String age;
  final String phone;
  final String adresse;
  final String model;
  final String type;
  final File? pprofil;
  final File? cnib;
  final File? cartegrise;
  final File? engin;

  @override
  State<OtpLivreurscreen> createState() => _OtpLivreurscreenState();
}

class _OtpLivreurscreenState extends State<OtpLivreurscreen> {
  var otpCode = "";
  bool _isLoading = false;
  bool _isResending = false;

Future<void> createAccount(BuildContext context) async {
   
      try {
        var request = http.MultipartRequest(
          'POST',
          Uri.parse('${DeliveryConstants.uri}/add'),
        );

        // Ajouter les champs utilisateur
        request.fields['name'] = widget.name;
        request.fields['email'] = widget.email;
        request.fields['password'] = widget.password;
        request.fields['phone'] = widget.phone;
        request.fields['adresse'] = widget.adresse;
        request.fields['age'] = widget.age;
        request.fields['type'] = widget.type;
        request.fields['modele'] = widget.model;
        request.fields['statut'] = 'non-verifier';
        request.fields['disponibilite'] = 'inactif';
        if (widget.pprofil != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'profilPhoto',
              widget.pprofil!.path,
              filename: basename(widget.pprofil!.path),
            ),
          );
        }

        if (widget.cnib != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'cnibPhoto',
              widget.cnib !.path,
              filename: basename(widget.cnib !.path),
            ),
          );
        }

        if (widget.cartegrise != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'cartegrisePhoto',
              widget.cartegrise !.path,
              filename: basename(widget.cartegrise !.path),
            ),
          );
        }

        if (widget.engin != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'enginPhoto',
              widget.engin!.path,
              filename: basename(widget.engin!.path),
            ),
          );
        }

        // Envoyer la requête
        var response = await request.send();

        if (response.statusCode == 201) {
           sendEmail(context, widget.email, 'VOTRE COMPTE A ETE CREER AVEC SUCCESS', 'Nous avons bien reçu votre demande de création de compte livreur. Votre compte est en cours de validation et nous vous tiendrons informé par e-mail une fois que tout sera confirmé. Si vous avez des questions ou des préoccupations, n’hésitez pas à nous contacter via notre numéro d\’assistance au +226 07 01 07 01. Merci d\'avoir choisi notre plateforme. Cordialement,');
          if (mounted) {
            showSuccessShopDialog(context);
          }
          setState(() {
            _isLoading = false;
          });
        } else if (response.statusCode == 409) {
          final responseBody = await response.stream.bytesToString();
          print(responseBody);
          if (mounted) {
            showUsedEmailDialog(context);
          }
          setState(() {
            _isLoading = false;
          });
        } else {
          if (mounted) {
            showUsedErrorDialog(context);
          }
          setState(() {
            _isLoading = false;
          });
        }
      } catch (e) {
        print(e);
      }
    
  }
  
  

  Future<void> sendEmail(BuildContext context, String to, String subject, String message) async {
  final String url = '${EmailConstatnts.uri}/send/email';  // Remplacez par l'URL de votre serveur

 setState(() => _isResending = true);

  final Map<String, String> emailData = {
    'to': to,
    'subject': subject,
    'message': message,
  };

  try {
    // Envoi de la requête POST
    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
      },
      body: json.encode(emailData),  // On encode les données en JSON
    );

    if (response.statusCode == 200) {
      print('Email envoyé avec succès!');
      final responseData = json.decode(response.body);
     setState(() => _isResending = false);
      print('Message ID: ${responseData['messageId']}');
    } else {
      print('Erreur lors de l\'envoi de l\'email: ${response.statusCode}');
    }
  } catch (e) {
    print('Erreur: $e');
  }
  }

  void smsVerification(BuildContext context) async {
    setState(() {
      _isLoading = true;
    });

    if (otpCode.length < 6) {
      showShopAllFormRequiredDialog(context);
      setState(() {
        _isLoading = false;
      });
      return;
    }

    if (otpCode == widget.otp) {
      createAccount(context);
      setState(() {
        _isLoading = false;
      });
    } else {
      showBadOTPDialog(context);
      setState(() {
        _isLoading = false;
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 35),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.amber.shade900,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Icon(
                      Iconsax.arrow_left,
                      size: 20,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 40,
              ),
              Center(
                  child: Image.asset(
                "asset/otp.jpg",
                height: 250,
              )),
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.05,
              ),
              Text(
                "Vérifions votre adresse e-mail",
                style: TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    letterSpacing: -1,
                    fontWeight: FontWeight.w800),
              ),
              const SizedBox(
                height: 4,
              ),
              Text(
                "Entrer le code a 6-chiffres que vous aviez reçu sur votre adresse e-mail : ",
                style: TextStyle(
                  color: Colors.grey.shade700,
                  letterSpacing: -1,
                  fontSize: 14,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    widget.email,
                    style: TextStyle(
                        color: Colors.grey.shade900,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        letterSpacing: -0.5),
                  ),
                  const SizedBox(
                    width: 8,
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text(
                      "Modiifer",
                      style: TextStyle(
                          color: Colors.amber.shade900,
                          fontSize: 14,
                          letterSpacing: -0.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 30,
              ),
              OtpTextField(
                numberOfFields: 6,
                focusedBorderColor: Colors.amber.shade900,
                textStyle: TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.bold),
                showFieldAsBox: false,
                borderWidth: 1.0,
                onSubmit: (String verificationCode) {
                  setState(() => otpCode = verificationCode);
                 
                },
              ),
              const SizedBox(
                height: 40,
              ),
              SizedBox(
                height: 50,
                width: MediaQuery.of(context).size.width,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber.shade900,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.0),
                    ),
                  ),
                  onPressed: _isLoading ? null : () => smsVerification(context),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          "VALIDER MON COMPTE",
                          style: TextStyle(
                              fontSize: 16.0,
                              color: Colors.white,
                              letterSpacing: -1),
                        ),
                ),
              ),
              OtpTimerButton(
                height: 60,
                onPressed:  _isResending
                    ? null
                    : () {
                        sendEmail(
                          context,
                          widget.email,
                          'VERIFICATION DE VOTRE ADRESSE EMAIL',
                          'Votre code de vérification est: ${widget.otp}',
                        );
                      },
                text: const Text(
                  'Renvoyer le code',
                  style: TextStyle(fontSize: 14, letterSpacing: -1),
                ),
                buttonType: ButtonType.text_button,
                backgroundColor: Colors.black,
                duration: 60,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

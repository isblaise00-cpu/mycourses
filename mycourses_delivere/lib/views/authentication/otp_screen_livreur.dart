import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:lottie/lottie.dart';
import 'package:mycourses_delivere/utils/constants.dart';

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

class _OtpLivreurscreenState extends State<OtpLivreurscreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  var otpCode = "";
  bool _isLoading = false;
  bool _isResending = false;

  Future<void> createAccount(BuildContext context) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${DeliveryConstants.uri}/create-account'),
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
            widget.cnib!.path,
            filename: basename(widget.cnib!.path),
          ),
        );
      }

      if (widget.cartegrise != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'cartegrisePhoto',
            widget.cartegrise!.path,
            filename: basename(widget.cartegrise!.path),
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
        setState(() {
          _isLoading = false;
        });
        if (mounted) {
          showSuccessDialog(context);
        }
      } else if (response.statusCode == 409) {
        showUsedErrorDialog(context);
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

  Future<void> sendEmail(
      BuildContext context, String to, String subject, String message) async {
    final String url =
        '${EmailConstatnts.uri}/send/email'; // Remplacez par l'URL de votre serveur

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
        body: json.encode(emailData), // On encode les données en JSON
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
  void initState() {
    super.initState();
    _anim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000));
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light
        .copyWith(statusBarColor: Colors.transparent));

    return Scaffold(
        backgroundColor: Colors.black,
        body: Stack(children: [
          // Dégradé animé Amber 900 → Noir
          AnimatedBuilder(
              animation: _anim,
              builder: (_, __) => Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color.fromARGB(255, 105, 105, 105),
                          const Color.fromARGB(255, 44, 40, 37),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0, .75],
                      ),
                    ),
                  )),

          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 40,
                    ),
                    Center(
                        child: LottieBuilder.asset(
                      "assets/animations/Login verification.json",
                      height: 250,
                    )),
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.05,
                    ),
                    Text(
                      "Vérifions votre numéro de téléphone",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          letterSpacing: -0.5,
                          fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(
                      height: 4,
                    ),
                    Text(
                      "Entrer le code a 6-chiffres que vous aviez reçu sur votre numéro de téléphone : ",
                      style: TextStyle(
                        color: Colors.white70,
                        letterSpacing: -0.5,
                        fontSize: 14,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          widget.phone,
                          style: TextStyle(
                              color: Colors.white,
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
                          color: Colors.white,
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
                        onPressed:
                            _isLoading ? null : () => smsVerification(context),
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
                      onPressed: _isResending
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
                        style: TextStyle(
                            fontSize: 14,
                            letterSpacing: -0.5,
                            color: Colors.white),
                      ),
                      buttonType: ButtonType.text_button,
                      backgroundColor: Colors.black,
                      duration: 60,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ]));
  }
}

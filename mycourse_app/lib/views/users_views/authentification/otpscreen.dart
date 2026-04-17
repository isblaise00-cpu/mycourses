import 'package:flutter/material.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mycourse_app/services/auth_service.dart';
import 'package:mycourse_app/utils/constant.dart';
import 'package:otp_timer_button/otp_timer_button.dart';

class Otpscreen extends StatefulWidget {
  const Otpscreen(
      {super.key,
      required this.otp,
      required this.email,
      required this.password,
      required this.phone,
      required this.name,
      required this.adresse});
  final String otp;
  final String email;
  final String password;
  final String phone;
  final String name;
  final String adresse;

  @override
  State<Otpscreen> createState() => _OtpscreenState();
}

class _OtpscreenState extends State<Otpscreen> {
  var otpCode = "";
  bool _isLoading = false;
  bool _isResending = false;

  final AuthService authService = AuthService();

  Future<void> _signUp() async {
    setState(() {
      _isLoading = true;
    });

    final name = widget.name;
    final email = widget.email;
    final adresse = widget.adresse;
    final phone = widget.phone;
    final password = widget.password;

    authService.registerUser(context, name, email, adresse, phone, password);
    
    setState(() {
      _isLoading = false;
    });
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
  }}

  void smsVerification() async {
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
      _signUp();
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
      body: Padding(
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
                onPressed: _isLoading ? null : smsVerification,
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
    );
  }
}

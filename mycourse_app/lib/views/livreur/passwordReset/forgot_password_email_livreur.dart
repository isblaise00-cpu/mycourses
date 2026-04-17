import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:mycourse_app/utils/constant.dart';
import 'package:mycourse_app/views/livreur/passwordReset/forgot_password_otp_livreur.dart';

class ForgotPasswordEmailDelivere extends StatefulWidget {
  const ForgotPasswordEmailDelivere({super.key});

  @override
  State<ForgotPasswordEmailDelivere> createState() =>
      _ForgotPasswordEmailDelivereState();
}

class _ForgotPasswordEmailDelivereState
    extends State<ForgotPasswordEmailDelivere> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = false;

  Future<void> _sendOtpEmail() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse('${DeliveryConstants.uri}/password/reset/request'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': _emailController.text}),
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        showResetCodeSentDialog(context, () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  ForgotPasswordOtpDelivere(email: _emailController.text),
            ),
          );
        });
      } else if (response.statusCode == 404) {
        showEmailNotFoundDialog(context);
      } else {
        showUsedNetworkDialog(context);
      }
    } catch (e) {
      if (mounted) showUsedNetworkDialog(context);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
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
              const SizedBox(height: 50),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.amber.shade900,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(5.0),
                    child: Icon(
                      Icons.keyboard_arrow_left_outlined,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Réinitialiser le mot de passe (Livreur)",
                style: TextStyle(
                  fontSize: 20.0,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -1,
                ),
              ),
              const Text(
                "Saisissez votre e-mail pour recevoir un code de vérification",
                style: TextStyle(
                  letterSpacing: -1,
                  fontSize: 14.0,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 40),
              Form(
                key: _formKey,
                child: TextFormField(
                  style: const TextStyle(letterSpacing: -1, fontSize: 14),
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    prefixIcon: Icon(
                      Iconsax.sms,
                      color: Colors.grey.shade500,
                    ),
                    labelText: "E-mail",
                    labelStyle: TextStyle(
                      color: Colors.grey.shade500,
                      letterSpacing: -1,
                      fontSize: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    fillColor: Colors.grey.shade100,
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer un email';
                    } else if (!RegExp(r'^[^@]+@[^@]+\.[^@]+')
                        .hasMatch(value)) {
                      return 'Entrez un email valide';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                height: 50,
                width: 400,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber.shade900,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.0),
                    ),
                  ),
                  onPressed: _isLoading ? null : _sendOtpEmail,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                      : const Text(
                          "ENVOYER LE CODE",
                          style: TextStyle(
                            fontSize: 16.0,
                            color: Colors.white,
                            letterSpacing: -1,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

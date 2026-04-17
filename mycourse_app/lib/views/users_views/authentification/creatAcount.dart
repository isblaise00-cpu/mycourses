import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mycourse_app/utils/constant.dart';
import 'package:mycourse_app/views/users_views/authentification/loginUsers.dart';
import 'package:mycourse_app/views/users_views/authentification/otpscreen.dart';
import 'package:otp/otp.dart';

class Creatacount extends StatefulWidget {
  const Creatacount({super.key});

  @override
  CreatacountState createState() => CreatacountState();
}

class CreatacountState extends State<Creatacount> {
  final _formKeyCreate = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _passwordVisible = false;

  bool _isLoading = false;

  var otpCode = "";

  final String otp = OTP.generateTOTPCodeString(
    'JBSWY3DPEHPK3PXP',
    DateTime.now().millisecondsSinceEpoch,
    length: 6,
    interval: 60,
    algorithm: Algorithm.SHA1,
  );

  Future<void> sendEmail(
      BuildContext context, String to, String subject, String message) async {
    final String url =
        '${EmailConstatnts.uri}/send/email'; // Remplacez par l'URL de votre serveur

    setState(() {
      _isLoading = true;
    });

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
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => Otpscreen(
                otp: otp,
                adresse: _addressController.text,
                email: _emailController.text,
                name: _nameController.text,
                password: _passwordController.text,
                phone: _phoneController.text),
          ),
        );
        setState(() {
          _isLoading = false;
        });
        print('Message ID: ${responseData['messageId']}');
      } else {
        showBadEmailProvide(context);
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      showUsedNetworkDialog(context);
      setState(() {
        _isLoading = false;
      });
    }
  }

  void validateAndSendEmail() {
    if (_formKeyCreate.currentState!.validate()) {
      sendEmail(
          context,
          _emailController.text,
          'VERIFICATION DE VOTRE ADRESSE EMAIL',
          'Bienvenue sur MyCourse, votre code de vérification est : $otp');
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
              const SizedBox(
                height: 50,
              ),
              const Text(
                "Vous êtes chez vous !",
                style: TextStyle(
                  fontSize: 20.0,
                  letterSpacing: -1.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                "Créer votre compte pour une expérience fluide\n rien que pour vous !",
                style: TextStyle(
                  fontSize: 14.0,
                  letterSpacing: -1,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 40),
              Form(
                key: _formKeyCreate,
                child: Column(
                  children: [
                    TextFormField(
                      style: const TextStyle(letterSpacing: -1, fontSize: 14),
                      controller: _nameController,
                      keyboardType: TextInputType.text,
                      decoration: InputDecoration(
                          filled: true,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 10),
                          prefixIcon: Icon(
                            Iconsax.user,
                            color: Colors.grey.shade500,
                          ),
                          labelText: "Nom & Prénom(s)",
                          labelStyle: TextStyle(
                              color: Colors.grey.shade500,
                              letterSpacing: -1,
                              fontSize: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                          fillColor: Colors.grey.shade100),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez entrer votre nom & prénom';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      style: const TextStyle(letterSpacing: -1, fontSize: 14),
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                          filled: true,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 10),
                          prefixIcon: Icon(
                            Iconsax.sms,
                            color: Colors.grey.shade500,
                          ),
                          labelText: "E-mail",
                          labelStyle: TextStyle(
                              color: Colors.grey.shade500,
                              letterSpacing: -1,
                              fontSize: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                          fillColor: Colors.grey.shade100),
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
                    const SizedBox(height: 15),
                    TextFormField(
                      style: const TextStyle(letterSpacing: -1, fontSize: 14),
                      controller: _addressController,
                      keyboardType: TextInputType.text,
                      decoration: InputDecoration(
                          filled: true,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 10),
                          prefixIcon: Icon(
                            Iconsax.map,
                            color: Colors.grey.shade500,
                          ),
                          labelText: "Adresse",
                          labelStyle: TextStyle(
                              color: Colors.grey.shade500,
                              letterSpacing: -1,
                              fontSize: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                          fillColor: Colors.grey.shade100),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez entrer votre adresse';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      style: const TextStyle(letterSpacing: -1, fontSize: 14),
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                          filled: true,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 10),
                          prefixIcon: Icon(
                            Iconsax.call,
                            color: Colors.grey.shade500,
                          ),
                          labelText: "Numéro de téléphone",
                          labelStyle: TextStyle(
                              color: Colors.grey.shade500,
                              letterSpacing: -1,
                              fontSize: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                          fillColor: Colors.grey.shade100),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez entrer votre numéro';
                        } else if (value.length < 8) {
                          return 'Entez un numéro de téléphone valide';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      style: const TextStyle(letterSpacing: -1, fontSize: 14),
                      controller: _passwordController,
                      obscureText: !_passwordVisible,
                      decoration: InputDecoration(
                          filled: true,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 10),
                          prefixIcon: Icon(
                            Iconsax.lock,
                            color: Colors.grey.shade500,
                          ),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                                () => _passwordVisible = !_passwordVisible),
                            icon: Icon(
                              _passwordVisible
                                  ? Iconsax.eye
                                  : Iconsax.eye_slash,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          labelText: "Mot de passe",
                          labelStyle: TextStyle(
                              color: Colors.grey.shade500,
                              letterSpacing: -1,
                              fontSize: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                          fillColor: Colors.grey.shade100),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez entrer un mot de passe';
                        } else if (value.length < 6) {
                          return 'Le mot de passe doit contenir au moins 6 caractères';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 50),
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
                  onPressed: validateAndSendEmail,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          "CREER MON COMPTE",
                          style: TextStyle(
                              fontSize: 16.0,
                              color: Colors.white,
                              letterSpacing: -1),
                        ),
                ),
              ),
              const SizedBox(
                height: 15,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("J'ai déjà un compte ! ",
                      style: TextStyle(letterSpacing: -1)),
                  const SizedBox(
                    width: 10,
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginUsers(),
                        ),
                      );
                    },
                    child: const Text(
                      "Me connecter",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        letterSpacing: -1,
                      ),
                    ),
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}

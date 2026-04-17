import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:mime/mime.dart';
import 'package:mycourse_app/components/select_position.dart';
import 'dart:convert';
import 'package:mycourse_app/utils/constant.dart';
import 'package:mycourse_app/views/Store/login_store.dart';
import 'package:mycourse_app/views/Store/otp_store_screen.dart';
import 'package:otp/otp.dart';

class CreatacountStore extends StatefulWidget {
  const CreatacountStore({super.key});

  @override
  CreatacountStoreState createState() => CreatacountStoreState();
}

class CreatacountStoreState extends State<CreatacountStore> {
  int _currentStep = 0;
  final _formKeystore = GlobalKey<FormState>();
  File? _selectedLogo;
  File? _selectedDoc;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _passwordVisible = false;
  final _storeNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _bossNameController = TextEditingController();

  void _nextStep() {
    if (_currentStep < 1) {
      setState(() {
        _currentStep += 1;
      });
    }
  }

  // Function to go to the previous step
  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep -= 1;
      });
    }
  }

  Future<void> _uploadLogo() async {
    final XFile? pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final mimeType = lookupMimeType(pickedFile.path);
      print("Type MIME détecté: $mimeType");

      if (mimeType != null && mimeType.startsWith('image/')) {
        setState(() {
          _selectedLogo = File(pickedFile.path);
        });
      } else {
        // Afficher un message d'erreur
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Veuillez sélectionner une image valide')),
        );
      }
    }
  }

  Future<void> _uploadDoc() async {
    final XFile? pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final mimeType = lookupMimeType(pickedFile.path);
      print("Type MIME détecté: $mimeType");

      if (mimeType != null && mimeType.startsWith('image/')) {
        setState(() {
          _selectedDoc = File(pickedFile.path);
        });
      } else {
        // Afficher un message d'erreur
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Veuillez sélectionner une image valide')),
        );
      }
    }
  }

  bool _isLoading = false;

  var otpCode = "";
  String lat = "";
  String long = "";

  final String otp = OTP.generateTOTPCodeString(
    'JBSWY3DPEHPK3PXP',
    DateTime.now().millisecondsSinceEpoch,
    length: 6,
    interval: 60,
    algorithm: Algorithm.SHA1,
  );

  Future<void> sendEmail(
      BuildContext context, String to, String subject, String message) async {
    final String url = '${EmailConstatnts.uri}/send/email';
    setState(() {
      _isLoading = true;
    });
    if (_formKeystore.currentState!.validate() &&
        _selectedDoc != null &&
        _selectedLogo != null) {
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
              builder: (context) => OtpStorescreen(
                  otp: otp,
                  adresse: _addressController.text,
                  email: _emailController.text,
                  ownerName: _bossNameController.text,
                  password: _passwordController.text,
                  phone: _phoneController.text,
                  storeName: _storeNameController.text,
                  logo: _selectedLogo!,
                  doc: _selectedDoc!,
                  long: double.parse(long),
                  lat: double.parse(lat)),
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
    } else {
      if (context.mounted) {
        showShopAllFormRequiredDialog(context);
      }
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
          padding: const EdgeInsets.only(top: 50),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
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
                        child: Icon(
                          Icons.keyboard_arrow_left_outlined,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 20,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Bienvenue parmis nous !",
                        style: TextStyle(
                          fontSize: 20.0,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -1,
                        ),
                      ),
                      const Text(
                        "Soyez plus proche de vos clients",
                        style: TextStyle(
                          fontSize: 14.0,
                          color: Colors.grey,
                          letterSpacing: -1,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            Padding(
              padding: EdgeInsetsGeometry.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Text(
                    'J\'ai déjà un compte !',
                    style: TextStyle(letterSpacing: -0.5),
                  ),
                  SizedBox(
                    width: 10,
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              LoginStore(), // Naviguer vers la page de connexion
                        ),
                      );
                    },
                    child: Text('Me connecter',
                        style: TextStyle(
                            letterSpacing: -0.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.amber.shade900)),
                  )
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.8,
              child: Form(
                key: _formKeystore,
                child: Stepper(
                  type: StepperType
                      .horizontal, // Can also be StepperType.horizontal
                  currentStep: _currentStep,
                  onStepContinue: _nextStep,
                  onStepCancel: _previousStep,
                  onStepTapped: (step) => setState(() => _currentStep = step),
                  elevation: 0,

                  steps: [
                    Step(
                      stepStyle: StepStyle(
                        color: Colors.amber.shade900,
                        connectorColor: Colors.amber.shade900,
                      ),
                      title: Text(
                        "identité",
                        style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                            letterSpacing: -1),
                      ),
                      isActive: _currentStep >= 0,
                      state: _currentStep > 0
                          ? StepState.complete
                          : StepState.indexed,
                      content: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Informations d'identification",
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                letterSpacing: -1),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          TextFormField(
                            style: const TextStyle(
                                letterSpacing: -1,
                                color: Colors.black,
                                fontSize: 14),
                            controller: _bossNameController,
                            decoration: InputDecoration(
                                filled: true,
                                contentPadding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                prefixIcon: Icon(
                                  Iconsax.user,
                                  color: Colors.grey.shade500,
                                ),
                                labelText: "Nom du gérant",
                                labelStyle: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontSize: 14,
                                    letterSpacing: -1),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide.none,
                                ),
                                fillColor: Colors.grey.shade100),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Veuillez entrer votre nom';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 15),
                          TextFormField(
                            style: const TextStyle(
                                letterSpacing: -1,
                                color: Colors.black,
                                fontSize: 14),
                            controller: _emailController,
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
                                    fontSize: 14,
                                    letterSpacing: -1),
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
                            style: const TextStyle(
                                letterSpacing: -1,
                                color: Colors.black,
                                fontSize: 14),
                            controller: _phoneController,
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
                                    fontSize: 14,
                                    letterSpacing: -1),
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
                          const SizedBox(
                            height: 30,
                          )
                        ],
                      ),
                    ),
                    Step(
                        stepStyle: StepStyle(
                          color: Colors.amber.shade900,
                          connectorColor: Colors.amber.shade600,
                        ),
                        title: Text(
                          "Supermarché",
                          style: TextStyle(
                              letterSpacing: -1,
                              color: Colors.grey.shade600,
                              fontSize: 12),
                        ),
                        content: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Informations du supermarché",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  letterSpacing: -1),
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            Text(
                              "NB : Nous vous suggerons d'être dans votre supermarché afin que nous puissons vous géolacliser avec précision.",
                              style: TextStyle(
                                  color: Colors.grey.shade500,
                                  letterSpacing: -1,
                                  fontSize: 12),
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                GestureDetector(
                                  onTap: _uploadLogo,
                                  child: Container(
                                    height: 140,
                                    width: 150,
                                    decoration: BoxDecoration(
                                        color: Colors.grey.shade100,
                                        borderRadius:
                                            BorderRadius.circular(15)),
                                    child: _selectedLogo != null
                                        ? ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(15),
                                            child: Image.file(
                                              _selectedLogo!,
                                              fit: BoxFit.cover,
                                            ))
                                        : Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 5),
                                            child: Column(
                                              children: [
                                                const SizedBox(
                                                  height: 15,
                                                ),
                                                Container(
                                                  height: 60,
                                                  width: 60,
                                                  decoration: BoxDecoration(
                                                      color:
                                                          Colors.amber.shade100,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              50)),
                                                  child: Icon(
                                                    Iconsax.gallery_import,
                                                    color:
                                                        Colors.amber.shade900,
                                                  ),
                                                ),
                                                const SizedBox(
                                                  height: 5,
                                                ),
                                                Text(
                                                  "Logo de la boutique",
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                      color:
                                                          Colors.grey.shade500,
                                                      fontSize: 14,
                                                      letterSpacing: -1),
                                                ),
                                                SizedBox(
                                                  height: 10,
                                                ),
                                              ],
                                            ),
                                          ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: _uploadDoc,
                                  child: Container(
                                    height: 140,
                                    width: 150,
                                    decoration: BoxDecoration(
                                        color: Colors.grey.shade100,
                                        borderRadius:
                                            BorderRadius.circular(15)),
                                    child: _selectedDoc != null
                                        ? ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(15),
                                            child: Image.file(
                                              _selectedDoc!,
                                              fit: BoxFit.cover,
                                            ))
                                        : Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 5),
                                            child: Column(
                                              children: [
                                                const SizedBox(
                                                  height: 15,
                                                ),
                                                Container(
                                                  height: 60,
                                                  width: 60,
                                                  decoration: BoxDecoration(
                                                      color:
                                                          Colors.amber.shade100,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              50)),
                                                  child: Icon(
                                                    Iconsax.import_1,
                                                    color:
                                                        Colors.amber.shade900,
                                                  ),
                                                ),
                                                const SizedBox(
                                                  height: 5,
                                                ),
                                                Text(
                                                  "Régistre de commerce",
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                      color:
                                                          Colors.grey.shade500,
                                                      fontSize: 14,
                                                      letterSpacing: -1),
                                                ),
                                                const SizedBox(
                                                  height: 10,
                                                ),
                                              ],
                                            ),
                                          ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 15),
                            TextFormField(
                              style: const TextStyle(
                                  letterSpacing: -1,
                                  color: Colors.black,
                                  fontSize: 14),
                              controller: _storeNameController,
                              decoration: InputDecoration(
                                  filled: true,
                                  contentPadding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  prefixIcon: Icon(
                                    Iconsax.edit,
                                    color: Colors.grey.shade500,
                                  ),
                                  labelText: "Nom d'entreprise",
                                  labelStyle: TextStyle(
                                      color: Colors.grey.shade500,
                                      fontSize: 14,
                                      letterSpacing: -1),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none,
                                  ),
                                  fillColor: Colors.grey.shade100),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Veuillez entrer le nom de votre boutique';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 15),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.72,
                                  child: TextFormField(
                                    enabled: false,
                                    style: const TextStyle(
                                        letterSpacing: -1,
                                        color: Colors.black,
                                        fontSize: 14),
                                    controller: _addressController,
                                    decoration: InputDecoration(
                                        filled: true,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                vertical: 10),
                                        prefixIcon: Icon(
                                          Iconsax.map,
                                          color: Colors.grey.shade500,
                                        ),
                                        labelText: "Adresse",
                                        labelStyle: TextStyle(
                                            color: Colors.grey.shade500,
                                            fontSize: 14,
                                            letterSpacing: -1),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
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
                                ),
                                GestureDetector(
                                  onTap: () async {
                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => SelectPosition(),
                                      ),
                                    );

                                    if (result != null && result is Map) {
                                      setState(() {
                                        _addressController.text =
                                            "${result['address']}";
                                        lat = "${result['latitude']}";
                                        long = "${result['longitude']}";
                                      });
                                    }
                                  },
                                  child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.amber.shade900,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Icon(Icons.map,
                                            color: Colors.white),
                                      )),
                                ),
                              ],
                            ),
                            const SizedBox(height: 15),
                            TextFormField(
                              style: const TextStyle(
                                  letterSpacing: -1,
                                  color: Colors.black,
                                  fontSize: 14),
                              controller: _passwordController,
                              obscureText: !_passwordVisible,
                              decoration: InputDecoration(
                                  contentPadding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  filled: true,
                                  prefixIcon: Icon(
                                    Iconsax.lock,
                                    color: Colors.grey.shade500,
                                  ),
                                  suffixIcon: IconButton(
                                    onPressed: () => setState(() =>
                                        _passwordVisible = !_passwordVisible),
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
                                      fontSize: 14,
                                      letterSpacing: -1),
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
                            const SizedBox(
                              height: 30,
                            )
                          ],
                        )),
                  ],
                  controlsBuilder:
                      (BuildContext context, ControlsDetails details) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(
                          height: 40,
                          width: MediaQuery.of(context).size.width * 0.35,
                          child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.amber.shade900,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10.0),
                                ),
                              ),
                              onPressed: _currentStep == 1
                                  ? () => sendEmail(
                                      context,
                                      _emailController.text,
                                      'VERIFICATION DE VOTRE ADRESSE EMAIL',
                                      'Bienvenue sur MyCourse, votre code de vérification est : $otp')
                                  : _nextStep,
                              child: _currentStep == 1
                                  ? _isLoading
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Text("VALIDER",
                                          style: TextStyle(
                                              fontSize: 14.0,
                                              letterSpacing: -1,
                                              color: Colors.white))
                                  : const Text('CONTINUER',
                                      style: TextStyle(
                                          fontSize: 14.0,
                                          letterSpacing: -1,
                                          color: Colors.white))),
                        ),
                        if (_currentStep > 0)
                          SizedBox(
                            height: 40,
                            width: MediaQuery.of(context).size.width * 0.35,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey.shade300,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10.0),
                                ),
                              ),
                              onPressed: _previousStep,
                              child: Text(
                                'RETOUR',
                                style: TextStyle(
                                    fontSize: 14.0,
                                    letterSpacing: -1,
                                    color: Colors.grey.shade700),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

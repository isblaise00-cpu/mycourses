import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mycourses_delivere/services/auth_service.dart';
import 'package:mycourses_delivere/services/delivery_service.dart';
import 'package:mycourses_delivere/utils/constants.dart';
import 'package:mycourses_delivere/utils/twilio_config.dart';
import 'package:mycourses_delivere/views/authentication/otp_screen_livreur.dart';
import 'dart:convert';
import 'package:otp/otp.dart';
import 'package:image_picker/image_picker.dart';
import 'package:twilio_flutter/twilio_flutter.dart';

class CreateDelivere extends StatefulWidget {
  const CreateDelivere({super.key});

  @override
  CreateDelivereState createState() => CreateDelivereState();
}

class CreateDelivereState extends State<CreateDelivere>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  final deliveryService = DeliveryService();
  int _currentStep = 0;
  final _formKeyDelivery = GlobalKey<FormState>();
  File? _profilPhoto;
  File? _cnib;
  File? _carteGrise;
  File? _engin;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _addressController = TextEditingController();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _modelController = TextEditingController();
  final _typeController = TextEditingController();
  bool _passwordVisible = false;
  AuthService authService = AuthService();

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

  Future<void> _uploadProfilPhoto() async {
    final XFile? pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _profilPhoto = File(pickedFile.path);
      });
    }
  }

  Future<void> _uploadCnib() async {
    final XFile? pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _cnib = File(pickedFile.path);
      });
    }
  }

  Future<void> _uploadCarteGrise() async {
    final XFile? pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _carteGrise = File(pickedFile.path);
      });
    }
  }

  Future<void> _uploadEngin() async {
    final XFile? pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _engin = File(pickedFile.path);
      });
    }
  }

  bool _isLoading = false;
  var otpCode = "";

  final String otp = OTP.generateTOTPCodeString(
    'JBSWY3DPEHPK3PXP',
    DateTime.now().millisecondsSinceEpoch,
    length: 6,
    interval: 60,
    algorithm: Algorithm.SHA1,
  );

  final TwilioFlutter twilioFlutter = TwilioFlutter(
      accountSid: twilioAccSid, // Replace with your Account SID
      authToken: twilioAuthToken, // Replace with your Auth Token
      twilioNumber: twilioPhoNumber // Replace with your Twilio Number
      );

  Future<void> sendSMS() async {
    setState(() {
      _isLoading = true;
    });

    // Validation du formulaire et des fichiers requis
    if (!_formKeyDelivery.currentState!.validate() ||
        _profilPhoto == null ||
        _carteGrise == null ||
        _cnib == null ||
        _engin == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    try {
      // Vérification de la disponibilité du numéro de téléphone
      final isPhoneAvailable =
          await authService.checkPhone(context, _completePhone);

      if (!isPhoneAvailable) {
        TwilioResponse response = await twilioFlutter.sendSMS(
            toNumber: _completePhone,
            messageBody: 'Votre code de vérification est : $otp');

        if (response.responseState == ResponseState.SUCCESS) {
          // Navigation vers l'écran de vérification OTP
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OtpLivreurscreen(
                otp: otp,
                adresse: _addressController.text,
                email: _emailController.text,
                age: _ageController.text,
                password: _passwordController.text,
                phone: _completePhone,
                name: _nameController.text,
                cnib: _cnib!,
                pprofil: _profilPhoto!,
                cartegrise: _carteGrise,
                engin: _engin,
                model: _modelController.text,
                type: _typeController.text,
              ),
            ),
          );
        } else {
          // Gestion de l'erreur d'envoi SMS
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Erreur lors de l\'envoi du SMS'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        showUsedEmailDialog(context);
      }
    } catch (e) {
      // Gestion des erreurs
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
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

  String _completePhone = '';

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
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(
                height: 30,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Icon(
                        Iconsax.arrow_left,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    Expanded(
                        child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Faites partir de l'équipe !",
                          style: TextStyle(
                            fontSize: 16.0,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const Text(
                          "Une activité partielle ou a temps plein, Gagnez de l'argent",
                          style: TextStyle(
                            fontSize: 14.0,
                            color: Colors.grey,
                            letterSpacing: -0.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ))
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.8,
                child: Form(
                  key: _formKeyDelivery,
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
                              letterSpacing: -0.5),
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
                                  fontSize: 16,
                                  color: Colors.white,
                                  letterSpacing: -0.5),
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            TextFormField(
                              keyboardType: TextInputType.name,
                              style: const TextStyle(
                                  letterSpacing: -0.5,
                                  fontSize: 14,
                                  color: Colors.white),
                              controller: _nameController,
                              decoration: InputDecoration(
                                filled: true,
                                contentPadding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                prefixIcon: Icon(
                                  Iconsax.user,
                                  color: Colors.grey.shade500,
                                ),
                                labelText: "Nom & Prénom",
                                labelStyle: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontSize: 14,
                                    letterSpacing: -0.5),
                                fillColor: _isLoading
                                    ? Colors.white.withOpacity(.04)
                                    : Colors.white.withOpacity(.08),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: BorderSide.none,
                                ),
                              ),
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
                                  letterSpacing: -0.5,
                                  fontSize: 14,
                                  color: Colors.white),
                              readOnly: true, // Rend le champ en lecture seule
                              controller: _ageController,
                              onTap: () async {
                                DateTime? pickedDate = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime(1900),
                                  lastDate: DateTime.now(),
                                );

                                if (pickedDate != null) {
                                  String formattedDate =
                                      '${pickedDate.day.toString().padLeft(2, '0')}/${pickedDate.month.toString().padLeft(2, '0')}/${pickedDate.year}';
                                  _ageController.text = formattedDate;
                                }
                              },
                              cursorColor: Colors.amber.shade900,
                              decoration: InputDecoration(
                                filled: true,
                                contentPadding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                prefixIcon: Icon(
                                  Iconsax.calendar,
                                  color: Colors.grey.shade500,
                                ),
                                labelText: "Date de naissance",
                                labelStyle: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontSize: 14,
                                    letterSpacing: -0.5),
                                fillColor: _isLoading
                                    ? Colors.white.withOpacity(.04)
                                    : Colors.white.withOpacity(.08),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Veuillez sélectionner votre date de naissance';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 15),
                            TextFormField(
                              style: const TextStyle(
                                  letterSpacing: -0.5,
                                  fontSize: 14,
                                  color: Colors.white),
                              controller: _emailController,
                              cursorColor: Colors.amber.shade900,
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
                                    letterSpacing: -0.5),
                                fillColor: _isLoading
                                    ? Colors.white.withOpacity(.04)
                                    : Colors.white.withOpacity(.08),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: BorderSide.none,
                                ),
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
                            const SizedBox(height: 15),
                            IntlPhoneField(
                              enabled:
                                  !_isLoading, // Désactiver pendant le chargement
                              initialCountryCode: 'BF', // +226
                              countries: [
                                Country(
                                    code: 'BF',
                                    name: 'Burkina Faso',
                                    flag:
                                        '🇧🇫', // Emoji du drapeau du Burkina Faso
                                    dialCode: '226',
                                    nameTranslations: {
                                      'en': 'Burkina Faso',
                                      'fr': 'Burkina Faso'
                                    },
                                    minLength: 8,
                                    maxLength: 8)
                              ],
                              showDropdownIcon: true,

                              dropdownTextStyle: TextStyle(
                                  color: _isLoading
                                      ? Colors.white54
                                      : Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold),
                              style: TextStyle(
                                  color: _isLoading
                                      ? Colors.white54
                                      : Colors.white,
                                  fontSize: 14),
                              decoration: InputDecoration(
                                labelText: 'Numéro de téléphone',
                                labelStyle: TextStyle(
                                    color: _isLoading
                                        ? Colors.white38
                                        : Colors.white70,
                                    fontSize: 12),
                                filled: true,
                                fillColor: _isLoading
                                    ? Colors.white.withOpacity(.04)
                                    : Colors.white.withOpacity(.08),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              onChanged: (phone) =>
                                  _completePhone = phone.completeNumber,
                              validator: (p) => p == null || p.number.isEmpty
                                  ? 'Entrez un numéro'
                                  : null,
                            ),
                            const SizedBox(height: 15),
                            TextFormField(
                              keyboardType: TextInputType.text,
                              style: const TextStyle(
                                  letterSpacing: -0.5,
                                  fontSize: 14,
                                  color: Colors.white),
                              controller: _addressController,
                              cursorColor: Colors.amber.shade900,
                              decoration: InputDecoration(
                                filled: true,
                                contentPadding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                prefixIcon: Icon(
                                  Iconsax.location,
                                  color: Colors.grey.shade500,
                                ),
                                labelText: "Adresse",
                                labelStyle: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontSize: 14,
                                    letterSpacing: -0.5),
                                fillColor: _isLoading
                                    ? Colors.white.withOpacity(.04)
                                    : Colors.white.withOpacity(.08),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Veuillez entrer votre adresse';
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
                            "Engin",
                            style: TextStyle(
                                letterSpacing: -0.5,
                                color: Colors.grey.shade600,
                                fontSize: 12),
                          ),
                          content: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Informations de l'engin",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.white,
                                    letterSpacing: -0.5),
                              ),
                              const SizedBox(
                                height: 20,
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  GestureDetector(
                                    onTap: _uploadCnib,
                                    child: Container(
                                      height: 140,
                                      width: MediaQuery.of(context).size.width *
                                          0.42,
                                      decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(.08),
                                          borderRadius:
                                              BorderRadius.circular(15)),
                                      child: _cnib != null
                                          ? ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(15),
                                              child: Image.file(
                                                _cnib!,
                                                fit: BoxFit.cover,
                                              ))
                                          : Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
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
                                                        color: Colors
                                                            .amber.shade100,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(50)),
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
                                                    "Carte d'identité",
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                        color: Colors
                                                            .grey.shade500,
                                                        letterSpacing: -0.5,
                                                        fontSize: 14),
                                                  ),
                                                  const SizedBox(
                                                    height: 10,
                                                  ),
                                                ],
                                              ),
                                            ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: _uploadCarteGrise,
                                    child: Container(
                                      height: 140,
                                      width: MediaQuery.of(context).size.width *
                                          0.42,
                                      decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(.08),
                                          borderRadius:
                                              BorderRadius.circular(15)),
                                      child: _carteGrise != null
                                          ? ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(15),
                                              child: Image.file(
                                                _carteGrise!,
                                                fit: BoxFit.cover,
                                              ))
                                          : Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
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
                                                        color: Colors
                                                            .amber.shade100,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(50)),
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
                                                    "Carte grise",
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                        color: Colors
                                                            .grey.shade500,
                                                        letterSpacing: -0.5,
                                                        fontSize: 14),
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
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  GestureDetector(
                                    onTap: _uploadProfilPhoto,
                                    child: Container(
                                      height: 140,
                                      width: MediaQuery.of(context).size.width *
                                          0.42,
                                      decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(.08),
                                          borderRadius:
                                              BorderRadius.circular(15)),
                                      child: _profilPhoto != null
                                          ? ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(15),
                                              child: Image.file(
                                                _profilPhoto!,
                                                fit: BoxFit.cover,
                                              ))
                                          : Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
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
                                                        color: Colors
                                                            .amber.shade100,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(50)),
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
                                                    "Votre photo",
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                        color: Colors
                                                            .grey.shade500,
                                                        letterSpacing: -0.5,
                                                        fontSize: 14),
                                                  ),
                                                  const SizedBox(
                                                    height: 10,
                                                  ),
                                                ],
                                              ),
                                            ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: _uploadEngin,
                                    child: Container(
                                      height: 140,
                                      width: MediaQuery.of(context).size.width *
                                          0.42,
                                      decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(.08),
                                          borderRadius:
                                              BorderRadius.circular(15)),
                                      child: _engin != null
                                          ? ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(15),
                                              child: Image.file(
                                                _engin!,
                                                fit: BoxFit.cover,
                                              ))
                                          : Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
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
                                                        color: Colors
                                                            .amber.shade100,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(50)),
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
                                                    "Photo de l'engin",
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                        color: Colors
                                                            .grey.shade500,
                                                        letterSpacing: -0.5,
                                                        fontSize: 14),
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
                                keyboardType: TextInputType.text,
                                style: const TextStyle(
                                    letterSpacing: -0.5,
                                    fontSize: 14,
                                    color: Colors.white),
                                controller: _typeController,
                                cursorColor: Colors.amber.shade900,
                                decoration: InputDecoration(
                                  filled: true,
                                  contentPadding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  prefixIcon: Icon(
                                    Iconsax.car,
                                    color: Colors.grey.shade500,
                                  ),
                                  labelText: "Immatriculation",
                                  labelStyle: TextStyle(
                                      color: Colors.grey.shade500,
                                      fontSize: 14,
                                      letterSpacing: -0.5),
                                  fillColor: _isLoading
                                      ? Colors.white.withOpacity(.04)
                                      : Colors.white.withOpacity(.08),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Veuillez entrer le type de l\'engin';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 15),
                              TextFormField(
                                style: const TextStyle(
                                    letterSpacing: -0.5,
                                    fontSize: 14,
                                    color: Colors.white),
                                controller: _modelController,
                                cursorColor: Colors.amber.shade900,
                                decoration: InputDecoration(
                                  filled: true,
                                  contentPadding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  prefixIcon: Icon(
                                    Iconsax.book,
                                    color: Colors.grey.shade500,
                                  ),
                                  labelText: "Modèle",
                                  labelStyle: TextStyle(
                                      color: Colors.grey.shade500,
                                      fontSize: 14,
                                      letterSpacing: -0.5),
                                  fillColor: _isLoading
                                      ? Colors.white.withOpacity(.04)
                                      : Colors.white.withOpacity(.08),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Veuillez entrer votre modèle';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 15),
                              TextFormField(
                                style: const TextStyle(
                                    letterSpacing: -0.5,
                                    fontSize: 14,
                                    color: Colors.white),
                                controller: _passwordController,
                                obscureText: !_passwordVisible,
                                cursorColor: Colors.amber.shade900,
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
                                      letterSpacing: -0.5),
                                  fillColor: _isLoading
                                      ? Colors.white.withOpacity(.04)
                                      : Colors.white.withOpacity(.08),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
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
                      return Padding(
                          padding: const EdgeInsets.only(bottom: 30),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SizedBox(
                                height: 50,
                                width: MediaQuery.of(context).size.width * 0.42,
                                child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.amber.shade900,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(15.0),
                                      ),
                                    ),
                                    onPressed: _currentStep == 1
                                        ? () => sendSMS()
                                        : _nextStep,
                                    child: _currentStep == 1
                                        ? _isLoading
                                            ? const SizedBox(
                                                height: 20,
                                                width: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                  color: Colors.white,
                                                ),
                                              )
                                            : const Text("VALIDER",
                                                style: TextStyle(
                                                    fontSize: 14.0,
                                                    letterSpacing: -0.5,
                                                    color: Colors.white))
                                        : const Text('CONTINUER',
                                            style: TextStyle(
                                                fontSize: 14.0,
                                                letterSpacing: -0.5,
                                                color: Colors.white))),
                              ),
                              if (_currentStep > 0)
                                SizedBox(
                                  height: 50,
                                  width:
                                      MediaQuery.of(context).size.width * 0.42,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.grey.shade300,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(15.0),
                                      ),
                                    ),
                                    onPressed: _previousStep,
                                    child: Text(
                                      'RETOUR',
                                      style: TextStyle(
                                          fontSize: 14.0,
                                          letterSpacing: -0.5,
                                          color: Colors.grey.shade700),
                                    ),
                                  ),
                                ),
                            ],
                          ));
                    },
                  ),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

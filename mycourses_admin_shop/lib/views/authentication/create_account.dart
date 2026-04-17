import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';

import 'package:http/http.dart' as http;

import 'dart:convert';

import 'package:image_picker/image_picker.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mime/mime.dart';
import 'package:mycourses_admin_shop/components/select_position.dart';
import 'package:mycourses_admin_shop/services/auth_service.dart';
import 'package:mycourses_admin_shop/utils/constants.dart';
import 'package:mycourses_admin_shop/utils/twilio_config.dart';
import 'package:mycourses_admin_shop/views/authentication/login_store.dart';
import 'package:mycourses_admin_shop/views/authentication/otp_store_screen.dart';

import 'package:otp/otp.dart';
import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:twilio_flutter/twilio_flutter.dart';

class CreatacountStore extends StatefulWidget {
  const CreatacountStore({super.key});

  @override
  CreatacountStoreState createState() => CreatacountStoreState();
}

class CreatacountStoreState extends State<CreatacountStore>
    with SingleTickerProviderStateMixin {
  String _completePhone = '';

  late AnimationController _anim;
  String? selectedCategorie;
  int _currentStep = 0;
  final _formKeystore = GlobalKey<FormState>();
  File? _selectedLogo;
  File? _selectedDoc;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _passwordVisible = false;
  final _storeNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _bossNameController = TextEditingController();

  // Liste des secteurs récupérés depuis le serveur
  List<Map<String, Object?>> _secteurs = [];
  bool _isLoadingSecteurs = false;
  int? _selectedSecteurId;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _loadSecteurs();
  }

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

  Future<void> _loadSecteurs() async {
    setState(() {
      _isLoadingSecteurs = true;
    });

    try {
      final response = await http.get(
        Uri.parse('${SectorConstants.uri}/getSecteurs'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final secteursData = responseData['secteurs'] as List;

        setState(() {
          _secteurs = secteursData
              .map(
                (secteur) => {
                  'id': secteur['id'] as int?,
                  'name': secteur['name'] as String?,
                },
              )
              .cast<Map<String, Object?>>()
              .toList();
          _isLoadingSecteurs = false;
        });
      } else {
        setState(() {
          _isLoadingSecteurs = false;
        });
        print('Erreur lors du chargement des secteurs: ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        _isLoadingSecteurs = false;
      });
      print('Erreur lors du chargement des secteurs: $e');
    }
  }

  Future<void> _uploadLogo() async {
    final XFile? pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );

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
    final XFile? pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );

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

  final TwilioFlutter twilioFlutter = TwilioFlutter(
    accountSid: twilioAccSid, // Replace with your Account SID
    authToken: twilioAuthToken, // Replace with your Auth Token
    twilioNumber: twilioPhoNumber, // Replace with your Twilio Number
  );

  Future<void> sendSMS(String to, String message) async {
    try {
      setState(() {
        _isLoading = true;
      });

      // Vérifier que tous les champs requis sont remplis
      if (_formKeystore.currentState!.validate() &&
          _selectedDoc != null &&
          _selectedLogo != null &&
          _selectedSecteurId != null) {
        final authService = AuthService();
        final isPhoneAvailable = await authService.checkPhone(
          context,
          _completePhone,
        );
        if (!isPhoneAvailable) {
          TwilioResponse response = await twilioFlutter.sendSMS(
            toNumber: to, // Replace with recipient's number
            messageBody: message,
          );
          print(response.responseState);
          print(response.errorData);
          print(to);
          if (response.responseState == ResponseState.SUCCESS) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => OtpStorescreen(
                  otp: otp,
                  adresse: _addressController.text,
                  email: _emailController.text,
                  ownerName: _bossNameController.text,
                  password: _passwordController.text,
                  phone: _completePhone,
                  storeName: _storeNameController.text,
                  logo: _selectedLogo!,
                  doc: _selectedDoc!,
                  long: double.parse(long),
                  lat: double.parse(lat),
                  secteurId: _selectedSecteurId ?? 0,
                ),
              ),
            );
            setState(() {
              _isLoading = false;
            });
          } else {
            showUsedEmailDialog(context);
            setState(() {
              _isLoading = false;
            });
          }
        }
      } else {
        // Afficher un message d'erreur si tous les champs ne sont pas remplis
        if (context.mounted) {
          showShopAllFormRequiredDialog(context);
        }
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

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
    );
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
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
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.only(top: 50),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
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
                          SizedBox(width: 20),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Bienvenue parmis nous !",
                                style: TextStyle(
                                  fontSize: 20.0,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const Text(
                                "Soyez plus proche de vos clients",
                                style: TextStyle(
                                  fontSize: 14.0,
                                  color: Colors.grey,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Padding(
                      padding: EdgeInsetsGeometry.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Text(
                            'J\'ai déjà un compte !',
                            style: TextStyle(
                              letterSpacing: -0.5,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 10),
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
                            child: Text(
                              'Me connecter',
                              style: TextStyle(
                                letterSpacing: -0.5,
                                fontWeight: FontWeight.bold,
                                color: Colors.amber.shade900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.9,
                      child: Form(
                        key: _formKeystore,
                        child: Stepper(
                          physics: NeverScrollableScrollPhysics(),

                          type: StepperType
                              .horizontal, // Can also be StepperType.horizontal
                          currentStep: _currentStep,
                          onStepContinue: _nextStep,
                          onStepCancel: _previousStep,
                          onStepTapped: (step) =>
                              setState(() => _currentStep = step),
                          elevation: 0,

                          steps: [
                            Step(
                              stepStyle: StepStyle(
                                color: Colors.amber.shade900,
                                connectorColor: Colors.amber.shade700,
                              ),
                              title: Text(
                                "identité",
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 14,
                                  letterSpacing: -0.5,
                                ),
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
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  TextFormField(
                                    style: const TextStyle(
                                      letterSpacing: -0.5,
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                    controller: _bossNameController,
                                    decoration: InputDecoration(
                                      filled: true,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            vertical: 15,
                                          ),
                                      prefixIcon: Icon(
                                        Iconsax.user,
                                        color: Colors.grey.shade500,
                                      ),
                                      labelText: "Nom du gérant",
                                      labelStyle: TextStyle(
                                        color: Colors.grey.shade500,
                                        fontSize: 14,
                                        letterSpacing: -0.5,
                                      ),

                                      fillColor: Colors.white.withOpacity(.08),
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
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                    controller: _emailController,
                                    decoration: InputDecoration(
                                      filled: true,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            vertical: 15,
                                          ),
                                      prefixIcon: Icon(
                                        Iconsax.sms,
                                        color: Colors.grey.shade500,
                                      ),
                                      labelText: "E-mail",
                                      labelStyle: TextStyle(
                                        color: Colors.grey.shade500,
                                        fontSize: 14,
                                        letterSpacing: -0.5,
                                      ),
                                      fillColor: Colors.white.withOpacity(.08),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(15),
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Veuillez entrer un email';
                                      } else if (!RegExp(
                                        r'^[^@]+@[^@]+\.[^@]+',
                                      ).hasMatch(value)) {
                                        return 'Entrez un email valide';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 15),
                                  IntlPhoneField(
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
                                          'fr': 'Burkina Faso',
                                        },
                                        minLength: 8,
                                        maxLength: 8,
                                      ),
                                    ],
                                    dropdownTextStyle: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),

                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                    decoration: InputDecoration(
                                      labelText: 'Numéro de téléphone',
                                      labelStyle: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 14,
                                      ),
                                      filled: true,
                                      fillColor: Colors.white.withOpacity(.08),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(15),
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                    onChanged: (phone) =>
                                        _completePhone = phone.completeNumber,
                                    validator: (p) =>
                                        p == null || p.number.isEmpty
                                        ? 'Entrez un numéro'
                                        : null,
                                  ),
                                  const SizedBox(height: 30),
                                ],
                              ),
                            ),
                            Step(
                              stepStyle: StepStyle(
                                color: Colors.amber.shade900,
                                connectorColor: Colors.amber.shade700,
                              ),
                              title: Text(
                                "Business",
                                style: TextStyle(
                                  letterSpacing: -0.5,
                                  color: Colors.grey.shade600,
                                  fontSize: 14,
                                ),
                              ),
                              content: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Dites nous qui vous êtes",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Colors.white,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    "NB : Nous vous suggerons d'être dans votre supermarché afin que nous puissons vous géolacliser avec précision.",
                                    style: TextStyle(
                                      color: Colors.grey.shade500,
                                      letterSpacing: -0.5,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      GestureDetector(
                                        onTap: _uploadLogo,
                                        child: Container(
                                          height: 140,
                                          width:
                                              MediaQuery.sizeOf(context).width *
                                              0.4,
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(
                                              .08,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              15,
                                            ),
                                          ),
                                          child: _selectedLogo != null
                                              ? ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(15),
                                                  child: Image.file(
                                                    _selectedLogo!,
                                                    fit: BoxFit.cover,
                                                  ),
                                                )
                                              : Center(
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
                                                              .amber
                                                              .shade50,
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                50,
                                                              ),
                                                        ),
                                                        child: Icon(
                                                          Iconsax
                                                              .gallery_import,
                                                          color: Colors
                                                              .amber
                                                              .shade900,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 5),
                                                      Text(
                                                        "Uploder votre logo",
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: TextStyle(
                                                          color: Colors
                                                              .grey
                                                              .shade500,
                                                          fontSize: 14,
                                                          letterSpacing: -0.5,
                                                        ),
                                                      ),
                                                      SizedBox(height: 10),
                                                    ],
                                                  ),
                                                ),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: _uploadDoc,
                                        child: Container(
                                          height: 140,
                                          width:
                                              MediaQuery.sizeOf(context).width *
                                              0.4,
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(
                                              .08,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              15,
                                            ),
                                          ),
                                          child: _selectedDoc != null
                                              ? ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(15),
                                                  child: Image.file(
                                                    _selectedDoc!,
                                                    fit: BoxFit.cover,
                                                  ),
                                                )
                                              : Center(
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
                                                              .amber
                                                              .shade50,
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                50,
                                                              ),
                                                        ),
                                                        child: Icon(
                                                          Iconsax.import_1,
                                                          color: Colors
                                                              .amber
                                                              .shade900,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 5),
                                                      Text(
                                                        "Document d'activité",
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: TextStyle(
                                                          color: Colors
                                                              .grey
                                                              .shade500,
                                                          fontSize: 14,
                                                          letterSpacing: -1,
                                                        ),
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
                                  // Champ de sélection de secteur
                                  _isLoadingSecteurs
                                      ? Container(
                                          height: 60,
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(
                                              0.08,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              15,
                                            ),
                                          ),
                                          child: const Center(
                                            child: CircularProgressIndicator(
                                              color: Colors.white,
                                            ),
                                          ),
                                        )
                                      : CustomDropdown<String>(
                                          initialItem:
                                              selectedCategorie ??
                                              'Sélectionner un secteur',
                                          items: [
                                            'Sélectionner un secteur',
                                            ..._secteurs.map(
                                              (secteur) =>
                                                  secteur['name'] as String,
                                            ),
                                          ],
                                          onChanged: (value) {
                                            setState(() {
                                              selectedCategorie = value;

                                              if (value != null &&
                                                  value !=
                                                      'Sélectionner un secteur') {
                                                // Recherche du secteur correspondant
                                                final selectedSecteur =
                                                    _secteurs.firstWhere(
                                                      (secteur) =>
                                                          secteur['name'] ==
                                                          value,
                                                      orElse: () => {
                                                        'id': null,
                                                        'name': '',
                                                      },
                                                    );

                                                _selectedSecteurId =
                                                    selectedSecteur['id']
                                                        as int?;
                                              } else {
                                                _selectedSecteurId = null;
                                              }
                                            });
                                          },
                                          decoration: CustomDropdownDecoration(
                                            headerStyle: TextStyle(
                                              letterSpacing: -0.5,
                                              color: Colors.grey.shade500,
                                              fontSize: 14,
                                            ),
                                            listItemStyle: TextStyle(
                                              letterSpacing: -0.5,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            closedBorderRadius:
                                                BorderRadius.circular(15),

                                            closedFillColor: Colors.white
                                                .withOpacity(.08),
                                            expandedFillColor: Colors.white,
                                          ),
                                        ),
                                  const SizedBox(height: 15),
                                  TextFormField(
                                    style: const TextStyle(
                                      letterSpacing: -1,
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                    controller: _storeNameController,
                                    decoration: InputDecoration(
                                      filled: true,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            vertical: 15,
                                          ),
                                      prefixIcon: Icon(
                                        Iconsax.edit,
                                        color: Colors.grey.shade500,
                                      ),
                                      labelText: "Nom d'entreprise",
                                      labelStyle: TextStyle(
                                        color: Colors.grey.shade500,
                                        fontSize: 14,
                                        letterSpacing: -0.5,
                                      ),
                                      fillColor: Colors.white.withOpacity(.08),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(15),
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Veuillez entrer le nom de votre boutique';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 15),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      SizedBox(
                                        width:
                                            MediaQuery.of(context).size.width *
                                            0.72,
                                        child: TextFormField(
                                          enabled: false,
                                          style: const TextStyle(
                                            letterSpacing: -0.5,
                                            color: Colors.white,
                                            fontSize: 14,
                                          ),
                                          controller: _addressController,
                                          decoration: InputDecoration(
                                            filled: true,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                  vertical: 15,
                                                ),
                                            prefixIcon: Icon(
                                              Iconsax.map,
                                              color: Colors.grey.shade500,
                                            ),
                                            labelText: "Adresse",
                                            labelStyle: TextStyle(
                                              color: Colors.grey.shade500,
                                              fontSize: 14,
                                              letterSpacing: -0.5,
                                            ),
                                            fillColor: Colors.white.withOpacity(
                                              .08,
                                            ),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(15),
                                              borderSide: BorderSide.none,
                                            ),
                                          ),
                                          validator: (value) {
                                            if (value == null ||
                                                value.isEmpty) {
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
                                              builder: (context) =>
                                                  SelectPosition(),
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
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Icon(
                                              Icons.map,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 15),
                                  TextFormField(
                                    style: const TextStyle(
                                      letterSpacing: -0.5,
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                    controller: _passwordController,
                                    obscureText: !_passwordVisible,
                                    decoration: InputDecoration(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            vertical: 15,
                                          ),
                                      filled: true,
                                      prefixIcon: Icon(
                                        Iconsax.lock,
                                        color: Colors.grey.shade500,
                                      ),
                                      suffixIcon: IconButton(
                                        onPressed: () => setState(
                                          () => _passwordVisible =
                                              !_passwordVisible,
                                        ),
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
                                        letterSpacing: -0.5,
                                      ),
                                      fillColor: Colors.white.withOpacity(.08),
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
                                  const SizedBox(height: 30),
                                ],
                              ),
                            ),
                          ],
                          controlsBuilder:
                              (BuildContext context, ControlsDetails details) {
                                return Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    SizedBox(
                                      height: 50,
                                      width:
                                          MediaQuery.of(context).size.width *
                                          0.4,
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              Colors.amber.shade900,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              10.0,
                                            ),
                                          ),
                                        ),
                                        onPressed: _currentStep == 1
                                            ? () => sendSMS(
                                                _completePhone,
                                                'Bienvenue sur MyCourse, votre code de vérification est : $otp',
                                              )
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
                                                  : const Text(
                                                      "VALIDER",
                                                      style: TextStyle(
                                                        fontSize: 14.0,
                                                        letterSpacing: -0.5,
                                                        color: Colors.white,
                                                      ),
                                                    )
                                            : const Text(
                                                'CONTINUER',
                                                style: TextStyle(
                                                  fontSize: 14.0,
                                                  letterSpacing: -0.5,
                                                  color: Colors.white,
                                                ),
                                              ),
                                      ),
                                    ),
                                    if (_currentStep > 0)
                                      SizedBox(
                                        height: 50,
                                        width:
                                            MediaQuery.of(context).size.width *
                                            0.4,
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                Colors.grey.shade300,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10.0),
                                            ),
                                          ),
                                          onPressed: _previousStep,
                                          child: Text(
                                            'RETOUR',
                                            style: TextStyle(
                                              fontSize: 14.0,
                                              letterSpacing: -0.5,
                                              color: Colors.grey.shade700,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                );
                              },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

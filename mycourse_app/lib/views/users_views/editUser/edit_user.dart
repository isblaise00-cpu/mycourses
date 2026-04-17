import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:iconsax/iconsax.dart';
import 'package:mycourse_app/bottomnav.dart';
import 'package:http/http.dart' as http;
import 'package:mycourse_app/utils/constant.dart';

class EditUser extends StatefulWidget {
  final Map<String, dynamic>? userData;
  final String token;
  const EditUser({super.key, required this.userData, required this.token});

  @override
  State<EditUser> createState() => _EditUserState();
}

class _EditUserState extends State<EditUser> {
  final _formKeyEdit = GlobalKey<FormState>();
  late TextEditingController _emailController;
  late TextEditingController _nameController;
  late TextEditingController _addressController;
  late TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _emailController =
        TextEditingController(text: widget.userData?['email'] ?? '');
    _nameController =
        TextEditingController(text: widget.userData?['name'] ?? '');
    _addressController =
        TextEditingController(text: widget.userData?['adresse'] ?? '');
    _phoneController =
        TextEditingController(text: widget.userData?['phone'] ?? '');
  }

  bool _isLoading = false;

  void _updateUser() async {
    if (_formKeyEdit.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final response = await http.put(
          Uri.parse('${UsersAuthConstants.uri}/update'),
          body: jsonEncode({
            'name': _nameController.text,
            'email': _emailController.text,
            'adresse': _addressController.text,
            'phone': _phoneController.text,
          }),
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
            'Authorization': 'Bearer ${widget.token}',
          },
        );

        if (response.statusCode == 200) {
          if (mounted) {
            showSuccessEditDialog(context);
          }
          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => BottomNav(token: widget.token)),
            );
          }
          if (mounted) {
            setState(() {
              _isLoading = false;
            });
          }
        } else {
          throw Exception('Erreur de mise à jour: ${response.body}');
        }
      } catch (error) {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
        if (mounted) {
          showUsedErrorDialog(context);
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    } else {
      showShopAllFormRequiredDialog(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                height: 35,
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.amber.shade900,
                      borderRadius: BorderRadius.circular(10)),
                  child: const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Icon(
                      Icons.keyboard_arrow_left_outlined,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              const Text(
                "Soyez toujours à la page !",
                style: TextStyle(
                  fontSize: 20.0,
                  letterSpacing: -1,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                "Mettre à jour vos informations continuellement nous permet de vous servir mieux !",
                style: TextStyle(
                  fontSize: 14.0,
                  letterSpacing: -1,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 40),
              Form(
                key: _formKeyEdit,
                child: Column(
                  children: [
                    TextFormField(
                      style: const TextStyle(
                        letterSpacing: -1,
                      ),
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
                          labelStyle: TextStyle(color: Colors.grey.shade500),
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
                      style: const TextStyle(
                        letterSpacing: -1,
                      ),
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
                          labelStyle: TextStyle(color: Colors.grey.shade500),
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
                      ),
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
                          labelStyle: TextStyle(color: Colors.grey.shade500),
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
                      style: const TextStyle(
                        letterSpacing: -1,
                      ),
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
                          labelStyle: TextStyle(color: Colors.grey.shade500),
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
                  ],
                ),
              ),
              const SizedBox(height: 30),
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
                  onPressed: () => _updateUser(),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          "VALIDER",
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
            ],
          ),
        ),
      ),
    );
  }
}

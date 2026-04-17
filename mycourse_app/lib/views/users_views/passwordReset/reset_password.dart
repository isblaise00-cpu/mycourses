import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:mycourse_app/utils/constant.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ResetPassword extends StatefulWidget {
  const ResetPassword({super.key, required this.token});
  final String token;

  @override
  State<ResetPassword> createState() => _ResetPasswordState();
}

class _ResetPasswordState extends State<ResetPassword> {
  bool _isLoading = false;
  bool _currentPwdVisible = false;
  bool _newPwdVisible = false;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _currentpwdController = TextEditingController();
  final TextEditingController _newpwdController = TextEditingController();

  Future<void> _resetPassword() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final url = Uri.parse('${UsersAuthConstants.uri}/change/password');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${widget.token}',
        },
        body: jsonEncode({
          'currentPassword': _currentpwdController.text,
          'newPassword': _newpwdController.text,
        }),
      );

      if (response.statusCode == 200) {
        if (mounted) {
          showMDPEditedDialog(context);
        }
      } else if (response.statusCode == 401) {
        if (mounted) {
          showMismatchDialog(context);
        }
      } else {
        if (mounted) {
          showUsedNetworkDialog(context);
        }
      }
    } catch (e) {
      if (mounted) {
        showUsedNetworkDialog(context);
      }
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
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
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
                      padding: EdgeInsets.all(5.0),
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
                  "Votre sécurité est importante",
                  style: TextStyle(
                    fontSize: 20.0,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -1,
                  ),
                ),
                const Text(
                  "Réinitialiser votre mot de passe",
                  style: TextStyle(
                    letterSpacing: -1,
                    fontSize: 14.0,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 40),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        style: const TextStyle(
                          letterSpacing: -1,
                        ),
                        controller: _currentpwdController,
                        obscureText: !_currentPwdVisible,
                        decoration: InputDecoration(
                            filled: true,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 10),
                            prefixIcon: Icon(
                              Iconsax.lock,
                              color: Colors.grey.shade500,
                            ),
                            suffixIcon: IconButton(
                              onPressed: () => setState(() =>
                                  _currentPwdVisible = !_currentPwdVisible),
                              icon: Icon(
                                _currentPwdVisible
                                    ? Iconsax.eye
                                    : Iconsax.eye_slash,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            labelText: "Ancien mot de passe",
                            labelStyle: TextStyle(
                              color: Colors.grey.shade500,
                              letterSpacing: -1,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            fillColor: Colors.grey.shade100),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Veuillez entrer un mot de passe';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),
                      TextFormField(
                        style: const TextStyle(
                          letterSpacing: -1,
                        ),
                        controller: _newpwdController,
                        obscureText: !_newPwdVisible,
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
                                  () => _newPwdVisible = !_newPwdVisible),
                              icon: Icon(
                                _newPwdVisible
                                    ? Iconsax.eye
                                    : Iconsax.eye_slash,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            labelText: "Nouveau mot de passe",
                            labelStyle: TextStyle(
                              color: Colors.grey.shade500,
                              letterSpacing: -1,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            fillColor: Colors.grey.shade100),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Veuillez entrer un mot de passe';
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
                  width: 400,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber.shade900,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15.0),
                      ),
                    ),
                    onPressed: _resetPassword,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            "REINITIALISER",
                            style: TextStyle(
                                fontSize: 16.0,
                                color: Colors.white,
                                letterSpacing: -1),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ));
  }
}

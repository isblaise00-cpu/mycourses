import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';

import 'package:mycourses_delivere/services/auth_service.dart';

import 'package:mycourses_delivere/utils/constants.dart';

class NewPasswordDelivere extends StatefulWidget {
  const NewPasswordDelivere({super.key, required this.phone});
  final String phone;

  @override
  State<NewPasswordDelivere> createState() => _NewPasswordDelivereState();
}

class _NewPasswordDelivereState extends State<NewPasswordDelivere>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  final AuthService authService = AuthService();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  bool _isLoading = false;
  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;

  Future<void> _submitNewPassword() async {
    // La validation du formulaire vérifie déjà si les mots de passe correspondent
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final success = await authService.resetPassword(
        phone: widget.phone,
        newPassword: _passwordController.text,
      );

      if (mounted) {
        if (success) {
          showMDPEditedDialog(context);
        } else {
          showErrorDialog(
              context, "Erreur lors de la réinitialisation du mot de passe");
        }
      }
    } catch (e) {
      if (mounted) showUsedNetworkDialog(context);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
            title: Text(
          message,
          style: TextStyle(fontSize: 12),
        ));
      },
    );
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
    _passwordController.dispose();
    _confirmPasswordController.dispose();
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
                        const Color.fromARGB(255, 215, 159, 116),
                        const Color.fromARGB(255, 46, 46, 46),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      stops: const [0, .75],
                    ),
                  ))),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  const Text(
                    "Nouveau mot de passe",
                    style: TextStyle(
                      fontSize: 20.0,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const Text(
                    "Saisissez votre nouveau mot de passe pour réinitialiser votre mot de passe",
                    style: TextStyle(
                      letterSpacing: -0.5,
                      fontSize: 14.0,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 40),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          enabled:
                              !_isLoading, // Désactiver pendant le chargement
                          controller: _passwordController,
                          obscureText: !_passwordVisible,
                          style: TextStyle(
                              color: _isLoading ? Colors.white54 : Colors.white,
                              fontSize: 14),
                          decoration: InputDecoration(
                            prefixIcon: Icon(
                              Iconsax.lock,
                              color:
                                  _isLoading ? Colors.white38 : Colors.white70,
                              size: 20,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                  _passwordVisible
                                      ? Iconsax.eye
                                      : Iconsax.eye_slash,
                                  color: _isLoading
                                      ? Colors.white38
                                      : Colors.white70),
                              onPressed: _isLoading
                                  ? null
                                  : () => setState(() =>
                                      _passwordVisible = !_passwordVisible),
                            ),
                            labelText: 'Nouveau mot de passe',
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
                          validator: (v) => v == null || v.length < 6
                              ? 'Min. 6 caractères'
                              : null,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          enabled:
                              !_isLoading, // Désactiver pendant le chargement
                          controller: _confirmPasswordController,
                          obscureText: !_confirmPasswordVisible,
                          style: TextStyle(
                              color: _isLoading ? Colors.white54 : Colors.white,
                              fontSize: 14),
                          decoration: InputDecoration(
                            prefixIcon: Icon(
                              Iconsax.lock,
                              color:
                                  _isLoading ? Colors.white38 : Colors.white70,
                              size: 20,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                  _confirmPasswordVisible
                                      ? Iconsax.eye
                                      : Iconsax.eye_slash,
                                  color: _isLoading
                                      ? Colors.white38
                                      : Colors.white70),
                              onPressed: _isLoading
                                  ? null
                                  : () => setState(() =>
                                      _confirmPasswordVisible =
                                          !_confirmPasswordVisible),
                            ),
                            labelText: 'Confirmer le mot de passe',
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
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Veuillez confirmer le mot de passe';
                            }
                            if (v.length < 6) {
                              return 'Min. 6 caractères';
                            }
                            if (v != _passwordController.text) {
                              return 'Les mots de passe ne correspondent pas';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    height: 54,
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isLoading
                            ? Colors.amber.shade900.withOpacity(0.7)
                            : Colors.amber.shade900,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15.0),
                        ),
                        elevation: 0,
                      ),
                      onPressed: _isLoading ? null : _submitNewPassword,
                      child: _isLoading
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2),
                                ),
                                SizedBox(width: 12),
                                Text("ENREGISTREMENT...",
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        letterSpacing: -0.5)),
                              ],
                            )
                          : const Text(
                              "ENREGISTRER",
                              style: TextStyle(
                                fontSize: 16.0,
                                color: Colors.white,
                                letterSpacing: -0.5,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ]));
  }
}

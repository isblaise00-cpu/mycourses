import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mycourses_delivere/models/auth_result.dart';
import 'package:mycourses_delivere/services/auth_service.dart';
import 'package:mycourses_delivere/utils/constants.dart';
import 'package:mycourses_delivere/views/authentication/create_deliver.dart';
import 'package:mycourses_delivere/views/home_delivere.dart';
import 'package:mycourses_delivere/views/passwordReset/forgot_password_email_livreur.dart';

class LoginDelivere extends StatefulWidget {
  const LoginDelivere({super.key});

  @override
  LoginDelivereState createState() => LoginDelivereState();
}

class LoginDelivereState extends State<LoginDelivere>
    with SingleTickerProviderStateMixin {
  bool _isLoading = false;
  bool _passwordVisible = false;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _passwordController = TextEditingController();
  final AuthService authService = AuthService();

  String _completePhone = '';

  late AnimationController _anim;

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
    super.dispose();
  }

  // Dans login.dart
  Future<void> loginUser() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await authService.signDelivere(
        phone: _completePhone,
        password: _passwordController.text,
      );

      if (result.success && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (context) => HomeDelivere(token: result.token!)),
        );
      } else if (mounted) {
        _showErrorDialog(result.errorType!);
      }
    } catch (error) {
      if (mounted) {
        _showErrorDialog(AuthErrorType.networkError);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showErrorDialog(AuthErrorType errorType) {
    switch (errorType) {
      case AuthErrorType.badCredentials:
        showBadCredentialsDialog(context);
        break;
      case AuthErrorType.userNotVerified:
        showUserNotVerifiedYet(context);
        break;
      case AuthErrorType.networkError:
      case AuthErrorType.unknownError:
        showUsedNetworkDialog(context);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light
        .copyWith(statusBarColor: Colors.transparent));

    return Scaffold(
      backgroundColor: Colors.black,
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
                  )),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),

                  // Bouton retour

                  const SizedBox(width: 12),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text("Heureux de te revoir !",
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              letterSpacing: -0.5,
                              color: Colors.white)),
                      Text("Connectez-vous à votre compte",
                          style: TextStyle(
                              fontSize: 14,
                              letterSpacing: -0.5,
                              color: Colors.white70)),
                    ],
                  ),

                  const SizedBox(height: 60),

                  // Formulaire
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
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
                              color: _isLoading ? Colors.white54 : Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold),
                          style: TextStyle(
                              color: _isLoading ? Colors.white54 : Colors.white,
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
                            labelText: 'Mot de passe',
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
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: _isLoading
                        ? null
                        : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    const ForgotPasswordEmailDelivere())),
                    child: Text("Mot de passe oublié ?",
                        style: TextStyle(
                            color: _isLoading ? Colors.white38 : Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5)),
                  ),

                  const SizedBox(height: 40),

                  // Bouton Connexion
                  SizedBox(
                    height: 54,
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isLoading
                            ? Colors.amber.shade900.withOpacity(0.7)
                            : Colors.amber.shade900,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: 0,
                      ),
                      onPressed: _isLoading ? null : loginUser,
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
                                Text("CONNEXION EN COURS...",
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        letterSpacing: -0.5)),
                              ],
                            )
                          : const Text("CONNEXION",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  letterSpacing: -0.5)),
                    ),
                  ),

                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Je n'ai pas de compte ! ",
                          style: TextStyle(
                              color:
                                  _isLoading ? Colors.white38 : Colors.white70,
                              letterSpacing: -0.5)),
                      GestureDetector(
                        onTap: _isLoading
                            ? null
                            : () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const CreateDelivere())),
                        child: Text("Créer un compte",
                            style: TextStyle(
                                color: _isLoading
                                    ? Colors.amber.shade900.withOpacity(0.4)
                                    : Colors.amber.shade900,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.5)),
                      )
                    ],
                  ),
                  const SizedBox(height: 30),

                  // mode visiteur
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mycourse_app/services/auth_service.dart';
import 'package:mycourse_app/views/MainHome/home.dart';
import 'package:mycourse_app/views/users_views/authentification/creatAcount.dart';
import 'package:mycourse_app/views/users_views/passwordReset/forgot_password_email.dart';

class LoginUsers extends StatefulWidget {
  const LoginUsers({super.key});

  @override
  LoginScreenState createState() => LoginScreenState();
}

class LoginScreenState extends State<LoginUsers>
    with SingleTickerProviderStateMixin {
  bool _isLoading = false;
  bool _passwordVisible = false;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _passwordController = TextEditingController();
  final AuthService authService = AuthService();

  String _completePhone = '';

  late AnimationController _anim;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000));
    _fade = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _anim, curve: Curves.easeOut));
    _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void loginUser() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    // TODO: adapter ton service pour téléphone + mot de passe
    // authService.signInWithPhone(
    //   context: context,
    //   phone: _completePhone,
    //   password: _passwordController.text,
    // );

    /* --------------  SIMULATION  -------------- */
    Future.delayed(const Duration(seconds: 2), () {
      setState(() => _isLoading = false);
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const Home()));
    });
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
                          Colors.amber.shade900,
                          Colors.black,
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
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const Home())),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.amber.shade900,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.all(6),
                          child: const Icon(Iconsax.arrow_left,
                              color: Colors.white, size: 20),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text("Heureux de te revoir !",
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -1,
                                  color: Colors.white)),
                          Text("Connectez-vous à votre compte",
                              style: TextStyle(
                                  fontSize: 14,
                                  letterSpacing: -1,
                                  color: Colors.white70)),
                        ],
                      )
                    ],
                  ),

                  const SizedBox(height: 60),

                  // Formulaire
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        IntlPhoneField(
                          initialCountryCode: 'BF', // +226
                          dropdownTextStyle:
                              const TextStyle(color: Colors.white),
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'Numéro de téléphone',
                            labelStyle: const TextStyle(color: Colors.white70),
                            filled: true,
                            fillColor: Colors.white.withOpacity(.08),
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
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: !_passwordVisible,
                          style: const TextStyle(
                              color: Colors.white,
                              letterSpacing: -1,
                              fontSize: 14),
                          decoration: InputDecoration(
                            prefixIcon:
                                const Icon(Iconsax.lock, color: Colors.white70),
                            suffixIcon: IconButton(
                              icon: Icon(
                                  _passwordVisible
                                      ? Iconsax.eye
                                      : Iconsax.eye_slash,
                                  color: Colors.white70),
                              onPressed: () => setState(
                                  () => _passwordVisible = !_passwordVisible),
                            ),
                            labelText: 'Mot de passe',
                            labelStyle: const TextStyle(
                                color: Colors.white70,
                                letterSpacing: -1,
                                fontSize: 14),
                            filled: true,
                            fillColor: Colors.white.withOpacity(.08),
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
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ForgotPasswordEmail())),
                    child: const Text("Mot de passe oublié ?",
                        style: TextStyle(
                            color: Colors.white70,
                            decoration: TextDecoration.underline,
                            letterSpacing: -1)),
                  ),

                  const SizedBox(height: 40),

                  // Bouton Connexion
                  SizedBox(
                    height: 54,
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber.shade900,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: 0,
                      ),
                      onPressed: _isLoading ? null : loginUser,
                      child: _isLoading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                          : const Text("CONNEXION",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  letterSpacing: -1)),
                    ),
                  ),

                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Je n'ai pas de compte ! ",
                          style: TextStyle(
                              color: Colors.white70, letterSpacing: -1)),
                      GestureDetector(
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const Creatacount())),
                        child: Text("Créer un compte",
                            style: TextStyle(
                                color: Colors.amber.shade900,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -1)),
                      )
                    ],
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

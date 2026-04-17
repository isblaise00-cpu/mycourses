import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:mycourse_app/services/auth_service.dart';
import 'package:mycourse_app/views/MainHome/home.dart';
import 'package:mycourse_app/views/livreur/livreur.dart';
import 'package:mycourse_app/views/livreur/passwordReset/forgot_password_email_livreur.dart';

class LoginDelivere extends StatefulWidget {
  const LoginDelivere({super.key});

  @override
  LoginDelivereState createState() => LoginDelivereState();
}

class LoginDelivereState extends State<LoginDelivere> {
  bool _isLoading = false;
  bool _passwordVisible = false;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthService authService = AuthService();

  void loginDelivere() {
    setState(() {
      _isLoading = true;
    });
    final email = _emailController.text;
    final password = _passwordController.text;
    authService.signDelivere(
      context: context,
      email: email,
      password: password,
    );
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  height: 50,
                ),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const Home(),
                        ),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.amber.shade900,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(5.0),
                          child: Icon(
                            Icons.keyboard_arrow_left_outlined,
                            size: 20,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 10,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Heureux de te revoir !",
                          style: TextStyle(
                            fontSize: 18.0,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -1,
                          ),
                        ),
                        const Text(
                          "Connectez vous a votre compte.",
                          style: TextStyle(
                            letterSpacing: -1,
                            fontSize: 14.0,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 40),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        style: TextStyle(
                          letterSpacing: -1,
                          fontSize: 14.0,
                        ),
                        cursorColor: Colors.amber.shade900,
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                            filled: true,
                            contentPadding: EdgeInsets.symmetric(vertical: 10),
                            prefixIcon: Icon(
                              Iconsax.sms,
                              color: Colors.grey.shade500,
                            ),
                            labelText: "E-mail",
                            labelStyle: TextStyle(
                              color: Colors.grey.shade500,
                              letterSpacing: -1,
                              fontSize: 14.0,
                            ),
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
                          fontSize: 14.0,
                        ),
                        controller: _passwordController,
                        cursorColor: Colors.amber.shade900,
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
                              fontSize: 14.0,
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
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const ForgotPasswordEmailDelivere(),
                      ),
                    );
                  },
                  child: Text(
                    "Mot de passe oublier ?",
                    style: TextStyle(
                      letterSpacing: -1,
                      color: Colors.grey.shade800,
                      decoration: TextDecoration.underline,
                    ),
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
                    onPressed: loginDelivere,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            "CONNEXION",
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
                    const Text("Je n'ai pas de compte ! ",
                        style: TextStyle(letterSpacing: -1)),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const Livreur(),
                          ),
                        );
                      },
                      child: const Text(
                        "Créer un compte",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, letterSpacing: -1),
                      ),
                    )
                  ],
                )
              ],
            ),
          ),
        ));
  }
}

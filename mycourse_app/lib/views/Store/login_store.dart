import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:mycourse_app/services/auth_service.dart';
import 'package:mycourse_app/views/MainHome/home.dart';
import 'package:mycourse_app/views/Store/admin/dashboard.dart';
import 'package:mycourse_app/views/Store/admin/Utils/colors.dart';
import 'package:mycourse_app/views/Store/admin/Utils/admin_styles.dart';
import 'package:mycourse_app/views/Store/create_account.dart';
import 'package:mycourse_app/views/Store/passwordReset/forgot_password_email_store.dart';

class LoginStore extends StatefulWidget {
  const LoginStore({super.key});

  @override
  LoginStoreState createState() => LoginStoreState();
}

class LoginStoreState extends State<LoginStore> {
  bool _isLoading = false;
  bool _passwordVisible = false;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthService authService = AuthService();

  void loginStore() {
    setState(() {
      _isLoading = true;
    });
    final phone = _phoneController.text;
    final password = _passwordController.text;
    authService.signInShop(
      context: context,
      phone: phone,
      password: password,
    );
    setState(() {
      _isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final isAuthenticated = await authService.isShopAuthenticated();
    if (isAuthenticated && mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MyDashboard()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyAppColor.surfaceColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 30),

                // Header avec bouton retour
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const Home(),
                        ),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Icon(
                          Icons.arrow_back_rounded,
                          size: 24,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Heureux de te revoir !",
                            style: AdminStyles.headingStyle.copyWith(
                              fontSize: 16,
                              color: MyAppColor.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "Connectez-vous à votre compte",
                            style: AdminStyles.bodySecondaryStyle.copyWith(
                              fontSize: 12,
                              color: MyAppColor.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 40),

                // Formulaire
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Champ Numéro de téléphone
                      TextFormField(
                        style: AdminStyles.bodyStyle.copyWith(
                          fontSize: 14,
                          color: MyAppColor.textPrimary,
                        ),
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        maxLength: 8,
                        buildCounter: (context,
                                {required currentLength,
                                required isFocused,
                                maxLength}) =>
                            null,
                        decoration: InputDecoration(
                          filled: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          prefixIcon: Icon(
                            Iconsax.call,
                            color: MyAppColor.textSecondary,
                            size: 16,
                          ),
                          labelText: "Numéro de téléphone",
                          labelStyle: AdminStyles.bodyStyle.copyWith(
                            fontSize: 12,
                            color: MyAppColor.textSecondary,
                          ),
                          hintText: "Entrez votre numéro sans l'indicatif +226",
                          hintStyle: AdminStyles.formHintStyle.copyWith(
                            fontSize: 10,
                            color:
                                MyAppColor.textSecondary.withValues(alpha: 0.6),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          fillColor: MyAppColor.cardColor,
                          errorStyle: AdminStyles.errorStyle,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Veuillez entrer votre numéro de téléphone';
                          } else if (value.length != 8) {
                            return 'Le numéro doit contenir exactement 8 chiffres';
                          } else if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
                            return 'Le numéro ne doit contenir que des chiffres';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      // Champ Mot de passe
                      TextFormField(
                        style: AdminStyles.bodyStyle.copyWith(
                          fontSize: 14,
                          color: MyAppColor.textPrimary,
                        ),
                        controller: _passwordController,
                        obscureText: !_passwordVisible,
                        decoration: InputDecoration(
                          filled: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          prefixIcon: Icon(
                            Iconsax.lock,
                            color: MyAppColor.textSecondary,
                            size: 16,
                          ),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                                () => _passwordVisible = !_passwordVisible),
                            icon: Icon(
                              _passwordVisible
                                  ? Iconsax.eye
                                  : Iconsax.eye_slash,
                              color: MyAppColor.textSecondary,
                              size: 16,
                            ),
                          ),
                          labelText: "Mot de passe",
                          labelStyle: AdminStyles.bodyStyle.copyWith(
                            fontSize: 12,
                            color: MyAppColor.textSecondary,
                          ),
                          hintText: "Entrez votre mot de passe",
                          hintStyle: AdminStyles.formHintStyle.copyWith(
                            fontSize: 10,
                            color:
                                MyAppColor.textSecondary.withValues(alpha: 0.6),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          fillColor: MyAppColor.cardColor,
                          errorStyle: AdminStyles.errorStyle,
                        ),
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

                const SizedBox(height: 16),

                // Lien mot de passe oublié
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const ForgotPasswordEmailStore(),
                        ),
                      );
                    },
                    child: Text(
                      "Mot de passe oublié ?",
                      style: AdminStyles.bodyStyle.copyWith(
                        color: MyAppColor.amberPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // Bouton de connexion
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MyAppColor.amberPrimary,
                      foregroundColor: Colors.white,
                      elevation: 4,
                      shadowColor:
                          MyAppColor.amberPrimary.withValues(alpha: 0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: _isLoading
                        ? null
                        : () {
                            if (_formKey.currentState!.validate()) {
                              loginStore();
                            }
                          },
                    child: _isLoading
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            "SE CONNECTER",
                            style: AdminStyles.buttonStyle.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              letterSpacing: -0.5,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 32),

                // Lien vers création de compte
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Je n'ai pas de compte ! ",
                      style: AdminStyles.bodyStyle.copyWith(
                        color: MyAppColor.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CreatacountStore(),
                          ),
                        );
                      },
                      child: Text(
                        "Créer un compte",
                        style: AdminStyles.bodyStyle.copyWith(
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                          color: MyAppColor.amberPrimary,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

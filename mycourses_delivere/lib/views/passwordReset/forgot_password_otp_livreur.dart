import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';

import 'package:lottie/lottie.dart';

import 'package:mycourses_delivere/utils/constants.dart';
import 'package:mycourses_delivere/views/passwordReset/new_password_livreur.dart';

class ForgotPasswordOtpDelivere extends StatefulWidget {
  const ForgotPasswordOtpDelivere(
      {super.key, required this.otp, required this.phone});
  final String otp;
  final String phone;

  @override
  State<ForgotPasswordOtpDelivere> createState() =>
      _ForgotPasswordOtpDelivereState();
}

class _ForgotPasswordOtpDelivereState extends State<ForgotPasswordOtpDelivere>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  String _otpCode = "";
  bool _isLoading = false;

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

  void smsVerification() async {
    setState(() {
      _isLoading = true;
    });

    if (_otpCode.length < 6) {
      showShopAllFormRequiredDialog(context);
      setState(() {
        _isLoading = false;
      });

      return;
    }

    if (_otpCode == widget.otp) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => NewPasswordDelivere(phone: widget.phone),
        ),
      );
      setState(() {
        _isLoading = false;
      });
    } else {
      showBadOTPDialog(context);
      setState(() {
        _isLoading = false;
      });
    }
  }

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
                          const Color.fromARGB(255, 240, 148, 77),
                          const Color.fromARGB(255, 63, 63, 63),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        stops: const [0, .55],
                      ),
                    ),
                  )),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 40),
                  Center(
                      child: LottieBuilder.asset(
                          "assets/animations/Login verification.json",
                          height: 220)),
                  SizedBox(height: MediaQuery.of(context).size.height * 0.05),
                  const Text(
                    "Vérifions votre numéro de téléphone",
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                      letterSpacing: -0.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  RichText(
                    textAlign: TextAlign.start,
                    text: TextSpan(
                      style: const TextStyle(
                        color: Colors.white70,
                        letterSpacing: -0.5,
                        fontSize: 14,
                        height: 1.5, // espacement lignes
                      ),
                      children: [
                        const TextSpan(
                            text:
                                "Entrez le code à 6 chiffres que vous avez reçu sur votre numéro de téléphone : "),
                        TextSpan(
                          text: widget.phone,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  OtpTextField(
                    numberOfFields: 6,
                    focusedBorderColor: Colors.amber.shade900,
                    textStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    showFieldAsBox: false,
                    borderWidth: 1.0,
                    onSubmit: (String verificationCode) {
                      setState(() => _otpCode = verificationCode);
                    },
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    height: 54,
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber.shade900,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15.0),
                        ),
                        elevation: 0,
                      ),
                      onPressed: _isLoading ? null : smsVerification,
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.white),
                            )
                          : const Text(
                              "VALIDER",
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
          )
        ]));
  }
}

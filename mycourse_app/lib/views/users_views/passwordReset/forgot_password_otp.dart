import 'package:flutter/material.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:mycourse_app/utils/constant.dart';
import 'package:mycourse_app/views/users_views/passwordReset/new_password.dart';

class ForgotPasswordOtp extends StatefulWidget {
  const ForgotPasswordOtp({super.key, required this.email});
  final String email;

  @override
  State<ForgotPasswordOtp> createState() => _ForgotPasswordOtpState();
}

class _ForgotPasswordOtpState extends State<ForgotPasswordOtp> {
  String _otpCode = "";
  bool _isLoading = false;

  void _verifyOtp() {
    setState(() => _isLoading = true);
    if (_otpCode.length < 6) {
      showShopAllFormRequiredDialog(context);
      setState(() => _isLoading = false);
      return;
    }
    // Appel serveur pour vérifier l'OTP
    // En cas de succès -> naviguer vers NewPassword
    // En cas d'échec -> showBadOTPDialog
    // On fait l'appel HTTP ici
    // (POST ${UsersAuthConstants.uri}/password/reset/verify { email, otp })
    _verifyOtpOnServer(_otpCode);
  }

  Future<void> _verifyOtpOnServer(String otp) async {
    try {
      final response = await http.post(
        Uri.parse('${UsersAuthConstants.uri}/password/reset/verify'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': widget.email, 'otp': otp}),
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        showOtpVerifiedDialog(context, () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NewPassword(email: widget.email, otp: otp),
            ),
          );
        });
      } else if (response.statusCode == 400) {
        showBadOTPDialog(context);
      } else {
        showUsedNetworkDialog(context);
      }
    } catch (_) {
      if (mounted) showUsedNetworkDialog(context);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 35),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.amber.shade900,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Icon(
                    Icons.keyboard_arrow_left_outlined,
                    size: 20,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
            Center(child: Image.asset("asset/otp.jpg", height: 250)),
            SizedBox(height: MediaQuery.of(context).size.height * 0.05),
            const Text(
              "Vérifions votre adresse e-mail",
              style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                letterSpacing: -1,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Entrer le code a 6-chiffres que vous aviez reçu sur votre adresse e-mail : ",
              style: TextStyle(
                color: Colors.grey.shade700,
                letterSpacing: -1,
                fontSize: 14,
              ),
            ),
            Row(
              children: [
                Text(
                  widget.email,
                  style: TextStyle(
                    color: Colors.grey.shade900,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
            const SizedBox(height: 30),
            OtpTextField(
              numberOfFields: 6,
              focusedBorderColor: Colors.amber.shade900,
              textStyle: const TextStyle(
                color: Colors.black,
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
              height: 50,
              width: MediaQuery.of(context).size.width,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber.shade900,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15.0),
                  ),
                ),
                onPressed: _isLoading ? null : _verifyOtp,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : const Text(
                        "VALIDER",
                        style: TextStyle(
                          fontSize: 16.0,
                          color: Colors.white,
                          letterSpacing: -1,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

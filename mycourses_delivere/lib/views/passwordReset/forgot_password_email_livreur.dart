import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mycourses_delivere/services/auth_service.dart';
import 'package:mycourses_delivere/utils/constants.dart';
import 'package:mycourses_delivere/utils/twilio_config.dart';
import 'package:mycourses_delivere/views/passwordReset/forgot_password_otp_livreur.dart';
import 'package:otp/otp.dart';
import 'package:twilio_flutter/twilio_flutter.dart';

class ForgotPasswordEmailDelivere extends StatefulWidget {
  const ForgotPasswordEmailDelivere({super.key});

  @override
  State<ForgotPasswordEmailDelivere> createState() =>
      _ForgotPasswordEmailDelivereState();
}

class _ForgotPasswordEmailDelivereState
    extends State<ForgotPasswordEmailDelivere>
    with SingleTickerProviderStateMixin {
  bool _isLoading = false;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final AuthService authService = AuthService();

  String _completePhone = '';

  late AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000));
  }

  var otpCode = "";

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
      twilioNumber: twilioPhoNumber // Replace with your Twilio Number
      );

  Future<void> sendSMS() async {
    setState(() {
      _isLoading = true;
    });
    if (!_formKey.currentState!.validate()) return;
    final isPhoneAvailable =
        await authService.checkPhone(context, _completePhone);
    if (isPhoneAvailable) {
      TwilioResponse response = await twilioFlutter.sendSMS(
          toNumber: _completePhone, // Replace with recipient's number
          messageBody: 'Votre code de vérification est : $otp');
      if (response.responseState == ResponseState.SUCCESS) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ForgotPasswordOtpDelivere(otp: otp, phone: _completePhone),
          ),
        );
      }
    } else {
      showPhoneNotFoundDialog(context);
    }
    setState(() {
      _isLoading = false;
    });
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
                          const Color.fromARGB(255, 105, 105, 105),
                          const Color.fromARGB(255, 44, 40, 37),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        stops: const [0, .75],
                      ),
                    ),
                  )),

          SafeArea(
              child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 20),

              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Iconsax.arrow_left,
                        color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    // ➜ clé magique
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          "Vérifions votre numéro",
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              letterSpacing: -0.5,
                              color: Colors.white),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          softWrap: true,
                        ),
                        Text(
                            "Entrez votre numéro de téléphone pour réinitialiser votre mot de passe",
                            style: TextStyle(
                                fontSize: 14,
                                letterSpacing: -0.5,
                                color: Colors.white70)),
                      ],
                    ),
                  ),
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
                      countries: [
                        Country(
                            code: 'BF',
                            name: 'Burkina Faso',
                            flag: '🇧🇫', // Emoji du drapeau du Burkina Faso
                            dialCode: '226',
                            nameTranslations: {
                              'en': 'Burkina Faso',
                              'fr': 'Burkina Faso'
                            },
                            minLength: 8,
                            maxLength: 8)
                      ],
                      showDropdownIcon: true,

                      dropdownTextStyle: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold),
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                        labelText: 'Numéro de téléphone',
                        labelStyle: const TextStyle(
                            color: Colors.white70, fontSize: 12),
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
                    const SizedBox(height: 30),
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
                        onPressed: _isLoading ? null : sendSMS,
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                    color: Colors.white),
                              )
                            : const Text(
                                "ENVOYER LE CODE",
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
            ]),
          ))
        ]));
  }
}

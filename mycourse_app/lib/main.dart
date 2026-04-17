import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mycourse_app/controller/dependency_injection.dart';
import 'package:mycourse_app/providers/user_provider.dart';
import 'package:mycourse_app/services/auth_service.dart';
import 'package:mycourse_app/services/cart_service.dart';
import 'package:mycourse_app/services/notif_service.dart';
import 'package:mycourse_app/services/socket_service.dart';
import 'package:mycourse_app/utils/twilio_config.dart';
import 'package:mycourse_app/views/splasher_handle.dart';
import 'package:mycourse_app/utils/app_theme.dart';

import 'package:provider/provider.dart';
import 'package:twilio_flutter/twilio_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();
  DependencyInjection.init();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => CartService()),
        ChangeNotifierProvider(create: (_) => SocketService()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final AuthService authService = AuthService();

  final TwilioFlutter twilioFlutter = TwilioFlutter(
      accountSid: twilioAccSid, // Replace with your Account SID
      authToken: twilioAuthToken, // Replace with your Auth Token
      twilioNumber: twilioPhoNumber // Replace with your Twilio Number
      );

  @override
  void initState() {
    super.initState();
    SocketService().connect();
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'MyCourse App',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        home: //const HomeDelivere());
            const SplashScreen());
  }
}

/*  return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: Text('Twilio SMS Sender')),
        body: Center(
          child: ElevatedButton(
            onPressed: () async {
              TwilioResponse response = await twilioFlutter.sendSMS(
                  toNumber: '+22666459432', // Replace with recipient's number
                  messageBody: 'Hello from Flutter!');
              print(response.responseState); // Check the status of the SMS
            },
            child: Text('Send SMS'),
          ),
        ),
      ),
    );
  }
}*/

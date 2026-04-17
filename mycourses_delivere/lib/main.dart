import 'package:flutter/material.dart';
import 'package:mycourses_delivere/controller/dependency_injection.dart';
import 'package:mycourses_delivere/services/notif_service.dart';
import 'package:mycourses_delivere/services/socket_service.dart';
import 'package:mycourses_delivere/views/splasher_handle.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();
  DependencyInjection.init();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SocketService()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Montserrat',
      ),
      home: const SplashScreen(),
    );
  }
}

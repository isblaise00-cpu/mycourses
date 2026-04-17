import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import 'package:mycourse_app/views/MainHome/home.dart';


// Remplacez par l'import de votre écran principal

class SplashScreen extends StatefulWidget {

  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {


  @override
  void initState() {
    super.initState();


    Future.delayed(const Duration(seconds: 7), () async {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
            builder: (context) =>  Home()),
      );
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height / 3,
          ),
          Center(
            child: Image.asset(
              'asset/logo_mycourse.png',
              width: 250,
            ),
          ),
          SizedBox(
            height: 50,
          ),
          Center(child: Lottie.asset("asset/animation/Animation - 1734382211991 (1).json", height: 150, width: 150, )),
        ],
      ),
    );
  }
}

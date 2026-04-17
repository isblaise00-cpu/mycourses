import 'package:flutter/material.dart';
import 'package:mycourse_app/views/MainHome/menu.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              const SizedBox(
                height: 20,
              ),
              Image.asset(
                "asset/logo_mycourse.png",
                height: 250,
                fit: BoxFit.cover,
              ),
              const SizedBox(
                height: 70,
              ),
              const Menu(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SizedBox(
        height: 50,
        child: Center(
          child: Text(
            "Powered by QLLUSCOM Import-Export",
            style: TextStyle(fontSize: 12, letterSpacing: -1),
          ),
        ),
      ),
    );
  }
}

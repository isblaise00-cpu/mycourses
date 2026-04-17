import 'package:flutter/material.dart';

class DelivereStartBtn extends StatelessWidget {
  const DelivereStartBtn({super.key, this.ontap, required this.color, required this.text});
  final Color color;  
  final String text;
  final Function()? ontap;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: ontap,
      child: Stack(
        children: [
           Positioned(
            bottom: 40,
            right: MediaQuery.of(context).size.width / 2 - 50,
            child: Container(
              height: 100,
              width: 100,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(50),
              ),
            ),
          ),
          Positioned(
            bottom: 45,
            right: MediaQuery.of(context).size.width / 2 - 45,
            child: Container(
              height: 90,
              width: 90,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(50),
              ),
            ),
          ),
          Positioned(
            bottom: 50,
            right: MediaQuery.of(context).size.width / 2 - 40,
            child: Container(
              height: 80,
              width: 80,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(50),
              ),
            ),
          ),
          Positioned(
            bottom: 80,
            right: MediaQuery.of(context).size.width / 2 - 25,
            child: Text(text,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  letterSpacing: -1,
                  fontWeight: FontWeight.w900,
                )),
          ),
        ],
      ),
    );
  }
}
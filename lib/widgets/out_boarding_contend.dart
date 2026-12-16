import 'package:flutter/material.dart';

class OutBoardingContent extends StatelessWidget {
  final String titel;
  final String body;

  OutBoardingContent({required this.titel, required this.body});
  @override
  Widget build(BuildContext context) {
    return Column(

      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 60,
          backgroundColor: Colors.blue,

        ),
        SizedBox(
          height: 8,
        ),
        Text(titel,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        SizedBox(
          height: 10,
        ),
        Text(body, style: TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: 16,
          ),
          textAlign: TextAlign.center,
        )
      ],
    );
  }
}
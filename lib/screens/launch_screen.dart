import 'package:flutter/material.dart';
class LaunchScreen extends StatefulWidget {
  const LaunchScreen({super.key});

  @override
  State<LaunchScreen> createState() => _LaunchScreenState();
}

class _LaunchScreenState extends State<LaunchScreen> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    Future.delayed(Duration(seconds: 3),(){
    Navigator.pushReplacementNamed(context, '/out_bording_screen');

    });
  }
  @override
  Widget build(BuildContext context) {
    return  Scaffold(
    );
  }
}

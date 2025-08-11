// code of claude

import 'package:flutter/material.dart';
import 'package:forex/screens/splash_screen.dart';

void main() {
  runApp(ForexTradingApp());
}

class ForexTradingApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تداول العملات',
      theme: ThemeData(primarySwatch: Colors.blue, fontFamily: 'Arial'),
      home: SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

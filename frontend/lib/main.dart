import 'package:flutter/material.dart';
import 'package:frontend/widgets/Login.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Projektplaner',
      debugShowCheckedModeBanner: false,
      home: const LoginScreen(), // Das ist jetzt der Startscreen
    );
  }
}

import 'package:flutter/material.dart';

class ReportView extends StatelessWidget {
  final String token;
  const ReportView({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: const Center(child: Text('Hier erscheinen deine Berichte')),
    );
  }
}
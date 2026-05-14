import 'package:flutter/material.dart';

class InformationPage extends StatelessWidget {
  const InformationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),

      body: const Center(
        child: Text('Payment Information', style: TextStyle(fontSize: 20)),
      ),
    );
  }
}

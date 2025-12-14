import 'package:flutter/material.dart';

class AccountScreen extends StatelessWidget {
  final String userName;
  const AccountScreen({required this.userName, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mi Cuenta')),
      body: Center(
        child: Text('Hola, $userName. Esta es tu sección de cuenta.', style: const TextStyle(fontSize: 18)),
      ),
    );
  }
}
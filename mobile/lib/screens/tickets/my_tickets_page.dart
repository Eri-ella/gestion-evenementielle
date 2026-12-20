// Écran vide : Mes billets (à faire par C).
import 'package:flutter/material.dart';

class MyTicketsPage extends StatelessWidget {
  const MyTicketsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO membre C
    return Scaffold(
      appBar: AppBar(title: const Text('Mes billets')),
      body: const Center(child: Text('Mes billets à venir.')),
    );
  }
}

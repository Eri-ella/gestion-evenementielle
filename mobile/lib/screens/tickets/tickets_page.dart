// Écran vide : billets (à faire par C).
import 'package:flutter/material.dart';

class TicketsPage extends StatelessWidget {
  const TicketsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO membre C
    return Scaffold(
      appBar: AppBar(title: const Text('Billets')),
      body: const Center(child: Text('Billets à venir.')),
    );
  }
}

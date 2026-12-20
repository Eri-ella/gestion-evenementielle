// Écran vide : réservation d'un billet (à faire par C).
import 'package:flutter/material.dart';

class ReservePage extends StatelessWidget {
  const ReservePage({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO membre C
    return Scaffold(
      appBar: AppBar(title: const Text('Réserver un billet')),
      body: const Center(child: Text('Réservation à venir.')),
    );
  }
}

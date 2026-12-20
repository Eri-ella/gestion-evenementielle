// Écran vide : détail d'un événement (à faire par B).
import 'package:flutter/material.dart';

class EventDetailPage extends StatelessWidget {
  const EventDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO membre B
    return Scaffold(
      appBar: AppBar(title: const Text('Détail de l’événement')),
      body: const Center(child: Text('Détail à venir.')),
    );
  }
}

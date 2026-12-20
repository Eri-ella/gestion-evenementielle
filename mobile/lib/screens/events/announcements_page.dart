// Écran vide : annonces d'un événement (à faire par B).
import 'package:flutter/material.dart';

class AnnouncementsPage extends StatelessWidget {
  const AnnouncementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO membre B
    return Scaffold(
      appBar: AppBar(title: const Text('Annonces')),
      body: const Center(child: Text('Annonces à venir.')),
    );
  }
}

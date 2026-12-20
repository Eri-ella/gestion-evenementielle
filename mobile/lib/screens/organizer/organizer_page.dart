// Écran vide : espace organisateur (à faire par C).
import 'package:flutter/material.dart';

class OrganizerPage extends StatelessWidget {
  const OrganizerPage({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO membre C
    return Scaffold(
      appBar: AppBar(title: const Text('Espace organisateur')),
      body: const Center(child: Text('Espace organisateur à venir.')),
    );
  }
}

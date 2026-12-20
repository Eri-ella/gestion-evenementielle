// Petite carte réutilisable pour afficher un événement dans la liste.
import 'package:evenement_app/models/event.dart';
import 'package:flutter/material.dart';

class EventCard extends StatelessWidget {
  final Event event;

  const EventCard({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final price = event.price == 0
        ? 'Gratuit'
        : '${event.price.toStringAsFixed(0)} FCFA';

    return Card(
      child: ListTile(
        isThreeLine: true,
        leading: const Icon(Icons.event),
        title: Text(event.title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${event.city} • ${event.category}'),
            Text(event.startDate),
            Text('$price • ${event.ticketsAvailable} places'),
          ],
        ),
        trailing: event.isSubscribed
            ? const Chip(label: Text('Inscrit'))
            : null,
      ),
    );
  }
}

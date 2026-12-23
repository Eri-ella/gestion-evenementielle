// Modèle événement. Dates en ISO 8601, prix et stock venant de l'API.
import 'package:evenement_app/models/parse.dart';

class Event {
  final int id;
  final String title;
  final String description;
  final String city;
  final String category;
  final String startDate;
  final double price;
  final int ticketsAvailable;
  final int? organizerId;
  final bool isSubscribed;

  final bool isPast;
  final String? imageUrl;
  final List<TicketType> ticketTypes;

  const Event({
    required this.id,
    required this.title,
    required this.description,
    required this.city,
    required this.category,
    required this.startDate,
    required this.price,
    required this.ticketsAvailable,
    this.organizerId,
    this.isSubscribed = false,
    this.isPast = false,
    this.imageUrl,
    this.ticketTypes = const [],
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      city: json['city'] ?? '',
      category: json['category'] ?? '',
      startDate: json['start_date'] ?? '',
      price: parseDouble(json['price']),
      ticketsAvailable: parseInt(json['tickets_available']),
      organizerId: json['organizer_id'] == null
          ? null
          : (json['organizer_id'] is int
                ? json['organizer_id']
                : int.parse(json['organizer_id'].toString())),
      isSubscribed: json['is_subscribed'] == true,
      isPast: json['is_past'] == true,
      imageUrl: json['image_url'],
      ticketTypes: (json['ticket_types'] as List<dynamic>? ?? [])
          .map((e) => TicketType.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class TicketType {
  final int? id;
  final String name;
  final double price;
  final int ticketsAvailable;

  const TicketType({
    this.id,
    required this.name,
    required this.price,
    required this.ticketsAvailable,
  });

  factory TicketType.fromJson(Map<String, dynamic> json) => TicketType(
    id: json['id'] == null ? null : parseInt(json['id']),
    name: json['name'] ?? '',
    price: parseDouble(json['price']),
    ticketsAvailable: parseInt(json['tickets_available']),
  );
}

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
    );
  }
}
